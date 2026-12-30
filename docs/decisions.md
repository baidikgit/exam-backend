# Decisions

## 1. Flyway owns the schema
- Choice: SQL migrations, with Hibernate set to `validate`.
- Rejected: Hibernate auto-generating tables.
- Consequence: every schema change is a new, reviewable SQL file.
