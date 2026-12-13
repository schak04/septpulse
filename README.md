# SeptPulse

A service-health monitoring system I'm currently designing & about to start writing using Go + PostgreSQL.

**Current status:** Study and design phase

## Design

The design artifacts below show the system at different levels. See the [architecture document](docs/architecture.md) for component responsibilities and the health-check flow, and the [MVP requirements](docs/requirements.md) for the planned scope and constraints.

### High-level

#### Architecture

![SeptPulse system architecture](docs/diagrams/architecture.png)

#### Health-check Sequence

![health-check sequence](docs/diagrams/sequence.png)

## References

- [Monitoring Distributed Systems, Google SRE Book](https://sre.google/sre-book/monitoring-distributed-systems)
- [Prometheus: Getting started](https://prometheus.io/docs/introduction/first_steps)
- [Go: Pipelines](https://go.dev/blog/pipelines)
- [Go: Context](https://go.dev/blog/context)
- [Go context package](https://pkg.go.dev/context)
- [Go net/http package](https://pkg.go.dev/net/http)
- [Go: Accessing a relational database](https://go.dev/doc/database)
- [Go: Managing database connections](https://go.dev/doc/database/manage-connections)
- [PostgreSQL tutorial](https://www.postgresql.org/docs/current/tutorial.html)
- [Sequence diagram combined fragments](https://knowhow.visual-paradigm.com/uml/seq-diagram-combined-fragment)

## Author

[Saptaparno Chakraborty](https://github.com/schak04)
