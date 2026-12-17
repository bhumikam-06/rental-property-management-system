# Rental Property Management System

A SQL database that helps small landlords track properties, units, tenants and monthly rent, so that dues are not missed. It produces three reports in SQL: vacancy, overdue rent and income per property.

DBMS mini-project, Department of Electronics and Communication Engineering, Siddaganga Institute of Technology, Tumakuru. Academic year 2026–2027.

| Sl. No. | Name | USN |
|---|---|---|
| 1 | Bhavani M | 1SI24EC022 |
| 2 | Bhumika M | 1SI24EC023 |
| 3 | Chandan Vasishta G | 1SI24EC024 |
| 4 | Channabasav Kittur | 1SI24EC025 |

**Full report:** [report/Rental_Property_Management_System_Report.pdf](report/Rental_Property_Management_System_Report.pdf)

---

## Problem statement

Small landlords track tenants and rent in notebooks and spreadsheets, so dues are missed. This project builds a SQL database for properties, units, tenants and rent payments that rejects invalid data and generates vacancy, overdue-rent and income reports.

## Schema

Four tables, normalised to 3NF:

```
Property(property_id, name, city, owner_name)
Unit(unit_id, property_id, unit_type, monthly_rent, status)
Tenant(tenant_id, name, phone, unit_id, move_in_date)
RentPayment(payment_id, tenant_id, pay_month, amount, status)
```

![ER diagram](images/fig_er_diagram.png)

```mermaid
erDiagram
    PROPERTY ||--o{ UNIT : has
    UNIT ||--o| TENANT : "occupied by"
    TENANT ||--o{ RENTPAYMENT : pays
    PROPERTY { int property_id PK
               varchar name
               varchar city
               varchar owner_name }
    UNIT { int unit_id PK
           int property_id FK
           varchar unit_type
           decimal monthly_rent
           varchar status }
    TENANT { int tenant_id PK
             varchar name
             char phone UK
             int unit_id FK
             date move_in_date }
    RENTPAYMENT { int payment_id PK
                  int tenant_id FK
                  char pay_month
                  decimal amount
                  varchar status }
```

### Constraints

| Constraint | Rule |
|---|---|
| `chk_rent` | `CHECK (monthly_rent > 0)` |
| `uq_tenant_phone` | `UNIQUE (phone)`: no two tenants share a phone number |
| `uq_tenant_unit` | `UNIQUE (unit_id)`: at most one current tenant per unit |
| `uq_tenant_month` | `UNIQUE (tenant_id, pay_month)`: one payment record per tenant per month |
| `chk_type`, `chk_status`, `chk_pay_status` | Allowed values for unit type, unit status and payment status |
| `fk_unit_property` | `ON DELETE RESTRICT`: a property with units cannot be deleted |
| `fk_pay_tenant` | `ON DELETE CASCADE`: deleting a tenant removes their payment history |

## Repository structure

```
rental-property-management-system/
├── README.md
├── rental_property_management.sql   # all SQL in one file (see parts below)
├── report/
│   └── Rental_Property_Management_System_Report.pdf
└── images/                          # ER diagram, block diagram, charts and a
                                     # console screenshot of every query
```

`rental_property_management.sql` is organised in four parts:

| Part | Contents |
|---|---|
| 1 | Schema: `CREATE DATABASE rental_db` and the 4 tables with all constraints |
| 2 | Sample data: 5 properties, 20 units, 11 tenants, 33 payments (Oct–Dec 2026) |
| 3 | Queries Q1–Q10 and the bonus `RANK()` query |
| 4 | 6 integrity tests, commented out because each one is meant to fail |

## How to run

You need MySQL 8.0.16+ or MariaDB 10.2+. Earlier MySQL versions ignore `CHECK` constraints.

**MySQL Workbench:** open `rental_property_management.sql` and press the lightning-bolt button to run the whole file. Each query's result opens in its own tab.

**Command line:**

```bash
mysql -u root -p -t < rental_property_management.sql
```

(Use `mariadb` in place of `mysql` on MariaDB.)

**Integrity tests:** in Part 4, remove the `-- ` in front of one statement and run just that line. The database should reject it with the error written in the comment above it.

> The file drops and recreates `rental_db` each time, so it can be rerun safely.
> Q9 (tenant move-in) changes data, so Q10 and the bonus query show the state after it.
> Q6 uses `CURDATE()`, so it returns the current month's dues. The screenshots were captured on 17 Dec 2026.

## Queries

| # | Query | SQL feature | Result on sample data |
|---|---|---|---|
| Q1 | Vacant 2BHK units under a given rent, sorted by rent | `WHERE`, `ORDER BY`, session variable | 4 units (403, 304, 303, 103) |
| Q2 | Total rent collected per property per month | `GROUP BY`, `SUM`, 4-table join | 15 rows; Dec total Rs. 1,57,000 |
| Q3 | Properties with more than 2 vacant units | `HAVING` | Sri Sai Residency, Lakeview Homes |
| Q4 | Tenant + unit + property details | `JOIN` | 11 rows |
| Q5 | Units with no tenant | `LEFT JOIN … IS NULL` | 9 units |
| Q6 | Pending / late payments for the current month | `DATE_FORMAT(CURDATE())` | 3 Pending (Rs. 39,500) + 1 Late |
| Q7 | Tenants paying above the average rent | Scalar subquery, `AVG` | 5 tenants (avg Rs. 17,863.64) |
| Q8 | Tenants who were never late | `NOT EXISTS` | 7 tenants |
| Q9 | Mark a unit Occupied when a tenant moves in | `INSERT` + `UPDATE` with subquery | Unit 403 → Occupied |
| Q10 | `CREATE VIEW vw_vacant_units` | View | 8 vacant units |
| Bonus | Rank properties by total income | `RANK() OVER` | Green Valley Apartments #1, Rs. 2,12,000 |

### Sample output

Overdue rent report (Q6):

![Q6 output](images/q06_pending_late_current_month.png)

Income ranking (bonus):

![Income ranking](images/fig_income_rank.png)

Integrity tests: all six invalid statements are rejected.

![Constraint tests](images/constraint_tests.png)

Screenshots of every query's output are in [`images/`](images).

## Test summary

17 of 17 tests passed: 11 functional tests (one per query) and 6 integrity tests (CHECK, UNIQUE, FOREIGN KEY, ON DELETE RESTRICT). See Section 6 of the report.

## Tools

MariaDB 10.11 (MySQL 8.0 compatible) · MySQL Workbench / command-line client · Python 3 + Matplotlib (charts) · Git and GitHub
