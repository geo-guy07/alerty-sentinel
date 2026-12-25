import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';

/// Map tile / label language options (Esri English global labels or OSM local).
enum MapTileStyle {
  darkEnglish('Dark (EN)', 'English labels • Dark telemetry'),
  lightEnglish('Light (EN)', 'English labels • Daylight'),
  localOsm('Local (OSM)', 'Local script • Street detail');

  const MapTileStyle(this.shortLabel, this.description);
  final String shortLabel;
  final String description;

  String get urlTemplate => switch (this) {
    MapTileStyle.darkEnglish =>
      'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}',
    MapTileStyle.lightEnglish =>
      'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}',
    MapTileStyle.localOsm => 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  };

  /// Optional transparent label overlay layer (used for English canvas maps).
  String? get overlayUrlTemplate => switch (this) {
    MapTileStyle.darkEnglish =>
      'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Dark_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
    MapTileStyle.lightEnglish =>
      'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
    MapTileStyle.localOsm => null,
  };
}

/// Application state backed exclusively by the generated Serverpod [client].
class AlertyState extends ChangeNotifier {
  AlertyState() {
    client.auth.authInfoListenable.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  // Default to Gwalior, India until GPS or subscription overrides.
  double latitude = 26.2183;
  double longitude = 78.1828;
  double radiusKm = 250.0;
  double minMagnitude = 2.5;
  int lookbackHours = 48;
  MapTileStyle mapTileStyle = MapTileStyle.darkEnglish;

  bool isLoadingDashboard = false;
  bool isSavingSubscription = false;
  bool isSimulating = false;
  bool isStreamConnected = false;
  String? errorMessage;

  List<HazardEvent> nearbyEvents = const [];
  RiskResult? riskResult;
  Subscription? subscription;
  List<Alert> alerts = const [];

  /// Latest live alert delivered over the WebSocket stream (cleared when dismissed).
  Alert? liveBannerAlert;

  StreamSubscription<Alert>? _alertStreamSub;
  Timer? _reconnectTimer;
  UuidValue? _activeUserId;

  bool get isAuthenticated => client.auth.isAuthenticated;

  bool get isAdmin =>
      client.auth.authInfo?.scopeNames.contains('serverpod.admin') ?? false;

  int get unreadCount => alerts.where((a) => !a.isRead).length;

  void _onAuthChanged() {
    final currentUserId = client.auth.authInfo?.authUserId;
    if (currentUserId == _activeUserId) {
      notifyListeners();
      return;
    }

    _activeUserId = currentUserId;
    _stopAlertStream();
    errorMessage = null;
    liveBannerAlert = null;

    if (isAuthenticated) {
      unawaited(_bootstrapSignedInSession());
    } else {
      subscription = null;
      alerts = const [];
      notifyListeners();
    }
  }

  Future<void> _bootstrapSignedInSession() async {
    await loadSubscription();
    await refreshDashboard();
    await loadAlerts();
    _startAlertStream();
  }

  /// Refreshes both nearby earthquake events and the combined risk score.
  Future<void> refreshDashboard() async {
    isLoadingDashboard = true;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        client.hazard.getNearbyEvents(
          latitude,
          longitude,
          radiusKm,
          lookbackHours,
        ),
        client.hazard.getRiskScore(latitude, longitude),
      ]);
      nearbyEvents = results[0] as List<HazardEvent>;
      riskResult = results[1] as RiskResult;
    } catch (e) {
      errorMessage = 'Failed to load hazard data: $e';
    } finally {
      isLoadingDashboard = false;
      notifyListeners();
    }
  }

  /// Loads the signed-in user's saved subscription and syncs coordinates.
  Future<void> loadSubscription() async {
    if (!isAuthenticated) return;
    try {
      final sub = await client.subscription.mySubscription();
      subscription = sub;
      if (sub != null) {
        latitude = sub.latitude;
        longitude = sub.longitude;
        radiusKm = sub.radiusKm;
        minMagnitude = sub.minMagnitude;
      }
      notifyListeners();
    } catch (e) {
      errorMessage = 'Could not load subscription: $e';
      notifyListeners();
    }
  }

  /// Saves or updates the user's alert subscription on the server.
  Future<bool> saveSubscription({
    required double lat,
    required double lng,
    required double radius,
    required double minMag,
  }) async {
    isSavingSubscription = true;
    errorMessage = null;
    notifyListeners();

    try {
      final saved = await client.subscription.subscribe(
        lat,
        lng,
        radius,
        minMag,
      );
      subscription = saved;
      latitude = saved.latitude;
      longitude = saved.longitude;
      radiusKm = saved.radiusKm;
      minMagnitude = saved.minMagnitude;
      await refreshDashboard();
      return true;
    } catch (e) {
      errorMessage = 'Failed to save subscription: $e';
      notifyListeners();
      return false;
    } finally {
      isSavingSubscription = false;
      notifyListeners();
    }
  }

  /// Deactivates the user's alert subscription.
  Future<bool> unsubscribe() async {
    isSavingSubscription = true;
    errorMessage = null;
    notifyListeners();

    try {
      final ok = await client.subscription.unsubscribe();
      if (ok) {
        subscription = null;
      }
      return ok;
    } catch (e) {
      errorMessage = 'Failed to unsubscribe: $e';
      return false;
    } finally {
      isSavingSubscription = false;
      notifyListeners();
    }
  }

  /// Updates location from device/browser GPS via Geolocator.
  Future<String?> useCurrentGpsLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return 'Location services are disabled; enter coordinates manually.';
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return 'Location permission denied; enter coordinates manually.';
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      latitude = double.parse(pos.latitude.toStringAsFixed(4));
      longitude = double.parse(pos.longitude.toStringAsFixed(4));
      notifyListeners();
      await refreshDashboard();
      return null;
    } catch (e) {
      return 'Could not get GPS location ($e); enter coordinates manually.';
    }
  }

  /// Updates coordinates manually and refreshes map/risk score.
  Future<void> setManualLocation(double lat, double lng) async {
    latitude = lat;
    longitude = lng;
    notifyListeners();
    await refreshDashboard();
  }

  /// Fetches historical alerts for the signed-in user.
  Future<void> loadAlerts() async {
    if (!isAuthenticated) return;
    try {
      alerts = await client.alert.myAlerts(limit: 50);
      notifyListeners();
    } catch (e) {
      errorMessage = 'Failed to load alerts: $e';
      notifyListeners();
    }
  }

  /// Marks an alert as read on the server.
  Future<void> markAlertRead(int alertId) async {
    try {
      final ok = await client.alert.markAsRead(alertId);
      if (ok) {
        alerts = alerts
            .map((a) => a.id == alertId ? a.copyWith(isRead: true) : a)
            .toList();
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Admin-only: triggers a simulated earthquake and live alert dispatch.
  Future<HazardEvent?> simulateEarthquake({
    required double lat,
    required double lng,
    required double magnitude,
    String? place,
  }) async {
    isSimulating = true;
    errorMessage = null;
    notifyListeners();

    try {
      final event = await client.admin.simulateEarthquake(
        lat,
        lng,
        magnitude,
        place: place,
      );
      await refreshDashboard();
      await loadAlerts();
      return event;
    } catch (e) {
      errorMessage = 'Simulation failed: $e';
      notifyListeners();
      return null;
    } finally {
      isSimulating = false;
      notifyListeners();
    }
  }

  /// Signs in using email/password (useful for 1-tap demo buttons).
  Future<String?> signInWithEmailPassword(String email, String password) async {
    try {
      final authSuccess = await client.emailIdp.login(
        email: email,
        password: password,
      );
      await client.auth.updateSignedInUser(authSuccess);
      return null;
    } catch (e) {
      return 'Sign-in failed: $e';
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    _stopAlertStream();
    await client.auth.signOutDevice();
  }

  void dismissLiveBanner() {
    liveBannerAlert = null;
    notifyListeners();
  }

  void setMapTileStyle(MapTileStyle style) {
    if (mapTileStyle == style) return;
    mapTileStyle = style;
    notifyListeners();
  }

  void _startAlertStream() {
    _stopAlertStream();
    if (!isAuthenticated) return;

    try {
      final stream = client.alert.watchAlerts();
      isStreamConnected = true;
      notifyListeners();

      _alertStreamSub = stream.listen(
        (alert) {
          final alreadyExists = alerts.any((a) => a.id == alert.id);
          if (!alreadyExists) {
            alerts = [alert, ...alerts];
          }
          liveBannerAlert = alert;
          notifyListeners();
          unawaited(refreshDashboard());
        },
        onError: (_) {
          isStreamConnected = false;
          notifyListeners();
          _scheduleReconnect();
        },
        onDone: () {
          isStreamConnected = false;
          notifyListeners();
          _scheduleReconnect();
        },
      );
    } catch (_) {
      isStreamConnected = false;
      notifyListeners();
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    if (!isAuthenticated) return;
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (isAuthenticated && _alertStreamSub == null) {
        _startAlertStream();
      }
    });
  }

  void _stopAlertStream() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _alertStreamSub?.cancel();
    _alertStreamSub = null;
    isStreamConnected = false;
  }

  @override
  void dispose() {
    client.auth.authInfoListenable.removeListener(_onAuthChanged);
    _stopAlertStream();
    super.dispose();
  }
}
