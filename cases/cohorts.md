# How much revenue does each install generate?

**Product analytics** · Spreadsheet analysis reconstructed in SQLite

A weekly cohort includes everyone who installed during that week, including people who never paid. I divide cumulative revenue by the original number of installs. Dividing by paying users instead answers a different question.

## Worked example

The [SQL query](../cohorts.sql) uses fictional installs on two Mondays. One user pays $12 on day one and another $6 exactly seven days later. The second user in that cohort pays nothing.

| Install cohort | Installs | First 7 days per install | First 14 days per install |
| :--- | ---: | ---: | ---: |
| Jan 5 | 2 | $6 | $9 |
| Jan 12 | 1 | $0 | — |

The observation period ends just before Jan 19. The younger cohort has a real zero in week one. Its second week is still unknown. Treating that blank as zero would make a newer cohort look artificially weak.

The query returns cents and uses an exclusive upper bound. [Tests](../portfolio.test.cjs) verify the boundary payment, denominator and missing period. With installs spread across a week, I would calculate age from each install timestamp before aggregating.

[← Back to portfolio](../README.md)
