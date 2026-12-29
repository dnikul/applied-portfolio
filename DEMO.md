# Two workflow demos
**Danyil Nikulin** · [Full portfolio](README.md) · [LinkedIn](https://www.linkedin.com/in/-danyilnikulin/)

Open the questions below to follow two decisions. The first example replays a tested conversation from my thesis. The second reconstructs a workflow from my supply chain work using fictional records.

## 01 / How does the assistant understand a two-word reply?

My bachelor's project is a multilingual Telegram assistant for employee training. It searches internal guidance before answering. In this training exercise, the procedure depends on when a ceramic piece breaks.

> **Employee** — What if a piece breaks?  
> **Assistant** — Before or during firing?  
> **Employee** — During firing

<details>
<summary><strong>What does the assistant search for now?</strong></summary>

The conversation manager combines all three turns. In plain English, the search is now about **what to do if a piece breaks during firing**. Searching for “During firing” alone could retrieve general kiln instructions.

The offline test checks that the original question, the clarification prompt and the short reply all reach the next retrieval query. The test stops short of claiming that a model supplied the correct procedure.

</details>

<details>
<summary><strong>How could this apply to accommodation enquiries?</strong></summary>

> **Student** — Can I extend my stay?  
> **Assistant** — Do you mean extending a confirmed booking or holding a room while you decide?  
> **Student** — A confirmed booking.

The assistant could now retrieve the extension procedure. A coordinator would still need to verify availability before promising the room. This is a proposed adaptation using fictional dialogue.

</details>

**Verification** · 72 offline tests passed on 29 December 2026. The suite used a local Chroma database with fixed test vectors and simulated model and Notion calls. This replay illustrates conversation handling. Live answer quality remains a separate evaluation.

[Explore the assistant design](cases/assistant.md)

## 02 / Would you rerun this batch?

I originally built more complex tools in Excel VBA to automate SAP through SAP GUI Scripting. These simplified browser demos use fictional data to show the main steps, checks and decisions. They never connect to SAP or send email.

[Follow 24 orders from MD04 to Outlook](https://dnikul.github.io/applied-portfolio/sap/OrderFlow.html) to see how one lost confirmation can interrupt a delivery queue. The simulated email includes only verified orders.

**[Run the 100-row simulation](https://dnikul.github.io/applied-portfolio/sap/ProcurementDemo.html)** · [Read the VBA source](sap/ME52N_Reference.bas)

Try the optional timeout on row 12. The queue stops because the system cannot confirm whether the last update was saved.

I used Excel VBA and SAP GUI Scripting to automate repetitive supply chain updates. Recording the outcome for each row helps an operator resume work after an interruption.

| Item | Last recorded event |
| --- | --- |
| A | Save confirmed |
| B | Connection lost immediately after submission |
| C | Invalid input rejected before submission |
| D | Still in the queue |

<details>
<summary><strong>Which row can the operator start immediately?</strong></summary>

**D** is ready. Skip A. Correct C before retrying. Check B in the destination system first. The update may have succeeded even though the confirmation never arrived.

| Item | Action from the sample planner |
| --- | --- |
| A | Skip |
| B | Reconcile |
| C | Retry after correction |
| D | Start |

[Inspect the planner](decisions.cjs) · [See the automated tests](portfolio.test.cjs) · [Read the case study](cases/operations.md)

</details>

<details>
<summary><strong>How would this prevent duplicate follow-ups?</strong></summary>

If an email service times out after a reminder is submitted, mark the enquiry for review. Check the message history before trying again. A confirmed booking should also stop pending reminders.

</details>

## A first pilot for a housing team

I would start by mapping how one enquiry moves from first contact to booking. Then I would test a shared queue with an owner, requested dates, budget, last contact and next action for each enquiry. The team could review overdue follow-ups and compare time to first reply before and after the pilot.

[Browse all projects →](README.md)
