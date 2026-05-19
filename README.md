# Project 2: Airbnb Listings and Pricing Analysis

## Business Problem
An Airbnb regional team wants to understand listing performance, host revenue, pricing strategy,
and booking patterns across major Indian cities.
This project uses window functions and CTEs to answer 10 pricing and performance questions.

## Dataset Overview

| Table | Description | Rows |
|-------|-------------|------|
| `hosts` | Host profiles with superhost status | 8 |
| `listings` | Property details, room type, pricing | 12 |
| `bookings` | Guest bookings with check-in/out dates | 15 |
| `reviews` | Guest ratings (overall, cleanliness, communication) | 14 |

## SQL Concepts Used
- `RANK()`, `PERCENT_RANK()`, `NTILE()` — window functions for ranking and percentile
- `SUM() OVER (PARTITION BY ... ORDER BY ...)` — running totals
- `WITH ... AS` — CTEs for multi-step logic
- `CASE WHEN` — price bracket categorisation
- `PARTITION BY` — city-wise and room-type-wise analysis
- `HAVING` — post-aggregation filtering

## Key Business Questions Answered
1. Rank all listings within each city by average rating
2. Top earning host per city (CTE + RANK)
3. Price percentile of each listing within its room type
4. Running total of revenue per city over time
5. Average nights stayed by price bracket (Budget / Mid-range / Premium)
6. Superhost vs non-superhost revenue and rating comparison
7. Month-wise booking count and revenue trend
8. Cancellation rate per listing
9. Top 3 listings by total revenue earned
10. Listings priced above their city average

## Sample Query and Output

**Q1 — City-wise listing rank by rating:**
```sql
SELECT
    l.listing_name, l.city,
    ROUND(AVG(r.rating), 2) AS avg_rating,
    RANK() OVER (PARTITION BY l.city ORDER BY AVG(r.rating) DESC) AS city_rank
FROM listings l
JOIN reviews r ON l.listing_id = r.listing_id
GROUP BY l.listing_id, l.listing_name, l.city, l.room_type, l.price_per_night
ORDER BY l.city, city_rank;
```

**Output (sample):**
| listing_name | city | avg_rating | city_rank |
|---|---|---|---|
| Goa Beach Cottage | Goa | 5.00 | 1 |
| Budget Goa Room | Goa | 3.50 | 2 |
| Tech Park Studio | Bangalore | 5.00 | 1 |
| Spacious 2BHK Indiranagar | Bangalore | 4.30 | 2 |

## How to Run
1. Create database: `CREATE DATABASE airbnb_db;`
2. Run `schema.sql` to create tables and insert data
3. Run `queries.sql` for all analysis queries
4. Each query has a comment explaining the business question

## Tools
- PostgreSQL 14+
- pgAdmin 4 / DBeaver
