-- ============================================================
-- PROJECT 2: Airbnb Listings and Pricing Analysis
-- Schema + Sample Data
-- Tool: PostgreSQL 14+
-- ============================================================

DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS bookings CASCADE;
DROP TABLE IF EXISTS listings CASCADE;
DROP TABLE IF EXISTS hosts CASCADE;

-- ------------------------------------------------------------
-- TABLE 1: hosts
-- ------------------------------------------------------------
CREATE TABLE hosts (
    host_id         SERIAL PRIMARY KEY,
    host_name       VARCHAR(100),
    city            VARCHAR(50),
    superhost       BOOLEAN,
    joined_year     INT
);

INSERT INTO hosts (host_name, city, superhost, joined_year) VALUES
('Arjun Nair',      'Mumbai',    TRUE,  2018),
('Priya Sharma',    'Delhi',     FALSE, 2019),
('Ravi Kumar',      'Bangalore', TRUE,  2017),
('Deepa Menon',     'Goa',       TRUE,  2016),
('Suresh Iyer',     'Chennai',   FALSE, 2020),
('Kavitha Reddy',   'Hyderabad', TRUE,  2018),
('Mohan Pillai',    'Kochi',     FALSE, 2021),
('Ananya Das',      'Pune',      TRUE,  2019);

-- ------------------------------------------------------------
-- TABLE 2: listings
-- ------------------------------------------------------------
CREATE TABLE listings (
    listing_id      SERIAL PRIMARY KEY,
    host_id         INT REFERENCES hosts(host_id),
    listing_name    VARCHAR(200),
    city            VARCHAR(50),
    neighbourhood   VARCHAR(100),
    room_type       VARCHAR(50),   -- Entire home, Private room, Shared room
    bedrooms        INT,
    price_per_night NUMERIC(10,2),
    min_nights      INT,
    availability    INT            -- days available in a year
);

INSERT INTO listings (host_id, listing_name, city, neighbourhood, room_type, bedrooms, price_per_night, min_nights, availability) VALUES
(1, 'Cozy Sea View Apartment',    'Mumbai',    'Bandra',        'Entire home',   2, 3500, 2, 280),
(1, 'Studio in Bandra',           'Mumbai',    'Bandra',        'Private room',  1, 1800, 1, 310),
(2, 'Modern Flat in South Delhi', 'Delhi',     'Hauz Khas',     'Entire home',   3, 5500, 3, 200),
(3, 'Tech Park Studio',           'Bangalore', 'Koramangala',   'Private room',  1, 2200, 1, 330),
(3, 'Spacious 2BHK Indiranagar',  'Bangalore', 'Indiranagar',   'Entire home',   2, 4000, 2, 250),
(4, 'Goa Beach Cottage',          'Goa',       'Calangute',     'Entire home',   3, 7500, 3, 180),
(4, 'Budget Goa Room',            'Goa',       'Panaji',        'Shared room',   1, 800,  1, 350),
(5, 'Chennai Central Stay',       'Chennai',   'T. Nagar',      'Private room',  1, 1500, 1, 290),
(6, 'Hyderabad Hi-Tech Suite',    'Hyderabad', 'HITEC City',    'Entire home',   2, 3800, 2, 270),
(6, 'Cozy Room near Charminar',   'Hyderabad', 'Old City',      'Private room',  1, 1200, 1, 320),
(7, 'Kochi Backwater View',       'Kochi',     'Fort Kochi',    'Entire home',   2, 4500, 2, 220),
(8, 'Pune IT Hub Apartment',      'Pune',      'Hinjewadi',     'Entire home',   2, 3200, 2, 260);

-- ------------------------------------------------------------
-- TABLE 3: bookings
-- ------------------------------------------------------------
CREATE TABLE bookings (
    booking_id      SERIAL PRIMARY KEY,
    listing_id      INT REFERENCES listings(listing_id),
    guest_name      VARCHAR(100),
    check_in        DATE,
    check_out       DATE,
    nights_stayed   INT,
    total_price     NUMERIC(10,2),
    booking_status  VARCHAR(20)    -- Confirmed, Cancelled, Completed
);

