-- =====================================================================
-- Script 3 of 3: queries, then insert, update and delete operations
-- =====================================================================
USE hotel_management;

-- 1. All reservations with customer and room details
SELECT r.Reservation_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer,
       rm.Room_Number, rt.Type_Name, r.Check_In_Date, r.Check_Out_Date, r.Booking_Status
FROM Reservations r
JOIN Customers c   ON c.Customer_ID = r.Customer_ID
JOIN Rooms rm      ON rm.Room_ID = r.Room_ID
JOIN Room_Types rt ON rt.Room_Type_ID = rm.Room_Type_ID
ORDER BY r.Check_In_Date;

-- 2. Rooms free for chosen dates (change the two dates and guest number)
SET @check_in = CURDATE() + INTERVAL 7 DAY;
SET @check_out = CURDATE() + INTERVAL 9 DAY;
SET @guests = 2;
SELECT rm.Room_ID, rm.Room_Number, rt.Type_Name, rt.Max_Guests, rt.Price_Per_Night
FROM Rooms rm
JOIN Room_Types rt ON rt.Room_Type_ID = rm.Room_Type_ID
WHERE rm.Room_Status <> 'Maintenance'
  AND rt.Max_Guests >= @guests
  AND NOT EXISTS (SELECT 1 FROM Reservations r
                  WHERE r.Room_ID = rm.Room_ID
                    AND r.Booking_Status IN ('Confirmed','Pending')
                    AND r.Check_In_Date < @check_out
                    AND r.Check_Out_Date > @check_in)
ORDER BY rt.Price_Per_Night;

-- 3. Bill for each reservation: room + services - paid
SELECT b.*, b.Room_Total + b.Service_Total AS Total,
       b.Room_Total + b.Service_Total - b.Paid AS Balance
FROM (
    SELECT r.Reservation_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS Customer,
           DATEDIFF(r.Check_Out_Date, r.Check_In_Date) * rt.Price_Per_Night AS Room_Total,
           COALESCE((SELECT SUM(rs.Quantity * s.Price)
                     FROM Reservation_Services rs
                     JOIN Services s ON s.Service_ID = rs.Service_ID
                     WHERE rs.Reservation_ID = r.Reservation_ID), 0) AS Service_Total,
           COALESCE((SELECT SUM(p.Amount) FROM Payments p
                     WHERE p.Reservation_ID = r.Reservation_ID
                       AND p.Payment_Status = 'Paid'), 0) AS Paid
    FROM Reservations r
    JOIN Customers c   ON c.Customer_ID = r.Customer_ID
    JOIN Rooms rm      ON rm.Room_ID = r.Room_ID
    JOIN Room_Types rt ON rt.Room_Type_ID = rm.Room_Type_ID
    WHERE r.Booking_Status <> 'Cancelled'
) b
ORDER BY b.Reservation_ID;

-- 4. Income by month (paid only)
SELECT DATE_FORMAT(Payment_Date, '%Y-%m') AS Month_Paid, SUM(Amount) AS Income
FROM Payments
WHERE Payment_Status = 'Paid'
GROUP BY DATE_FORMAT(Payment_Date, '%Y-%m')
ORDER BY Month_Paid;

-- 5. Most requested services
SELECT s.Service_Name, COALESCE(SUM(rs.Quantity), 0) AS Times_Requested
FROM Services s
LEFT JOIN Reservation_Services rs ON rs.Service_ID = s.Service_ID
GROUP BY s.Service_ID, s.Service_Name
ORDER BY Times_Requested DESC;

-- 6. Employees by job
SELECT Job_Position, First_Name, Last_Name, Email, Phone
FROM Employees
ORDER BY Job_Position, Last_Name;

-- 7. Bookings and average stay per room type, only types with bookings
SELECT rt.Type_Name, COUNT(*) AS Bookings,
       ROUND(AVG(DATEDIFF(r.Check_Out_Date, r.Check_In_Date)), 1) AS Average_Nights
