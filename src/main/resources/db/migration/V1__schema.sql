CREATE TABLE exam (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title            TEXT NOT NULL,
    duration_seconds INT  NOT NULL CHECK (duration_seconds > 0)
);

CREATE TABLE question (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    exam_id        BIGINT NOT NULL REFERENCES exam,
    position       INT    NOT NULL,
    body           TEXT   NOT NULL,
    options        JSONB  NOT NULL,
    correct_option INT    NOT NULL,   -- zero-based index into options
    marks          INT    NOT NULL DEFAULT 1,
    UNIQUE (exam_id, position)
);

CREATE TABLE app_user (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username      TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role          TEXT NOT NULL CHECK (role IN ('STUDENT', 'ADMIN'))
);

CREATE TABLE attempt (
    id           UUID PRIMARY KEY,
    exam_id      BIGINT      NOT NULL REFERENCES exam,
    user_id      BIGINT      NOT NULL REFERENCES app_user,
    status       TEXT        NOT NULL CHECK (status IN ('IN_PROGRESS', 'SUBMITTED', 'GRADED', 'NEEDS_REVIEW')),
    started_at   TIMESTAMPTZ NOT NULL,
    deadline_at  TIMESTAMPTZ NOT NULL,
    submitted_at TIMESTAMPTZ,
    submit_type  TEXT CHECK (submit_type IN ('MANUAL', 'TIMEOUT')),
    UNIQUE (exam_id, user_id)          -- one attempt per student per exam
);
CREATE INDEX attempt_overdue_idx ON attempt (deadline_at) WHERE status = 'IN_PROGRESS';

CREATE TABLE submission (
    attempt_id   UUID PRIMARY KEY REFERENCES attempt,
    answers      JSONB       NOT NULL,
    answer_count INT         NOT NULL,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE result (
    attempt_id UUID PRIMARY KEY REFERENCES attempt,  -- blocks double grading
    score      INT         NOT NULL,
    max_score  INT         NOT NULL,
    graded_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE outbox (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    event_id     UUID        NOT NULL UNIQUE,
    attempt_id   UUID        NOT NULL REFERENCES attempt,
    topic        TEXT        NOT NULL,
    payload      JSONB       NOT NULL,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    published_at TIMESTAMPTZ
);
CREATE INDEX outbox_unpublished_idx ON outbox (id) WHERE published_at IS NULL;
