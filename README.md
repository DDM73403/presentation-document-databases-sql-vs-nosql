# Document Databases and SQL vs NoSQL

Topic A06, basic track (theoretical presentation) · Team Project – IT · Vistula University · December 2026

We compare relational databases (PostgreSQL) and document databases (MongoDB) using one small example:
an online shop with categories, products, tags, flexible attributes and reviews, stored in both databases.

## Authors and contributions

| Name | Student ID | GitHub | Contribution |
|---|---|---|---|
| Daisy D Mwale | 73403 | [DDM73403](https://github.com/DDM73403) | Relational part: PostgreSQL schema (`schema.sql`), example data and SQL queries (`queries.sql`), slides on SQL, normalisation, constraints, transactions and indexes. Presents the introduction and part 1. |
| Kunashe Mutabeni | 73477 | [kuna73477](https://github.com/kuna73477) | Document part: MongoDB example (`queries.js`), diagrams (`doc/diagrams.md`), slides on documents, queries, aggregation, consistency, scaling and modelling. Presents parts 2 and 3. |
| Both | – | – | Comparison, conclusions, slides and this README. |

Individual work is visible in the commit history. Each of us has a full copy of this repository on our own GitHub account.

## Links

- GitHub repository (Daisy D Mwale, 73403): https://github.com/DDM73403/presentation-document-databases-sql-vs-nosql
- GitHub repository (Kunashe Mutabeni, 73477): https://github.com/kuna73477/presentation-document-databases-sql-vs-nosql
- YouTube recording: https://youtu.be/zJUbx9OTQzg?is=OXGiECLTKIhiepjg
- PowerPoint (editable, with speaker notes): [presentation .pptx](presentation%20.pptx)

## Learning objectives

After watching, you should be able to:

1. Explain what SQL (relational) and NoSQL (document) databases are and how they store data.
2. Model the same data in tables and in documents, and explain each decision.
3. Compare queries: JOIN and GROUP BY in SQL, find and the aggregation pipeline in MongoDB.
4. Explain consistency: ACID transactions in SQL and single-document atomicity in MongoDB.

5. Decide when to use which database, and which rules the database checks versus the application.

## Contents and timestamps

Planned times, will be updated after the recording.

- 00:00 Introduction: team, learning objectives, basic terms, what SQL vs NoSQL means, our example shop (slides 1–7)
- 08:00 Part 1: Relational databases and SQL: key terms, tables, normalisation, JOIN, constraints, transactions, indexes (slides 8–16)
- 22:00 Part 2: Document databases (MongoDB): key terms, documents, queries, aggregation, indexes, transactions, scaling (slides 17–25)
- 36:00 Part 3: Modelling the same data twice: embedding vs references, denormalisation, schema, diagrams, who checks the rules (slides 26–37)
- 55:00 Conclusions: comparison, common mistakes, when to use which, summary, references (slides 38–43)

## Repository structure

| Path | Content |
|---|---|
| `presentation .pptx` | Slides with full speaker notes |
| `database/postgres/schema.sql` | The 4 tables (category, product, product_tag, review), constraints and indexes |
| `database/postgres/queries.sql` | Example data and queries Q1–Q10 shown on the slides |
| `database/mongo/queries.js` | The same data as MongoDB documents and queries M1–M9 |
| `doc/diagrams.md` | Diagrams of the relational model and the document model |

## Trying the examples (optional)

PostgreSQL:

    psql -d catalogue -f database/postgres/schema.sql
    psql -d catalogue -f database/postgres/queries.sql

MongoDB:

    mongosh "mongodb://localhost:27017/catalogue" database/mongo/queries.js


Note: the last three statements of Q7 fail on purpose, to show that PostgreSQL blocks invalid data.
All names and products in the example are made up.

## References

- PostgreSQL documentation: https://www.postgresql.org/docs/
- MongoDB manual (data modeling, aggregation, transactions): https://www.mongodb.com/docs/manual/
- E. F. Codd (1970), "A Relational Model of Data for Large Shared Data Banks", Communications of the ACM 13(6).
- M. Kleppmann (2017), Designing Data-Intensive Applications, O'Reilly, chapters 2 and 7.
- Diagrams drawn with Mermaid (rendered by GitHub).
