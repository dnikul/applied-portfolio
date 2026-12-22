# When should a training assistant ask a question?

**Bachelor's thesis in progress** · Python, Notion, ChromaDB, Gemini, Telegram

Employees can ask about the same procedure in different languages. I use retrieval-augmented generation (RAG) to ground the reply in training material and respond in the language of the latest message.

The hardest part is deciding whether the retrieved material actually settles the question. Consider a fictional equipment manual.

| Request | Evidence | Response |
| :--- | :--- | :--- |
| How do I reset it? | Two devices have different reset procedures | Ask which device |
| How do I reset the label printer? | One accessible procedure covers the question | Answer and cite the procedure |
| Can I skip the inspection? | The manual gives no exemption | Refer to a person |
| Show me a restricted checklist | The requester lacks access | Withhold the content |

[Read the routing example](../decisions.cjs) · [Check the cases](../portfolio.test.cjs)

The example takes access, ambiguity and evidence as inputs. It tests decision order. Measuring retrieval quality and model accuracy requires a separate evaluation with real questions.

[← Back to portfolio](../README.md)
