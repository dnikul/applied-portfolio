# Applied portfolio

**[Danyil Nikulin](https://github.com/dnikul)** · Business analysis, automation and applied AI

**[Start here · Two workflow demos](DEMO.md)** — Follow a training conversation and decide how to resume an interrupted batch. No setup required.

**[SAP automation · Two browser demos](sap/README.md)** · [Order flow to Outlook](https://github.com/dnikul/applied-portfolio/raw/refs/heads/main/sap/OrderFlow.html) · [100 ME52N updates](https://github.com/dnikul/applied-portfolio/raw/refs/heads/main/sap/ProcurementDemo.html)

## Code samples

The standalone examples use fictional data. The Chicago notebook requires a separate public dataset. The assistant and SAP examples isolate decisions from private systems. They run without external accounts or API keys.

| Project | What to try | Code |
| --- | --- | --- |
| [Chicago food inspections](cases/inspections.md) | Compare a baseline, logistic regression, a decision tree and a random forest | [Python notebook](chicago/inspections.ipynb) · CSV required |
| [Senior Bot](cases/directory.md) | Match directory entries and flag duplicates for review | [Python pipeline](https://github.com/dnikul/senior-clubs-data-pipeline) |
| [Multilingual knowledge assistant](cases/assistant.md) | Decide when to answer, clarify or escalate | [JavaScript routing example](decisions.cjs) |
| [Supply chain automation](sap/README.md) | Verify purchase requisition changes after saving | [Original VBA · execution disabled](sap/ME52N_Reference.bas) · [Interactive demo](sap/README.md) |
| [Product analytics](cases/cohorts.md) | Exclude incomplete weeks from revenue comparisons | [SQLite query](cohorts.sql) |
| [Flappy Red](cases/game.md) | Fly through gaps and collect golden eggs | [Browser game](flappy-red/index.html) · [Save tests](progress.cjs) |

## Play Flappy Red

[Download the single HTML file](https://github.com/dnikul/applied-portfolio/raw/refs/heads/main/flappy-red/index.html) and open it in a browser. Select Play, then tap, click or press Space to jump. The silent edition of our team project runs offline and saves progress locally when browser storage is available.

## Try the examples

Start with [the SQL query](cohorts.sql) or [the decision functions](decisions.cjs). The [tests](portfolio.test.cjs) cover missing permissions, ambiguous matches, interrupted batches and incomplete cohorts.

Run from the repository root with Node.js 24. No package installation is required.

```sh
node --test portfolio.test.cjs
node progress.cjs
```

The SQL example runs in memory. All inputs are in the repository.
