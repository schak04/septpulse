-- +goose Up
CREATE TABLE services (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    url TEXT NOT NULL,

    check_interval_seconds INTEGER NOT NULL
        CHECK (check_interval_seconds > 0),

    request_timeout_ms INTEGER NOT NULL
        CHECK (request_timeout_ms > 0),

    expected_status_min SMALLINT NOT NULL
        CHECK (expected_status_min BETWEEN 100 AND 599),

    expected_status_max SMALLINT NOT NULL
        CHECK (expected_status_max BETWEEN 100 AND 599),

    enabled BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (expected_status_min <= expected_status_max)
);

CREATE TABLE check_results (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    service_id BIGINT NOT NULL
        REFERENCES services(id)
        ON DELETE CASCADE,

    status VARCHAR(10) NOT NULL
        CHECK (status IN ('healthy', 'unhealthy')),

    checked_at TIMESTAMPTZ NOT NULL,

    response_time_ms BIGINT
        CHECK (response_time_ms >= 0),

    http_status_code SMALLINT
        CHECK (http_status_code BETWEEN 100 AND 599),

    error_message TEXT
);

CREATE INDEX idx_check_results_service_checked_at
ON check_results (service_id, checked_at DESC, id DESC);

-- +goose Down
DROP TABLE IF EXISTS check_results;
DROP TABLE IF EXISTS services;
