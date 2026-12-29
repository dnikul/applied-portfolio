# SAP automation · Two offline demos

Download either HTML file and open it in a browser. Both use fictional data. No SAP login, Excel installation or email account is required.

| Workflow | Download | Inspect |
| --- | --- | --- |
| 24 orders from requisition to delivery notice | [OrderFlow.html](https://github.com/dnikul/applied-portfolio/raw/refs/heads/main/sap/OrderFlow.html) | [JavaScript and HTML](OrderFlow.html) |
| 100 purchase requisition updates | [ProcurementDemo.html](https://github.com/dnikul/applied-portfolio/raw/refs/heads/main/sap/ProcurementDemo.html) | [VBA reference](ME52N_Reference.bas) |

## 01 · From MD04 to Outlook

Select **Run workflow**. The simulation adapts the steps in my Excel and SAP GUI workflows into a single interactive sequence. Select any row to pause and inspect its documents. **Step** advances the active queue by one action.

1. **MD04** · Find the requisition, verify the quantity, create a purchase order and record its number.
2. **ME2ON** · Collect all outbound delivery numbers. One order can produce multiple deliveries.
3. **VL02N** · Check quantities and confirm goods issue for each outbound delivery.
4. **VL31N** · Create one inbound delivery for the PO and date, then verify the result in MD04.
5. **Outlook** · Select **Review email** to inspect the consolidated table. Download an EML draft or simulate sending. The recipient uses a reserved invalid domain. No message is transmitted.

**Try a failure.** Reset and choose **Exceptions on rows 3 and 6**. Row 3 has no matching requisition and is excluded from the notice. Row 6 loses confirmation for its second goods issue. Select **Verify existing posting** and then **Resume**. This models a manual check that the posting already exists. It does not repeat the posting.

The standard run produces 24 verified rows and 32 goods issues. The exception run produces 23 verified rows and 30 goods issues. **Export CSV** includes all rows, even those excluded from the email. These are simulated outcomes, not production metrics.

## 02 · Updating 100 purchase requisitions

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
