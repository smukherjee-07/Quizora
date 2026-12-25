BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "answer" (
    "id" bigserial PRIMARY KEY,
    "quizId" bigint NOT NULL,
    "roomId" bigint NOT NULL,
    "questionId" bigint NOT NULL,
    "participantId" bigint NOT NULL,
    "selectedOptionIndex" bigint NOT NULL,
    "isCorrect" boolean NOT NULL,
    "baseScore" bigint NOT NULL,
    "speedBonus" bigint NOT NULL,
    "totalScore" bigint NOT NULL,
    "responseTimeMs" bigint NOT NULL,
    "submittedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "answer_quiz_question_participant_idx" ON "answer" USING btree ("quizId", "questionId", "participantId");
CREATE INDEX "answer_quiz_idx" ON "answer" USING btree ("quizId");
CREATE INDEX "answer_participant_idx" ON "answer" USING btree ("participantId");


--
-- MIGRATION VERSION FOR live_quiz_arena
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('live_quiz_arena', '20261225054514710-person-3-scoring', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225054514710-person-3-scoring', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
