BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "question" (
    "id" bigserial PRIMARY KEY,
    "quizId" bigint NOT NULL,
    "roomId" bigint NOT NULL,
    "orderIndex" bigint NOT NULL,
    "genre" text NOT NULL,
    "prompt" text NOT NULL,
    "options" json NOT NULL,
    "correctOptionIndex" bigint,
    "explanation" text,
    "timeLimitSeconds" bigint NOT NULL,
    "points" bigint NOT NULL,
    "source" text NOT NULL,
    "shownAt" timestamp without time zone,
    "endedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "question_quiz_order_idx" ON "question" USING btree ("quizId", "orderIndex");
CREATE INDEX "question_room_idx" ON "question" USING btree ("roomId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "quiz" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "genre" text NOT NULL,
    "status" text NOT NULL,
    "totalQuestions" bigint NOT NULL,
    "currentQuestionIndex" bigint NOT NULL,
    "currentQuestionId" bigint,
    "timePerQuestionSeconds" bigint NOT NULL,
    "questionStartedAt" timestamp without time zone,
    "questionEndsAt" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL,
    "startedAt" timestamp without time zone,
    "endedAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "quiz_room_idx" ON "quiz" USING btree ("roomId");
CREATE INDEX "quiz_room_status_idx" ON "quiz" USING btree ("roomId", "status");


--
-- MIGRATION VERSION FOR live_quiz_arena
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('live_quiz_arena', '20261225010101112', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225010101112', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
