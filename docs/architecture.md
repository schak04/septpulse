# Architecture

SeptPulse exposes an API for managing monitored services and periodically checking their health. PostgreSQL stores service configurations and check results.

![architecture diagram](./diagrams/architecture.png)

Clients send requests, those hit the API (REST). The API uses the Service Manager to manage service configurations through the Service Repository and to retrieve check results through the Result Repository. Both repositories read from and write to PostgreSQL.

The Scheduler reads service configurations from the Service Repository and submits due checks to the Worker Pool. Workers run checks through the HTTP(S) Check Executor, which sends requests to monitored services. The Health Evaluator evaluates each check outcome and returns it to the Worker Pool, which stores the result through the Result Repository. The API can then retrieve results, including the latest status and check history.

---

## Health-check Sequence

![health-check sequence](./diagrams/sequence.png)

The Scheduler retrieves enabled service configurations from the Service Repository, then selects checks that are due and submits them to the Worker Pool. A worker runs each job through the HTTP(S) Check Executor, which measures the request time and reports the response or transport failure, including a timeout, as the raw outcome.

The Health Evaluator uses the outcome and service configuration to determine the check result. The result's `checked_at` timestamp records when the check completes. The Worker Pool sends that result to the Result Repository for insertion in PostgreSQL. The repository reports whether persistence succeeded; a result is stored for later retrieval only when the insert succeeds.

---

## Component Responsibilities

| Component              | Responsibility                                                                                   |
| ---------------------- | ------------------------------------------------------------------------------------------------ |
| API                    | Handle client requests and responses                                                             |
| Service Manager        | Register, update, list, retrieve current status of a service, enable/disable and remove services |
| Service Repository     | Persist and retrieve service configurations                                                      |
| Scheduler              | Determine when health checks are due                                                             |
| Worker Pool            | Execute a bounded number of jobs concurrently                                                    |
| HTTP(S) Check Executor | Perform HTTP/HTTPS requests and measure response times                                           |
| Health Evaluator       | Determine healthy/unhealthy based on check outcomes and configuration                            |
| Result Repository      | Persist and retrieve health-check results for the API and service manager                        |

---
