-- ============================================================
-- PROJECT 2: Airbnb Listings and Pricing Analysis
-- Queries File — 10 Business Questions
-- Tool: PostgreSQL 14+
-- ============================================================


-- Q1: Rank all listings within each city by average rating (Window Function)
SELECT
    l.listing_name,
    l.city,
    l.room_type,
    l.price_per_night,
    ROUND(AVG(r.rating), 2)                                             AS avg_rating,
    RANK() OVER (PARTITION BY l.city ORDER BY AVG(r.rating) DESC)      AS city_rank
FROM listings l
JOIN reviews r ON l.listing_id = r.listing_id
GROUP BY l.listing_id, l.listing_name, l.city, l.room_type, l.price_per_night
ORDER BY l.city, city_rank;


-- Q2: CTE — Find top earning host in each city
WITH host_revenue AS (
    SELECT
        h.host_id,
        h.host_name,
        l.city,
        SUM(b.total_price) AS total_earned
    FROM bookings b
    JOIN listings l ON b.listing_id = l.listing_id
    JOIN hosts h    ON l.host_id    = h.host_id
    WHERE b.booking_status = 'Completed'
    GROUP BY h.host_id, h.host_name, l.city
),
ranked_hosts AS (
    SELECT *,
        RANK() OVER (PARTITION BY city ORDER BY total_earned DESC) AS rnk
    FROM host_revenue
)
SELECT host_name, city, total_earned
FROM ranked_hosts
WHERE rnk = 1
ORDER BY total_earned DESC;


-- Q3: Price percentile of each listing within its room_type category
SELECT
    listing_name,
    room_type,
    price_per_night,
    ROUND(
        PERCENT_RANK() OVER (PARTITION BY room_type ORDER BY price_per_night) * 100,
        2
    )                   AS price_percentile,
    NTILE(4) OVER (PARTITION BY room_type ORDER BY price_per_night) AS price_quartile
FROM listings
ORDER BY room_type, price_per_night;


-- Q4: Running total of revenue per city (ordered by booking date)
SELECT
    l.city,
    b.check_in,
    b.guest_name,
    b.total_price,
    SUM(b.total_price) OVER (
        PARTITION BY l.city
        ORDER BY b.check_in
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                   AS running_total_revenue
FROM bookings b
JOIN listings l ON b.listing_id = l.listing_id
WHERE b.booking_status = 'Completed'
ORDER BY l.city, b.check_in;


-- Q5: CTE — Average nights stayed vs price bracket
WITH price_bracket AS (
    SELECT
        listing_id,
        listing_name,
        price_per_night,
        CASE
            WHEN price_per_night < 1500             THEN 'Budget'
            WHEN price_per_night BETWEEN 1500 AND 4000 THEN 'Mid-range'
            ELSE 'Premium'
        END AS price_category
    FROM listings
)
SELECT
    pb.price_category,
    COUNT(b.booking_id)             AS total_bookings,
    ROUND(AVG(b.nights_stayed), 2)  AS avg_nights,
    SUM(b.total_price)              AS total_revenue
FROM price_bracket pb
JOIN bookings b ON pb.listing_id = b.listing_id
WHERE b.booking_status = 'Completed'
GROUP BY pb.price_category
ORDER BY total_revenue DESC;


-- Q6: Superhost vs non-superhost — revenue and rating comparison
SELECT
    h.superhost,
    COUNT(DISTINCT l.listing_id)    AS total_listings,
    ROUND(AVG(r.rating), 2)         AS avg_rating,
    SUM(b.total_price)              AS total_revenue,
    ROUND(AVG(b.total_price), 2)    AS avg_booking_value
FROM hosts h
JOIN listings l  ON h.host_id    = l.host_id
JOIN bookings b  ON l.listing_id = b.listing_id AND b.booking_status = 'Completed'
JOIN reviews r   ON l.listing_id = r.listing_id
GROUP BY h.superhost;


-- Q7: Month-wise booking count and revenue trend
SELECT
    TO_CHAR(check_in, 'YYYY-MM')    AS booking_month,
    COUNT(booking_id)               AS total_bookings,
    SUM(total_price)                AS monthly_revenue,
    ROUND(AVG(nights_stayed), 2)    AS avg_nights
FROM bookings
WHERE booking_status = 'Completed'
GROUP BY TO_CHAR(check_in, 'YYYY-MM')
ORDER BY booking_month;


-- Q8: Cancellation rate per listing
SELECT
    l.listing_name,
    l.city,
    COUNT(b.booking_id)                                                          AS total_bookings,
    SUM(CASE WHEN b.booking_status = 'Cancelled' THEN 1 ELSE 0 END)             AS cancelled,
    ROUND(
        100.0 * SUM(CASE WHEN b.booking_status = 'Cancelled' THEN 1 ELSE 0 END)
        / COUNT(b.booking_id), 2
    )                                                                            AS cancellation_pct
FROM bookings b
JOIN listings l ON b.listing_id = l.listing_id
GROUP BY l.listing_name, l.city
HAVING COUNT(b.booking_id) > 1
ORDER BY cancellation_pct DESC;


-- Q9: Top 3 listings by total revenue earned (CTE + RANK)
WITH listing_revenue AS (
    SELECT
        l.listing_id,
        l.listing_name,
        l.city,
        SUM(b.total_price) AS total_revenue
    FROM listings l
    JOIN bookings b ON l.listing_id = b.listing_id
    WHERE b.booking_status = 'Completed'
    GROUP BY l.listing_id, l.listing_name, l.city
)
SELECT listing_name, city, total_revenue,
       RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM listing_revenue
ORDER BY revenue_rank
LIMIT 3;


-- Q10: Listings with above-average price in their city
WITH city_avg AS (
    SELECT city, ROUND(AVG(price_per_night), 2) AS avg_price
    FROM listings
    GROUP BY city
)
SELECT
    l.listing_name,
    l.city,
    l.price_per_night,
    ca.avg_price            AS city_avg_price,
    ROUND(l.price_per_night - ca.avg_price, 2) AS price_diff
FROM listings l
JOIN city_avg ca ON l.city = ca.city
WHERE l.price_per_night > ca.avg_price
ORDER BY l.city, price_diff DESC;
