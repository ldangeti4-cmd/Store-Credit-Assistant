# Store Credit Chatbot (Text-to-SQL)

A GenAI chatbot that lets business users ask questions about store credits, sales, and deals in plain English. It turns each question into a safe, read-only SQL query against a retail data warehouse.

## Why I built this

Business teams often wait on data engineers for simple answers like "Which stores got the most credit last month?" or "Why didn't this sale earn credit?" This project combines my background in SQL and data engineering with Azure OpenAI to make store credit data accessible through natural language.

All data in this repository is fictional and was created for demonstration purposes.

## Features

- Ask questions in plain English and get answers from the data warehouse
- Automatically generates SQL from the question using the database schema as context
- Shows the generated SQL alongside the answer for transparency
- Read-only guardrails: only SELECT queries are allowed
- Understands the store credit business rules (store status, deal validity, monthly caps)

## Safety and guardrails

- Only SELECT statements are executed. INSERT, UPDATE, DELETE, and DROP are blocked.
- The database user has read-only permissions.
- API keys and connection strings are stored in environment variables, never in code.
- The generated SQL is always shown to the user for transparency.

## Challenges and what I learned

- Giving the LLM the right context: including the schema and business rules in the prompt made the generated SQL much more accurate.
- Handling NULL dates in SQL: BETWEEN excludes deals with no end date, so the deal-validity check needs explicit NULL handling.
- Preventing duplicate credits: the load procedure needs a check so re-running it does not insert the same credits twice.
