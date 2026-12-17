# Database Design

SeptPulse uses PostgreSQL to persist monitored service configurations and their health-check results.

## Entity Relationship Diagram

![er diagram](./diagrams/er.png)

## Database Schema

```sql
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
```

## Relationships and Constraints

Each service can have zero or many check results. Each result belongs to one service, enforced by the non-null foreign key `check_results.service_id`. This preserves referential integrity and lets the database reject results for services that do not exist.

The schema constraints reject invalid configuration values and result data at the database boundary: intervals and timeouts must be positive, expected status codes must be in the HTTP range with the minimum no greater than the maximum, result status must be `healthy` or `unhealthy`, and response time cannot be negative. HTTP status code is nullable because a failed request may not receive an HTTP response.

## Indexing Strategy

**Index:** `(service_id, checked_at DESC, id DESC)`

Justification:

- Efficiently retrieves historical results for a particular service.
- Supports retrieving the latest check result using `checked_at DESC, id DESC` order.

> Timestamp ordering needs id as a tie-breaker, since they aren't guaranteed to be unique. That is why queries use `checked_at DESC, id DESC`.

## Deletion Policy

Deleting a service automatically deletes its associated check results through `ON DELETE CASCADE`. Check history is retained while its service exists, but is removed with the service.

This prevents orphaned results and keeps service deletion simple.

## Additional Design Decisions

### Primary Keys

Use `BIGINT GENERATED ALWAYS AS IDENTITY` primary keys for services and check results. The single-instance application and single database do not require independently generated or globally unique IDs. Identity columns are simple to generate and keep primary and foreign keys compact. UUIDs can be reconsidered if IDs need to be generated across multiple instances.

### Current Service Status

`checked_at` records when the health check completes. The current status is determined by the result ordered by `checked_at DESC, id DESC`, so results with the same timestamp have a consistent order.

A service without any completed health checks has the status `unknown`.

### Transaction Management

Service configuration changes must be persisted atomically. A health-check result is stored only after the check completes, and a failed insert must not be treated as persisted. The HTTP request to the monitored service must not run inside a database transaction.

`created_at` and the initial `updated_at` are set by the database. The application must update `updated_at` whenever a service configuration changes.

### Query Patterns

The application must support:

- Listing services and retrieving a service by ID.
- Retrieving the latest result for a service and its result history, ordered by `checked_at DESC, id DESC`.
- Listing enabled services for scheduling.
- Inserting a result for a service.

The `(service_id, checked_at DESC, id DESC)` index supports latest-result and history queries.

`response_time_ms` records elapsed time for successful and failed checks whenever measurable. It is `NULL` only when no duration can be measured.

### Future Considerations

Primary key generation might need a revisit if the application needs multiple instances to create records independently.
