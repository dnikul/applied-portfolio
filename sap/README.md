# Updating 100 purchase requisitions

[Download the offline simulation](https://github.com/dnikul/applied-portfolio/raw/refs/heads/main/sap/ProcurementDemo.html) · [Inspect the original VBA logic](ME52N_Reference.bas) · [Browser source](ProcurementDemo.html)

In supply chain operations I used Excel VBA and SAP GUI Scripting to update quantities and delivery dates in ME52N. A batch can fail halfway through a save. How does the operator know which documents to check before trying again?

## One-minute walkthrough

Open the downloaded HTML file in a browser. Choose **Fast** and select **Run automation**. Click a row to pause and inspect its history. Resume to finish, then use **Export CSV** to review all 100 records.

| Example | What happens |
| --- | --- |
| Row 1 | Check the material, update quantity and delivery date, save, reopen and verify both fields. |
| Row 3 | The material differs from Excel. Skip this row before editing and continue. |
| Row 5 | Reject a zero quantity before opening the requisition. |
| Row 12, optional | Select **Reset**, enable the timeout and run again. The save result is unknown. Stop and reconcile before retrying. |

The default batch finishes with 87 verified and 13 rejected. The timeout run leaves 9 verified, 2 rejected, 1 uncertain and 88 queued. These are deterministic sample outcomes. Playback time does not measure SAP performance.

## Source and scope

The [reference module](ME52N_Reference.bas) comes from an Excel macro used for quantity and date changes. The public copy uses an example layout name and English headers. Its entry point exits before opening a session. Look at **ProcessRow** for the distinction between an input error, an uncertain save and failed verification after saving. **ReadMaterial** handles a missing material column through the item detail view.

The interactive version models these steps in JavaScript with fictional rows. It never opens SAP. The CSV includes a per-row event history. The [earlier Excel exercise](ProcurementDemo.bas) covers separate checks for order closure and report matching.

[Back to portfolio](../README.md)
