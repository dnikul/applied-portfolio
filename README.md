# Applied portfolio

**[Danyil Nikulin](https://github.com/dnikul)** · Business analysis, automation and applied AI

**[Visit my portfolio website](https://dnikul.github.io/applied-portfolio/)** — a browser-ready overview of technical projects, code and demos.

**[Two workflow examples](DEMO.md)** — Follow a training conversation and decide how to resume an interrupted batch. No setup required.

**[SAP automation · Two browser demos](sap/README.md)** · [Order flow to Outlook](https://dnikul.github.io/applied-portfolio/sap/OrderFlow.html) · [100 ME52N updates](https://dnikul.github.io/applied-portfolio/sap/ProcurementDemo.html)

I originally built more complex tools in Excel VBA to automate SAP through SAP GUI Scripting. These simplified browser demos use fictional data to show the main steps, checks and decisions. They never connect to SAP or send email.

## Code samples

The standalone examples use fictional data. The Chicago notebook requires a separate public dataset. The assistant and SAP examples isolate decisions from private systems. They run without external accounts or API keys.

| Project | What to try | Code |
| --- | --- | --- |
| [Chicago food inspections](cases/inspections.md) | [View original results and charts](https://dnikul.github.io/applied-portfolio/chicago/results.html) | [Python notebook](chicago/inspections.ipynb) · CSV required |
| [Senior Bot](cases/directory.md) | Match directory entries and flag duplicates for review | [Python pipeline](https://github.com/dnikul/senior-clubs-data-pipeline) |
| [Multilingual knowledge assistant](cases/assistant.md) | Decide when to answer, clarify or escalate | [JavaScript routing example](decisions.cjs) |
| [Supply chain automation](sap/README.md) | Verify purchase requisition changes after saving | [Original VBA · execution disabled](sap/ME52N_Reference.bas) · [Run demo](https://dnikul.github.io/applied-portfolio/sap/ProcurementDemo.html) |
| [Product analytics](cases/cohorts.md) | Exclude incomplete weeks from revenue comparisons | [SQLite query](cohorts.sql) |
| [Flappy Red](cases/game.md) | Fly through gaps and collect golden eggs | [Play now](https://dnikul.github.io/applied-portfolio/flappy-red/) · [Save tests](progress.cjs) |

## Play Flappy Red

[Play in your browser](https://dnikul.github.io/applied-portfolio/flappy-red/). Select Play, then tap, click or press Space to jump. The silent edition of our team project runs in your browser and saves progress locally when browser storage is available.

## Try the examples

Start with [the SQL query](cohorts.sql) or [the decision functions](decisions.cjs). The [tests](portfolio.test.cjs) cover missing permissions, ambiguous matches, interrupted batches and incomplete cohorts.

Run from the repository root with Node.js 24. No package installation is required.

```sh
node --test portfolio.test.cjs
node progress.cjs
```

The SQL example runs in memory. All inputs are in the repository.
