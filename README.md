# Hotel Reservation Management System

**Author:** Moussa islem Bedboudi  
**Student ID:** GH1049242

A relational database for a hotel, written in SQL for MariaDB. It manages customers, rooms, reservations, payments, services and employees.

## ER diagram

![ER diagram](docs/er_diagram.png)

## Repository contents

| File | Purpose |
|---|---|
| [sql/01_create_database.sql](sql/01_create_database.sql) | Creates the database, 8 tables and 2 triggers |
| [sql/02_sample_data.sql](sql/02_sample_data.sql) | Adds fictional sample data |
| [sql/03_queries.sql](sql/03_queries.sql) | Queries, data operations and constraint tests |
| [docs/er_diagram.png](docs/er_diagram.png) | ER diagram (also available as [SVG](docs/er_diagram.svg)) |

## How to run

You need MariaDB and DBeaver. The scripts were tested on MariaDB 13.0.

1. Connect to your MariaDB server in DBeaver.
2. Open each script in the `sql` folder and press **Alt+X**, in order: `01`, `02`, `03`.
3. Refresh the connection to see the `hotel_management` database.

Run scripts `01` and `02` only once. To start again, run `DROP DATABASE hotel_management;` first. This deletes all its data.

## Tables

| Table | Stores |
|---|---|
| `Customers` | People who make bookings |
| `Room_Types` | Room categories, prices and maximum guests |
| `Rooms` | Individual rooms and their status |
| `Reservations` | Which customer booked which room, and when |
| `Payments` | Payments for each reservation |
| `Employees` | Hotel staff |
| `Services` | Extras such as breakfast and laundry |
| `Reservation_Services` | Services requested for each reservation |

## Relationships

- One room type has many rooms.
- One customer has many reservations.
- One room has many reservations, on different dates.
- One reservation has many payments.
- Reservations and services are many-to-many, linked by `Reservation_Services`.
- `Employees` is not linked to another table.

## Data rules

- **Keys:** every table has a primary key, and foreign keys prevent links to missing records.
- **Unique values:** customer emails, employee emails and room numbers cannot repeat.
- **Checks:** check-out must be after check-in, and prices, amounts and quantities must be above zero.
- **Triggers:** a room cannot be booked twice for overlapping dates.

## Normalization

The design follows third normal form. Each fact is stored once: for example, the price is kept in `Room_Types` and not repeated for every room. Bill totals are calculated by a query instead of being stored.

## What the queries show

- Joins: reservations with customer and room details
- Subqueries: rooms available for chosen dates, and the bill for each reservation
- Aggregations: monthly income, most requested services, and average stay per room type
- Data operations: insert, update and delete, using a transaction
- Constraint tests: statements that should fail, left commented out

## Known limitations

- `Room_Status` is updated manually.
- Changing a room or service price also changes the calculated bills of past reservations.
- The number of guests is not stored, so `Max_Guests` is used for searching only.
