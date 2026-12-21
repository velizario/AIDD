# Architecture: <service-name>

TODO: fill in during the repo assessment. Agents read this to understand where things belong. Keep it current; outdated architecture docs are worse than none.

## Context

Where this service sits in the system: who calls it, what it calls.

```
<upstream> ──► <service-name> ──► <downstream>
```

## Main flows

### Flow 1: <name>
1. ...
2. ...

## Components

| Package / module | Responsibility |
|---|---|
| ... | ... |

## Data

| Store | What it holds | Owner |
|---|---|---|
| ... | ... | this service |

## Integrations

| System | Protocol | Contract file |
|---|---|---|
| ... | REST / queue / topic | `api/...` |

## Deployment

- Runtime: TODO (containers, VMs, serverless)
- Environments: TODO
- Config and secrets: TODO
