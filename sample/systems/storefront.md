# storefront (sample)

Sample data: an invented system.

- **Owner:** Shop team (#shop-oncall)
- **Where:** AWS ECS, eu-west-1, internet-facing behind a load balancer

## Runs

- Ruby 3.3.10 (Dockerfile `FROM ruby:3.3.10-slim`)
- Rails 8.0.2
- Puma 6.6.0
- PostgreSQL 17.4 (RDS)
