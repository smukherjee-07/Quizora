BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "participant_quiz_progress" (
    "id" bigserial PRIMARY KEY,
    "quizId" bigint NOT NULL,
    "roomId" bigint NOT NULL,
    "participantId" bigint NOT NULL,
    "currentQuestionIndex" bigint NOT NULL,
    "currentQuestionId" bigint,
    "questionStartedAt" timestamp without time zone,
    "questionEndsAt" timestamp without time zone,
    "isCompleted" boolean NOT NULL,
    "completedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "participant_quiz_progress_unique_idx" ON "participant_quiz_progress" USING btree ("quizId", "participantId");
CREATE INDEX "participant_quiz_progress_room_idx" ON "participant_quiz_progress" USING btree ("roomId");


--
-- MIGRATION VERSION FOR live_quiz_arena
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('live_quiz_arena', '20261225070607280-independent-player-progress', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225070607280-independent-player-progress', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
