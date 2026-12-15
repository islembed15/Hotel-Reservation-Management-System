-- =====================================================================
-- Script 2 of 3: sample data. Run ONCE, after 01_create_database.sql
-- =====================================================================
USE hotel_management;

-- All people are fictional. Dates are relative to today.

INSERT INTO Customers (First_Name, Last_Name, Email, Phone, Address) VALUES
('alex',  'rojer',  'alex@example.com',  '+115216778624', '12 Palm Street'),
('John',   'Miller',  'john@example.com',   '+4912325638941', '48 Oak Avenue'),
('chakib',  'khemaissia',   'chakib@example.com',  '+3313745257384', '7 Garden Road'),
('houssem',  'batah', 'houssem@example.com',  '+213663802151', '31 River Street'),
('amira', 'Dubois',  'amira@example.com', '+216567435672', '5 Station Road');

INSERT INTO Room_Types (Type_Name, Price_Per_Night, Max_Guests, Description) VALUES
('Single',  50.00, 1, 'One single bed'),
('Double',  80.00, 2, 'One queen bed'),
('Family', 130.00, 4, 'One queen and two single beds'),
('Suite',  220.00, 3, 'King bed with living room');

INSERT INTO Rooms (Room_Number, Room_Type_ID, Floor, Room_Status) VALUES
('101', 1, 1, 'Available'),
('102', 1, 1, 'Available'),
('103', 2, 1, 'Occupied'),
('201', 2, 2, 'Available'),
('202', 3, 2, 'Occupied'),
('203', 3, 2, 'Available'),
('301', 4, 3, 'Available'),
('302', 4, 3, 'Maintenance');

INSERT INTO Reservations (Customer_ID, Room_ID, Check_In_Date, Check_Out_Date, Booking_Status) VALUES
(1, 1, CURDATE() - INTERVAL 40 DAY, CURDATE() - INTERVAL 37 DAY, 'Completed'),
(2, 4, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 15 DAY, 'Completed'),
(3, 3, CURDATE() - INTERVAL 2 DAY,  CURDATE() + INTERVAL 2 DAY,  'Confirmed'),
(4, 5, CURDATE() - INTERVAL 1 DAY,  CURDATE() + INTERVAL 4 DAY,  'Confirmed'),
(5, 7, CURDATE() + INTERVAL 7 DAY,  CURDATE() + INTERVAL 10 DAY, 'Pending'),
(2, 6, CURDATE() + INTERVAL 5 DAY,  CURDATE() + INTERVAL 8 DAY,  'Cancelled');

INSERT INTO Payments (Reservation_ID, Amount, Payment_Date, Payment_Method, Payment_Status) VALUES
(1, 180.00, CURDATE() - INTERVAL 37 DAY, 'Cash',          'Paid'),
(2, 430.00, CURDATE() - INTERVAL 15 DAY, 'Card',          'Paid'),
(3, 100.00, CURDATE() - INTERVAL 2 DAY,  'Cash',          'Paid'),
(4, 300.00, CURDATE() - INTERVAL 1 DAY,  'Bank Transfer', 'Paid'),
(5, 200.00, CURDATE(),                   'Card',          'Pending'),
(6, 130.00, CURDATE() - INTERVAL 3 DAY,  'Card',          'Refunded');

INSERT INTO Employees (First_Name, Last_Name, Job_Position, Email, Phone) VALUES
('zinou',  'Bennett', 'Manager',      'zinou@hotel.example',  '+4915678665432'),
('Omar',   'Saleh',   'Receptionist', 'omar@hotel.example',   '+4934655289715'),
('ahmed',  'Lopez',   'Receptionist', 'ahmed@hotel.example',  '+4917977458332'),
('Daniel', 'Novak',   'Housekeeper',  'daniel@hotel.example', '+3336712356884');

INSERT INTO Services (Service_Name, Description, Price) VALUES
('Breakfast',        'Buffet breakfast for one person', 10.00),
('Laundry',          'One bag washed and ironed',       15.00),
('Airport transfer', 'One-way trip by car',             30.00),
('Spa',              'One-hour spa session',            45.00);

INSERT INTO Reservation_Services (Reservation_ID, Service_ID, Quantity) VALUES
(1, 1, 3), (2, 3, 1), (3, 1, 4), (4, 2, 1), (4, 4, 2);
