# SeptPulse

A service-health monitoring system I have designed and am currently writing in Go, with PostgreSQL for persistence.  
It periodically checks configured HTTP/HTTPS endpoints, records each result, and exposes service configuration and monitoring data through a REST API.

> [!IMPORTANT]  
> **Project Status:** In Active Development Phase  
> SeptPulse is a personal project of [mine](#author); primarily intended to improve my skills in Go, PostgreSQL, software architecture and design, and backend engineering. Hence, external contributions are not being sought. Feedback and suggestions are always welcome, though.

## Documentation Index

- [Requirements](docs/requirements.md): MVP scope and constraints
- [Architecture](docs/architecture.md): components and health-check flow
- [API design](docs/api-design.md): endpoints, payloads, ordering, and validation
- [Database design](docs/database-design.md): PostgreSQL schema, relationships, indexes, and queries
<!-- - [Implementation decisions](docs/implementation-decisions.md): decisions to settle during implementation -->

## MVP scope

The first version is planned for a single application instance and a single PostgreSQL database. It will let users register, update, enable, disable, and remove services, then retrieve their current status and check history. The [MVP requirements](docs/requirements.md) describe the planned behaviour and constraints.

## Architecture

![SeptPulse system architecture](docs/diagrams/architecture.png)

The API manages service configuration and exposes results. A scheduler finds enabled services that are due for a check and sends work to a bounded worker pool. Workers make HTTP(S) requests, evaluate the outcomes against each service's expected status codes, and persist the completed results in PostgreSQL. I've documented the architecture and the health-check execution sequence in the [high-level design document](docs/architecture.md).

## API design

The REST API uses the `/api/v1` base path. It supports service registration and updates, service listing and retrieval, and retrieval of the current result and historical results. Service configuration includes the endpoint URL, check interval, timeout, and expected HTTP status range. In the [API design document](docs/api-design.md), I have defined the request and response formats, endpoints, and validation rules.

> [!IMPORTANT]  
> The API design specifies HTTP or HTTPS URLs that resolve only to public IP addresses, with the same restriction applied to redirect destinations. I still need to enforce this safely during implementation, including how address resolution and redirects are handled.

## Database design

PostgreSQL stores service configuration in `services` and completed checks in `check_results`. Each result belongs to a service, and deleting a service removes its results. Database constraints enforce valid configuration and result values. An index on `(service_id, checked_at DESC, id DESC)` supports result history and latest-result queries, with `id` providing a deterministic tie-breaker for when timestamps happen to match. In the [database design document](docs/database-design.md), I've covered the schema, relationships, indexes, and query patterns.

![SeptPulse database entity relationship diagram](docs/diagrams/er.png)

## Health-check Sequence

![SeptPulse health-check sequence](docs/diagrams/sequence.png)

For each check, a worker measures the request time and reports either an HTTP response or a transport failure. The health evaluator determines whether the result is healthy or unhealthy, and the worker stores it with its completion time. A service with no completed checks has an `unknown` status.

## References

- [Monitoring Distributed Systems, Google SRE Book](https://sre.google/sre-book/monitoring-distributed-systems)
- [Prometheus: Getting started](https://prometheus.io/docs/introduction/first_steps)
- [Go context package](https://pkg.go.dev/context)
- [Go Concurrency Patterns: Context](https://go.dev/blog/context)
- [Go Concurrency Patterns: Pipelines](https://go.dev/blog/pipelines)
- [Go pgx wiki](https://github.com/jackc/pgx/wiki/Getting-started-with-pgx)
- [Go: pgx package](https://pkg.go.dev/github.com/jackc/pgx)
- [Go pgx: pgxpool](https://pkg.go.dev/github.com/jackc/pgx/v5/pgxpool)
- [Go net/http package](https://pkg.go.dev/net/http)
- [Go: Accessing a relational database](https://go.dev/doc/database)
- [Go: Managing database connections](https://go.dev/doc/database/manage-connections)
- [Sequence diagram combined fragments](https://knowhow.visual-paradigm.com/uml/seq-diagram-combined-fragment)
- [Go: Ticker](https://pkg.go.dev/time#Ticker)
- [PostgreSQL tutorial](https://www.postgresql.org/docs/current/tutorial.html)
- [PostgreSQL on Arch Linux: From Zero to Running in 5 Minutes](https://dev.to/zilton7/postgresql-on-arch-linux-from-zero-to-running-in-5-minutes-1o5m)
- [Goose documentation](https://pressly.github.io/goose)
- [Goose: Postgres](https://pressly.github.io/goose/databases/postgres)
- [Goose: Environment Variables](https://pressly.github.io/goose/reference/environment-variables)
- [GoDotEnv repo](https://github.com/joho/godotenv)
- [Go: godotenv package](https://pkg.go.dev/github.com/joho/godotenv)
- [Go: Organizing a Go module](https://go.dev/doc/modules/layout)

## Author

[Saptaparno Chakraborty](https://github.com/schak04)
