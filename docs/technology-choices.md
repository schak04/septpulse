# Technology Choices

## Programming Language and Database Engine

I chose Go and PostgreSQL because they fit the project and the skills I want to develop. Go is a good fit for a concurrent backend service, and PostgreSQL provides relational data, transactions, and database constraints for the service configuration and check results.

**Personal Bias:** Since I currently wish to improve my skills in Go and PostgreSQL and specialise in them, I naturally leaned toward them. In fact, the whole purpose of me starting this project was to learn Go and PostgreSQL better and progressively build my skills up to work on more challenging-to-design-and-implement and fun and useful software.

## Go + PostgreSQL connection

I chose `pgx v5 with pgxpool` because it:

- It is the native PostgreSQL driver for Go,
- provides connection pooling,
- provides concurrency-safe connection pools, and
- integrates naturally with Go's `context` package.
- Also, I've used it before.

> https://github.com/jackc/pgx#choosing-between-the-pgx-and-databasesql-interfaces

## Migrations

I chose `goose` because:

- It supports versioned SQL migrations with separate up and down sections, which fits the project's PostgreSQL schema and keeps schema changes explicit.
- Its CLI provides the migration workflow I need. I do not see a major technical advantage over other established migration tools for this project, so familiarity is also a reason for this choice.
- I have used it before, and wanted to build on that experience.
- I will use the CLI to apply migrations for now. If programmatic migrations are needed later, I can use the Goose package through an explicit migration command rather than at service startup.
