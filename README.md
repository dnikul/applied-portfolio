# Applied portfolio

**[Danyil Nikulin](https://github.com/dnikul)** · Business analysis, automation and applied AI

Six projects, each explained through one decision. The code samples are standalone reconstructions using fictional data. They isolate a small part of each problem so you can test it without accounts or API keys.

| Project | Decision | Original tools |
| :--- | :--- | :--- |
| [Multilingual knowledge assistant](cases/assistant.md) | Answer, clarify or escalate? | Python, ChromaDB, Gemini, Telegram |
| [Supply chain automation](cases/operations.md) | Can a batch resume safely after a timeout? | SAP GUI Scripting, Excel VBA |
| [Senior Bot](cases/directory.md) | When is a directory match reliable? | Python, Beautiful Soup, pandas |
| [Product analytics](cases/cohorts.md) | What counts as a full week of revenue? | Spreadsheets |
| [Chicago food inspections](cases/inspections.md) | Which prediction errors matter most? | scikit-learn |
| [Flappy Red](cases/game.md) | What should survive a browser refresh? | JavaScript, HTML5 Canvas |

## Try the examples

Start with [the SQL query](cohorts.sql) or [the decision functions](decisions.cjs). The [tests](portfolio.test.cjs) cover missing permissions, ambiguous matches, interrupted batches and incomplete cohorts.

Run from the repository root with Node.js 24. No package installation is required.

```sh
node --test portfolio.test.cjs
```

The SQL example runs in memory. All inputs are in the repository.
