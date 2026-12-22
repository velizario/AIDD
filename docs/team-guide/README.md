# Team guide

How a team works with AIDD, beyond the commands. These are starting points: copy what you need into your own docs and adapt it. If you use an organisation overlay, keep your versions next to it.

| Document | Answers |
|---|---|
| [working-loop.md](working-loop.md) | Which path for which work, and who does what at each step |
| [definition-of-ready.md](definition-of-ready.md) | When a ticket is clear enough for an agent |
| [risk-tiers.md](risk-tiers.md) | How much human review a change needs |
| [readiness-gate.md](readiness-gate.md) | When a repo is ready for agents |
| [ai-usage-policy.md](ai-usage-policy.md) | What agents may see and do (template to approve) |
| [incidents.md](incidents.md) | What to do when an agent-written change breaks something |
| [metrics.md](metrics.md) | How to tell whether it works |
| [roles.md](roles.md) | Who owns what |

## Introducing it

1. **Agree the rules:** adapt the usage policy, the risk tiers and the constitution.
2. **Write down today's numbers** ([metrics.md](metrics.md)). Without them you can't tell later whether anything improved.
3. **Pick one repo** that passes the readiness gate and has regular work.
4. **Run it for a few weeks** with review mode `local`, small changes first. Note every time an agent goes wrong and what you changed to prevent it.
5. **Decide:** continue, adjust or stop. Only then add the next repo.
