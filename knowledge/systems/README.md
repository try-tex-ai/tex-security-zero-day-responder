# Systems

One page a system we run, named after it: `systems/<name>.md`.

```markdown
# billing-api

- **Owner:** Payments (#payments-oncall)
- **Where:** AWS ECS, us-east-1, behind the public load balancer

## Runs

- Ruby 3.3.10 (Dockerfile `FROM ruby:3.3.10-slim`, acme/billing-api, 2026-12-01)
- Rails 8.0.2 (Gemfile.lock, 2026-12-01)
- PostgreSQL 17.4 (RDS, said by Dana in a session, 2026-12-03)

## Briefings

- [2026-11-19 ruby2shell](../briefings/2026-11-19-ruby2shell.md): affected, patched 2026-11-20
```

Internet-facing or not belongs under **Where**: it decides how urgent a
fix is.
