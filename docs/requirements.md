# Requirements (MVP)

## Functional

- Register a service to monitor.
- Configure services and keep the configuration updatable.

  > Configurable properties per service:
  >
  > - name
  > - url
  > - check interval
  > - request timeout
  > - expected HTTP status code (single or a range)

- List registered services.
- A service that has never been checked must have an `unknown` monitoring status (not `healthy` or `unhealthy`).
- Record the response time of each health check.
- Record failures, including timeout and connection errors.
- Enable/disable monitoring.
- Remove a service.
- Periodically check service health.
- Store health-check results.
- Retrieve the current (most recently completed) monitoring status of a service.
- Retrieve historical results of a service.

---

## Non-functional

- Health checks must execute concurrently with bounded concurrency.
- Each health check must respect its configured timeout.
- The application must support graceful shutdown.
- Health-check results must be persisted reliably.
- Database operations must respect context cancellation.
- The system must handle individual monitoring failures without crashing.
- The system should prevent overlapping checks for the same service.
- A failure in one health check must not affect other services.
- Database transactions should maintain data consistency.

---

## MVP Constraints

- Single application instance
- Single database
- HTTP/HTTPS monitoring only
- REST API for interaction

## Out of Scope Now; Future Scope

- Frontend
- Authentication
- Distributed monitoring
- Notification system
- Redis or message broker

---
