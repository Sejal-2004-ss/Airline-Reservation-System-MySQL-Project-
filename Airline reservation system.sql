CREATE DATABASE `AIRLINE RESERVATION`;

-- 1. Airports
CREATE TABLE airports (
    airport_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100),
    country VARCHAR(100),
    iata_code CHAR(3) 
);
DROP TABLE AIRPORTS;

-- 2. Flights
CREATE TABLE flights (
    flight_id INT PRIMARY KEY,
    airline VARCHAR(100),
    source_airport INT,
    destination_airport INT,
    departure_time DATETIME,
    arrival_time DATETIME,
    duration INT,
    price DECIMAL(10,2),
    FOREIGN KEY (source_airport) REFERENCES airports(airport_id),
    FOREIGN KEY (destination_airport) REFERENCES airports(airport_id)
);

-- 3. Passengers
CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    dob DATE,
    nationality VARCHAR(150),
    email VARCHAR(100),
    phone VARCHAR(20)
);

-- 4. Bookings
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    passenger_id INT,
    flight_id INT,
    booking_date DATETIME,
    booking_status VARCHAR(20),
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
);

-- 5. Tickets
CREATE TABLE tickets (
    ticket_id INT PRIMARY KEY,
    booking_id INT,
    seat_number VARCHAR(5),
    class VARCHAR(20),
    ticket_status VARCHAR(20),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

-- 6. Payments
CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    booking_id INT,
    amount DECIMAL(10,2),
    payment_method VARCHAR(20),
    payment_status VARCHAR(20),
    payment_date DATETIME,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

load data infile 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\payments.csv'
into table payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
lines terminated by '\n'
ignore 1 rows;

----------------------------------------- BASIC QUERY -------------------------------------------------
-- 1)List all airports.
SELECT *
FROM airports;

-- 2)Find all flights operated by 'Air India'.
SELECT *
FROM flights
WHERE airline = 'AIR INDIA';

-- 3)Show all passengers with nationality 'India'.
SELECT *
FROM passengers
WHERE nationality = 'INDIA';

-- 4)Get booking details with status 'Confirmed'.
SELECT *
FROM bookings
WHERE booking_status = 'CONFIRMED';

-- 5)List all payments with status 'Success'.
SELECT *
FROM payments
WHERE payment_status = 'SUCCESS';

-- 6)Retrieve all tickets in 'Business' class.
SELECT *
FROM tickets
WHERE class = 'BUSINESS';

-- 7)Find all flights departing from a given airport (say airport_id = 101).
SELECT *
FROM flights
WHERE source_airport = 101;

-- 8)Show passenger names and emails.
SELECT FIRST_NAME,LAST_NAME,EMAIL
FROM passengers; 

-- 9)Find total number of passengers.
SELECT SUM(PASSENGER_ID) ' TOTAL NUMBER OF PASSENGER'
FROM PASSENGERS;

-- 10)List distinct airlines.
SELECT distinct(AIRLINE) 'DISTICT AIRLINES'
FROM flights;

-------------------------------------------- INTERMEDIATE QUERIES -----------------------------------------------------
-- 11)Find the total number of bookings per booking status.
SELECT SUM(BOOKING_ID) 'TOTAL NUMBER OF BOOKINGS',booking_status
FROM bookings
GROUP BY booking_status;

-- 12)Find the average ticket price per airline.
SELECT airline,AVG(PRICE) 'AVERAGE TICKET PRICE'
FROM flights
GROUP BY airline;

-- 13)Show top 5 passengers with the most bookings.
SELECT P.PASSENGER_ID, P.FIRST_NAME, P.LAST_NAME,count(B.BOOKING_ID) TOTAL_BOOKINGS
FROM PASSENGERS P 
JOIN BOOKINGS B
ON P.PASSENGER_ID = B.PASSENGER_ID
GROUP BY P.PASSENGER_ID, P.FIRST_NAME, P.LAST_NAME 
ORDER BY TOTAL_BOOKINGS DESC
LIMIT 5;

-- 14)Get all flights along with their source and destination airport names.
SELECT F.FLIGHT_ID, S.NAME 'SOURCE AIRPORT NAME', D.NAME 'DESTINATION AIRPORT NAME'
FROM FLIGHTS F
JOIN AIRPORTS S
ON F.SOURCE_AIRPORT = S.AIRPORT_ID
JOIN AIRPORTS D
ON F.DESTINATION_AIRPORT = D.AIRPORT_ID;

-- 15)Find all passengers who have booked at least 3 tickets.
SELECT P.PASSENGER_ID, P.FIRST_NAME 'FIRST NAME', P.LAST_NAME 'LAST_NAME',COUNT(B.BOOKING_ID) 'TOTAL BOOKINGS'
FROM BOOKINGS B
JOIN PASSENGERS P
ON B.PASSENGER_ID = P.PASSENGER_ID
GROUP BY P.PASSENGER_ID,P.FIRST_NAME,P.LAST_NAME
HAVING COUNT(B.BOOKING_ID) >= 3;

