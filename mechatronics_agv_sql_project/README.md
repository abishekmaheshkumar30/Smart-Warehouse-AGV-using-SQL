# Smart Warehouse AGV Fleet & Material Tracking System

A MySQL portfolio project inspired by mechatronics, industrial automation, RFID tracking, and Industry 4.0. The database models an automated warehouse where Automated Guided Vehicles (AGVs) transport materials between checkpoints.

## Project objective
Design a relational database to manage AGVs, materials, RFID tags, warehouse checkpoints, transportation missions, mission events, sensor observations, and maintenance records. Use SQL to analyse fleet utilisation, mission completion, material movement, obstacle events, and maintenance needs.

**Database:** MySQL 8.0+

## Skills demonstrated
- Relational database design and normalization basics
- Primary keys, foreign keys, constraints, and data types
- INSERT statements and data manipulation
- INNER JOIN and LEFT JOIN
- Aggregate functions, `GROUP BY`, and `HAVING`
- Subqueries and Common Table Expressions (CTEs)
- Views
- Window functions (`RANK`, `ROW_NUMBER`, `AVG OVER`)
- Translating an industrial automation scenario into structured data

## Repository structure
```text
smart-warehouse-agv-sql/
├── README.md
├── application-writeup.md
└── sql/
    ├── 01_schema.sql
    ├── 02_sample_data.sql
    ├── 03_analysis_queries.sql
    └── 04_views.sql
```

## How to run
1. Install MySQL 8.0+ and open MySQL Workbench.
2. Execute `sql/01_schema.sql`.
3. Execute `sql/02_sample_data.sql`.
4. Run queries in `sql/03_analysis_queries.sql` individually.
5. Execute `sql/04_views.sql`, then query the views.

The schema creates a database named `smart_warehouse_agv`.

## Business and engineering questions answered
1. How many AGVs are available, active, charging, or under maintenance?
2. What is the mission completion rate for each AGV?
3. Which AGVs have completed the most transportation missions?
4. Which materials have been moved most frequently?
5. What is the average mission duration?
6. Which warehouse checkpoints record the most AGV visits?
7. How many obstacle events have been recorded by each AGV?
8. Which AGVs have low battery readings in the sample data?
9. Which AGVs have upcoming or overdue maintenance based on recorded service dates?
10. What is the daily trend in completed missions?

## Data and assumptions
- All records are fictional sample data created for this portfolio project.
- Sensor records represent stored observations, not live sensor connections.
- Battery percentage and sensor values are illustrative.
- Mission duration is calculated from recorded start and end timestamps.
- This is a database and analytics project, not a live AGV control system.

## Suggested GitHub description
A MySQL database project for a smart warehouse AGV system. Tracks RFID-tagged materials, AGV transportation missions, checkpoints, sensor events, and maintenance, with SQL analytics using joins, CTEs, views, and window functions.
