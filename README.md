# SeptPulse

A service-health monitoring system I'm writing using Go + PostgreSQL.

![architecture](./docs/diagrams/architecture.png)

At a high level, this is intended to monitor external services by periodically sending health-check requests and recording their availability and response times.

> [!NOTE]  
> **Current Status:** Study + Design Phase

---

## References

- https://sre.google/sre-book/monitoring-distributed-systems
- https://prometheus.io/docs/introduction/first_steps
- https://go.dev/blog/pipelines
- https://go.dev/blog/context
- https://pkg.go.dev/context
- https://pkg.go.dev/net/http
- https://go.dev/doc/database
- https://go.dev/doc/database/manage-connections
- https://www.postgresql.org/docs/current/tutorial.html
- https://knowhow.visual-paradigm.com/uml/seq-diagram-combined-fragment

---

## Author

[Saptaparno Chakraborty](https://github.com/schak04)

---