-- 16)Find the busiest airport (most departing flights).
SELECT A.NAME, COUNT(F.FLIGHT_ID) AS TOTAL_FLIGHTS
FROM FLIGHTS F
JOIN AIRPORTS A
ON F.SOURCE_AIRPORT = A.AIRPORT_ID
GROUP BY A.NAME
ORDER BY TOTAL_FLIGHTS DESC
LIMIT 1;

-- 17)Find total revenue generated from successful payments.
SELECT SUM(AMOUNT) 'TOTAL REVENEUE'
FROM PAYMENTS
WHERE PAYMENT_STATUS = 'SUCCESS';

-- 18)Get passengers who have never booked a flight.
SELECT P.PASSENGER_ID, P.FIRST_NAME 'FIRST NAME', P.LAST_NAME 'LAST NAME'
FROM PASSENGERS P
JOIN BOOKINGS B
ON P.PASSENGER_ID = B.PASSENGER_ID
WHERE BOOKING_ID IS NULL;

-- 19)List flights with duration greater than 5 hours.
SELECT FLIGHT_ID ,DURATION
FROM FLIGHTS
WHERE DURATION > 5;

-- 20)Find the number of tickets by class.
SELECT COUNT(TICKET_ID) 'NUMBER OF TICKETS', CLASS
FROM TICKETS
group by CLASS;

----------------------------------------- ADVANCED QUERIES -------------------------------------
-- 21) Find top 3 airlines with highest revenue.
SELECT f.airline, SUM(p.amount) AS revenue
FROM flights f
JOIN bookings b ON f.flight_id = b.flight_id
JOIN payments p ON b.booking_id = p.booking_id
WHERE p.payment_status = 'Success'
GROUP BY f.airline
ORDER BY revenue DESC
LIMIT 3;

-- 22)Find passengers who spent more than ₹50,000 on bookings.
SELECT p.passenger_id, p.first_name, p.last_name, SUM(pay.amount) AS total_spent
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
JOIN payments pay ON b.booking_id = pay.booking_id
WHERE pay.payment_status = 'Success'
GROUP BY p.passenger_id, p.first_name, p.last_name
HAVING SUM(pay.amount) > 50000;

-- 23)Find the most popular route (airport → airport).
SELECT a1.name AS source, a2.name AS destination, COUNT(f.flight_id) AS total_flights
FROM flights f
JOIN airports a1 ON f.source_airport = a1.airport_id
JOIN airports a2 ON f.destination_airport = a2.airport_id
GROUP BY a1.name, a2.name
ORDER BY total_flights DESC
LIMIT 1;

-- 24)Find passengers who booked flights but never paid.
SELECT DISTINCT p.passenger_id, p.first_name, p.last_name
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
LEFT JOIN payments pay ON b.booking_id = pay.booking_id
WHERE pay.payment_id IS NULL;

-- 25)Find average ticket price difference between Economy and Business class.
SELECT class, AVG(f.price) AS avg_price
FROM tickets t
JOIN bookings b ON t.booking_id = b.booking_id
JOIN flights f ON b.flight_id = f.flight_id
GROUP BY class;

-- 26)Find flights that were fully booked (assume 30 seats per flight).
SELECT f.flight_id, f.airline, COUNT(t.ticket_id) AS booked_seats
FROM flights f
JOIN bookings b ON f.flight_id = b.flight_id
JOIN tickets t ON b.booking_id = t.booking_id
GROUP BY f.flight_id, f.airline
HAVING COUNT(t.ticket_id) >= 30;

-- 27)Find passengers who booked multiple classes (Economy + Business, etc.).
SELECT p.passenger_id, p.first_name, p.last_name
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
JOIN tickets t ON b.booking_id = t.booking_id
GROUP BY p.passenger_id, p.first_name, p.last_name
HAVING COUNT(DISTINCT t.class) > 1;

-- 28)Find flights with highest cancellations.
SELECT f.flight_id, f.airline, COUNT(b.booking_id) AS cancelled_count
FROM flights f
JOIN bookings b ON f.flight_id = b.flight_id
WHERE b.booking_status = 'Cancelled'
GROUP BY f.flight_id, f.airline
ORDER BY cancelled_count DESC
LIMIT 5;

-- 29)Monthly revenue report.
SELECT DATE_FORMAT(payment_date, '%Y-%m') AS month, SUM(amount) AS revenue
FROM payments
WHERE payment_status = 'Success'
GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY month;

-- 30)Find frequent flyers (passengers with flights in at least 3 different airlines).
SELECT p.passenger_id, p.first_name, p.last_name, COUNT(DISTINCT f.airline) AS airlines_used
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
JOIN flights f ON b.flight_id = f.flight_id
GROUP BY p.passenger_id, p.first_name, p.last_name
HAVING COUNT(DISTINCT f.airline) >= 3;
