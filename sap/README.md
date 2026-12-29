# Procurement automation · Three decisions before a write

**Danyil Nikulin** · Excel VBA and SAP GUI Scripting · [Portfolio](../README.md)

[Download the interactive demo](https://github.com/dnikul/applied-portfolio/raw/refs/heads/main/sap/ProcurementDemo.html) and open the HTML file in a browser. No installation, SAP account or spreadsheet macros are needed. [View the source](ProcurementDemo.html).

In my supply chain work I used Excel and SAP GUI Scripting to change purchase requisitions, inspect orders and export reports. This public reconstruction uses 11 fictional records. The checks below illustrate how an operator could decide what to do next. They do not reproduce the original SAP screens or business rules.

## Try it in one minute

| Workflow | Change one input | Observe |
| --- | --- | --- |
| Purchase requests | In R02, correct the observed material to `M-02`. | The quantity is ready for review. R04 still needs reconciliation because a timeout left the save uncertain. |
| Order closure | In P03, reduce outstanding units from 6 to 0. | The order becomes a candidate for a closure check. No delivery flag is set automatically. |
| Export checks | In E03, change the match count from 2 to 1. | A unique order item can enter the report. E02 stays out because it has no match. |

The export table simulates a comparison of ME2M and SQ01 results after extraction. The MD04 example uses a combined order and line key because a single order may contain several items. A confirmed row is skipped. A timeout takes precedence over a fresh attempt.

## Inspect the Excel version

[ProcurementDemo.bas](ProcurementDemo.bas) contains the decision function and sample records. In a blank desktop Excel workbook, open the VBA editor, choose **File → Import File**, select the downloaded module and run **BuildProcurementDemo**. The macro creates a new, unsaved workbook with a filterable decision log. It does not write to your active sheet or connect to SAP.

The Test column compares the computed result with the expected decision for each example. The Excel log is a snapshot. Edit the sample array and rerun the macro to test different inputs, or use the interactive HTML version. Whole units and exact keys are simplifying assumptions for this demo.

## What carries over to other teams?

A housing coordinator sending reminders faces the same uncertainty as an operator waiting for SAP to save. If a submission times out, check the message history before sending again. A small decision log gives the next person enough context to resume the queue.
