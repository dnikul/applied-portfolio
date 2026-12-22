# What happens if a batch stops halfway through?

**Supply chain automation** · Excel VBA and SAP GUI Scripting

A spreadsheet is a convenient queue for repetitive work. The tricky part is knowing which rows are safe to run again. My approach uses an outcome for each item so that a colleague can investigate exceptions without repeating the entire batch.

## A fictional restart

| Item | Last observation | Next step |
| :--- | :--- | :--- |
| 1 | Save confirmed | Skip |
| 2 | Connection lost after submission | Check the destination first |
| 3 | Validation failed before submission | Correct the input before retrying |
| 4 | Never attempted | Start |

A timeout leaves two possibilities. The destination may have accepted the change, or the request may never have reached it. Replaying both cases automatically risks duplicating work.

The [sample planner](../decisions.cjs) only recommends actions. It uses unique item IDs, collapses duplicate queue entries and treats unknown outcomes conservatively. It does not connect to an ERP system.

[← Back to portfolio](../README.md)