INSERT INTO bookings (listing_id, guest_name, check_in, check_out, nights_stayed, total_price, booking_status) VALUES
(1,  'Rohit Verma',     '2024-01-05', '2024-01-08', 3, 10500, 'Completed'),
(2,  'Sneha Joshi',     '2024-01-10', '2024-01-12', 2, 3600,  'Completed'),
(3,  'Amit Shah',       '2024-01-15', '2024-01-20', 5, 27500, 'Completed'),
(4,  'Kiran Bhat',      '2024-01-07', '2024-01-10', 3, 6600,  'Completed'),
(5,  'Pooja Iyer',      '2024-01-20', '2024-01-23', 3, 12000, 'Completed'),
(6,  'Nikhil Rao',      '2024-02-01', '2024-02-06', 5, 37500, 'Completed'),
(6,  'Riya Kapoor',     '2024-02-10', '2024-02-14', 4, 30000, 'Cancelled'),
(7,  'Suresh P',        '2024-02-05', '2024-02-07', 2, 1600,  'Completed'),
(8,  'Divya Menon',     '2024-02-08', '2024-02-10', 2, 3000,  'Completed'),
(9,  'Arun Kumar',      '2024-02-12', '2024-02-15', 3, 11400, 'Completed'),
(10, 'Meera Nair',      '2024-02-20', '2024-02-22', 2, 2400,  'Completed'),
(11, 'Sanjay Thomas',   '2024-03-01', '2024-03-05', 4, 18000, 'Completed'),
(12, 'Preethi Raju',    '2024-03-10', '2024-03-13', 3, 9600,  'Completed'),
(1,  'Harish Nair',     '2024-03-15', '2024-03-18', 3, 10500, 'Completed'),
(5,  'Tanvi Gupta',     '2024-03-20', '2024-03-22', 2, 8000,  'Completed');

-- ------------------------------------------------------------
-- TABLE 4: reviews
-- ------------------------------------------------------------
CREATE TABLE reviews (
    review_id       SERIAL PRIMARY KEY,
    booking_id      INT REFERENCES bookings(booking_id),
    listing_id      INT REFERENCES listings(listing_id),
    rating          NUMERIC(3,1),   -- out of 5
    cleanliness     NUMERIC(3,1),
    communication   NUMERIC(3,1),
    review_text     TEXT,
    review_date     DATE
);

INSERT INTO reviews (booking_id, listing_id, rating, cleanliness, communication, review_text, review_date) VALUES
(1,  1,  4.5, 4.8, 4.5, 'Beautiful sea view, very clean place.',             '2024-01-09'),
(2,  2,  4.0, 4.0, 4.5, 'Good value for the location.',                      '2024-01-13'),
(3,  3,  3.8, 3.5, 4.0, 'Spacious but could be cleaner.',                    '2024-01-21'),
(4,  4,  5.0, 5.0, 5.0, 'Absolutely perfect. Will book again!',              '2024-01-11'),
(5,  5,  4.2, 4.0, 4.5, 'Great flat, well connected to metro.',              '2024-01-24'),
(6,  6,  5.0, 5.0, 5.0, 'Dream cottage on the beach. Loved every minute.',   '2024-02-07'),
(8,  7,  3.5, 3.0, 4.0, 'Budget place, decent for one night.',               '2024-02-08'),
(9,  8,  4.3, 4.5, 4.0, 'Very helpful host, clean room.',                    '2024-02-11'),
(10, 9,  4.7, 4.8, 5.0, 'Fantastic suite, great for work trips.',            '2024-02-16'),
(11, 10, 4.0, 3.8, 4.2, 'Decent room close to old city.',                    '2024-02-23'),
(12, 11, 4.8, 5.0, 4.5, 'Stunning backwater view, very peaceful.',           '2024-03-06'),
(13, 12, 4.1, 4.0, 4.3, 'Good for business travellers near IT park.',        '2024-03-14'),
(14, 1,  4.6, 4.8, 4.6, 'Second stay, just as good as first time.',          '2024-03-19'),
(15, 5,  4.4, 4.3, 4.6, 'Comfortable and well-located flat.',                '2024-03-23');
