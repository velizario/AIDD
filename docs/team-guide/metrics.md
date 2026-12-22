# Metrics

Measure the last three months **before** you start, then monthly. `/aidd:health` reads the ones marked * from git.

| Question | Measure | Want |
|---|---|---|
| Are we faster? | Merged changes per week *; time to merge * | Better than before |
| Is it still stable? | Share of releases that cause an incident or rollback; reverts and hotfixes * | No worse than before |
| Do agents do the work? | Agent share of merged changes * | Rising, but never a target by itself |
| Is the output good? | Share of agent changes that people had to correct; share that pass the pipeline first time | Improving |
| Is it worth it? | Model cost per merged change (from your provider's usage page) | Known and stable |
| Do people want it? | Two questions to the team each month: does it help, and what annoys you? | Majority would keep it |

- Look at speed and stability **together**. Faster with more incidents is not a success.
- Measure the process, never individual people.
- Small numbers mislead. Below about 10 changes, read the changes instead of the averages.
