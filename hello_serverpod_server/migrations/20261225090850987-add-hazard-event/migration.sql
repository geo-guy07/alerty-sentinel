BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "hazard_event" (
    "id" bigserial PRIMARY KEY,
    "externalId" text NOT NULL,
    "hazardType" text NOT NULL,
    "title" text NOT NULL,
    "place" text NOT NULL,
    "magnitude" double precision NOT NULL,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL,
    "depthKm" double precision,
    "occurredAt" timestamp without time zone NOT NULL,
    "source" text NOT NULL,
    "url" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "hazard_event_external_id_idx" ON "hazard_event" USING btree ("externalId");
CREATE INDEX "hazard_event_occurred_at_idx" ON "hazard_event" USING btree ("occurredAt");


--
-- MIGRATION VERSION FOR hello_serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('hello_serverpod', '20261225090850987-add-hazard-event', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225090850987-add-hazard-event', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
