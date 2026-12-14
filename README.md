# SeptPulse

A service-health monitoring system I'm currently designing & about to start writing using Go + PostgreSQL.

**Current status:** Study and design phase

## Design

I've documented the overall system architecture, the health-check flow, and the component responsibilities in the [architecture document](docs/architecture.md).  
Planned scope and constraints: [MVP requirements](docs/requirements.md)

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
- [Go: Ticker](https://pkg.go.dev/time#Ticker)

## Author

[Saptaparno Chakraborty](https://github.com/schak04)
