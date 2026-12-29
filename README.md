# Applied portfolio

**[Danyil Nikulin](https://github.com/dnikul)** · Business analysis, automation and applied AI

**[Start here · Two workflow demos](DEMO.md)** — Follow a training conversation and decide how to resume an interrupted batch. No setup required.

## Code samples

The standalone examples use fictional data. The Chicago notebook requires a separate public dataset. The assistant and SAP examples isolate decisions from private systems. They run without external accounts or API keys.

| Project | What to try | Code |
| --- | --- | --- |
| [Chicago food inspections](cases/inspections.md) | Compare a baseline, logistic regression, a decision tree and a random forest | [Python notebook](chicago/inspections.ipynb) · CSV required |
| [Senior Bot](cases/directory.md) | Match directory entries and flag duplicates for review | [Python pipeline](https://github.com/dnikul/senior-clubs-data-pipeline) |
| [Multilingual knowledge assistant](cases/assistant.md) | Decide when to answer, clarify or escalate | [JavaScript routing example](decisions.cjs) |
| [Supply chain automation](cases/operations.md) | Resume an interrupted batch without repeating confirmed updates | [JavaScript recovery planner](decisions.cjs) |
| [Product analytics](cases/cohorts.md) | Exclude incomplete weeks from revenue comparisons | [SQLite query](cohorts.sql) |
| [Flappy Red](cases/game.md) | Restore player progress after a reload and recover from damaged data | [JavaScript save logic adapted from the team project](progress.cjs) |

## Try the examples

Start with [the SQL query](cohorts.sql) or [the decision functions](decisions.cjs). The [tests](portfolio.test.cjs) cover missing permissions, ambiguous matches, interrupted batches and incomplete cohorts.

Run from the repository root with Node.js 24. No package installation is required.

```sh
node --test portfolio.test.cjs
node progress.cjs
```

The SQL example runs in memory. All inputs are in the repository.
