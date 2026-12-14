# BSAN 726: Enterprise Data Management

Code I wrote for BSAN 726 (Enterprise Data Management) at the University of Kansas, Fall 2026. The course covered database design, SQL, data warehousing, graph databases and big data tools.

**Blog:** [My reflections on the course on Medium](https://medium.com/@ben.egin.spam)

## Contents

| Folder | What it contains | Tools |
|---|---|---|
| `1_relational_database_sql` | DDL for a sales (PURCHASE) database, SQL queries with joins, aggregation and subqueries, data quality checks, and queries on a restaurant orders database | Oracle SQL |
| `2_data_warehouse` | A SALES data warehouse built from the PURCHASE database: three dimension tables with surrogate keys, a fact table, foreign keys, and reconciliation queries that compare the warehouse with its source. Includes the star schema diagram | Oracle SQL, draw.io |
| `3_graph_database` | Cypher queries on the 2017 international trade network, a Cypher vs. SQL comparison, and a check of a GenAI query that ran but returned the wrong result | Neo4j, Cypher |
| `4_spark` | PySpark analysis of Kansas City 311 call center data and an example of why schema inference matters | PySpark, Google Colab |

## How to run

- **SQL:** run `purchase_database_ddl.sql` first to create the tables, then load the course data and run the query files in Oracle SQL Developer. `sales_data_warehouse.sql` runs as one script (F5).
- **Cypher:** create a blank Neo4j sandbox, run the two `LOAD CSV` commands at the top of `trade_network_queries.cypher`, then run the queries one at a time.
- **Spark:** open a Google Colab notebook, upload the CSV file and run `kc_311_spark_analysis.py` cell by cell.

## Notes

This repository contains only my own code. It does not include assignment questions, exam material or course data files.
