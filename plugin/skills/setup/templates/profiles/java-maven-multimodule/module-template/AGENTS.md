# AGENTS.md: <module-name>

What is specific to this service. The repo-wide rules are in the root `AGENTS.md`.

- **What it does:** TODO, one or two sentences.
- **Inputs:** TODO (REST base path, listeners, scheduled jobs)
- **Outputs:** TODO (responses, messages, calls to other services)
- **Data it owns:** TODO (tables, caches, indexes)
- **Specs:** capabilities `openspec/specs/<module-prefix>-*`

## Commands

```bash
mvn -B -pl <module-name> -am verify
```

## Pitfalls

TODO: one line each, as they come up.
