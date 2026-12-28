# Senior Bot · Matching directory records

**Data collection and enrichment** · Python, Requests, Beautiful Soup, pandas

The initial extraction produced **1,144 directory records** for senior clubs in Poland. That figure counts source listings. It says nothing about how many contacts were found or verified.

I collected listings, removed duplicate rows and used normalized page URLs to connect search results to organization profiles. The original matching logic also allowed partial names. That helps with spelling variations but risks merging unrelated groups.

## A stricter alternative

The [public example](../decisions.cjs) uses a fictional directory and requires a unique match on normalized name and town.

| Input | Result | Reason |
| :--- | :--- | :--- |
| OAK CIRCLE, Hilltown | A | Case and whitespace normalize |
| Oak, Hilltown | Unmatched | A substring is insufficient |
| Oak Circle, town missing | Review | The same name appears in two towns |

This trades coverage for fewer speculative matches. To quantify that trade-off, I would manually label a sample of accepted and rejected pairs and report precision and recall separately.

[← Back to portfolio](../README.md)

## Run the Python edition

[Open the standalone repository](https://github.com/dnikul/senior-clubs-data-pipeline) to try the URL-based matching pipeline on synthetic CSV files. The JavaScript example above explores name and town matching separately.