FROM Reservations r
JOIN Rooms rm      ON rm.Room_ID = r.Room_ID
JOIN Room_Types rt ON rt.Room_Type_ID = rm.Room_Type_ID
WHERE r.Booking_Status <> 'Cancelled'
GROUP BY rt.Room_Type_ID, rt.Type_Name
HAVING COUNT(*) >= 1
ORDER BY Bookings DESC, rt.Type_Name;

-- ================ INSERT, UPDATE AND DELETE =================
-- Follows one new customer from booking to removal. Run it in order.
-- At the end the sample data is the same as before.
USE hotel_management;

-- INSERT: a new customer, a reservation, a service and a payment
INSERT INTO Customers (First_Name, Last_Name, Email, Phone, Address)
VALUES ('Kenji', 'Tanaka', 'kenji@example.com', '+4916567356025', '9 Hill Street');
SET @new_customer = LAST_INSERT_ID();

INSERT INTO Reservations (Customer_ID, Room_ID, Check_In_Date, Check_Out_Date)
VALUES (@new_customer, 2, CURDATE() + INTERVAL 14 DAY, CURDATE() + INTERVAL 16 DAY);
SET @new_reservation = LAST_INSERT_ID();

INSERT INTO Reservation_Services (Reservation_ID, Service_ID, Quantity)
VALUES (@new_reservation, 1, 2);

INSERT INTO Payments (Reservation_ID, Amount, Payment_Method)
VALUES (@new_reservation, 120.00, 'Card');

-- UPDATE: the payment arrives, so the booking is confirmed
UPDATE Payments SET Payment_Status = 'Paid' WHERE Reservation_ID = @new_reservation;
UPDATE Reservations SET Booking_Status = 'Confirmed' WHERE Reservation_ID = @new_reservation;

-- UPDATE: the customer stays one more night
UPDATE Reservations SET Check_Out_Date = Check_Out_Date + INTERVAL 1 DAY
WHERE Reservation_ID = @new_reservation;

-- Check the result
SELECT r.Reservation_ID, c.First_Name, r.Check_In_Date, r.Check_Out_Date,
       r.Booking_Status, p.Amount, p.Payment_Status
FROM Reservations r
JOIN Customers c ON c.Customer_ID = r.Customer_ID
JOIN Payments p  ON p.Reservation_ID = r.Reservation_ID
WHERE r.Reservation_ID = @new_reservation;

-- DELETE: foreign keys require removing the child rows first.
-- The transaction makes the four deletes succeed or fail together.
START TRANSACTION;
DELETE FROM Reservation_Services WHERE Reservation_ID = @new_reservation;
DELETE FROM Payments             WHERE Reservation_ID = @new_reservation;
DELETE FROM Reservations         WHERE Reservation_ID = @new_reservation;
DELETE FROM Customers            WHERE Customer_ID = @new_customer;
COMMIT;

-- Check the result: no rows
SELECT * FROM Customers WHERE Customer_ID = @new_customer;

-- ---------------------------------------------------------------------
-- CONSTRAINT TESTS: each of these MUST FAIL, which proves the rules work.
-- Remove the leading dashes from one line and press Ctrl+Enter.
-- ---------------------------------------------------------------------

-- Trigger, room already booked:
-- INSERT INTO Reservations (Customer_ID, Room_ID, Check_In_Date, Check_Out_Date) VALUES (1, 3, CURDATE(), CURDATE() + INTERVAL 1 DAY);

-- CHECK, leaving before arriving:
-- INSERT INTO Reservations (Customer_ID, Room_ID, Check_In_Date, Check_Out_Date) VALUES (1, 2, CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 4 DAY);

-- UNIQUE, email already used:
-- INSERT INTO Customers (First_Name, Last_Name, Email, Phone) VALUES ('Test', 'Person', 'amira@example.com', '+216567435672');

-- FOREIGN KEY, customer does not exist:
-- INSERT INTO Reservations (Customer_ID, Room_ID, Check_In_Date, Check_Out_Date) VALUES (999, 2, CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 6 DAY);

-- FOREIGN KEY, customer still has reservations:
-- DELETE FROM Customers WHERE Customer_ID = 1;
