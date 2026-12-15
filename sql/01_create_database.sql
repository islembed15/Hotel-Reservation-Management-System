-- =====================================================================
-- HOTEL RESERVATION MANAGEMENT SYSTEM (MariaDB)
-- Script 1 of 3: creates the database, 8 tables and 2 triggers
-- 
-- RELATIONSHIPS
--   Room_Types   1 --- many  Rooms
--   Customers    1 --- many  Reservations
--   Rooms        1 --- many  Reservations
--   Reservations 1 --- many  Payments
--   Reservations many --- many Services (through Reservation_Services)
--   Employees    stands alone
-- 
-- NORMALIZATION (third normal form)
--   1NF: every column holds one value, and every table has a primary key.
--   2NF: every key is a single column, so no partial dependency exists.
--   3NF: facts are stored once, where they belong. For example, the price
--        is in Room_Types and not repeated in Rooms, and the bill total
--        is calculated by a query instead of being stored.
-- =====================================================================

-- To rebuild from zero, uncomment the next line. IT DELETES ALL DATA.
-- DROP DATABASE hotel_management;

CREATE DATABASE hotel_management CHARACTER SET utf8mb4;
USE hotel_management;

-- 1. Customers
CREATE TABLE Customers (
    Customer_ID  INT AUTO_INCREMENT PRIMARY KEY,
    First_Name   VARCHAR(50)  NOT NULL,
    Last_Name    VARCHAR(50)  NOT NULL,
    Email        VARCHAR(100) NOT NULL UNIQUE,
    Phone        VARCHAR(30)  NOT NULL,
    Address      VARCHAR(255)
) ENGINE=InnoDB;

-- 2. Room_Types
CREATE TABLE Room_Types (
    Room_Type_ID    INT AUTO_INCREMENT PRIMARY KEY,
    Type_Name       VARCHAR(50)   NOT NULL UNIQUE,
    Price_Per_Night DECIMAL(10,2) NOT NULL CHECK (Price_Per_Night > 0),
    Max_Guests      INT           NOT NULL CHECK (Max_Guests > 0),
    Description     VARCHAR(255)
) ENGINE=InnoDB;

-- 3. Rooms
CREATE TABLE Rooms (
    Room_ID      INT AUTO_INCREMENT PRIMARY KEY,
    Room_Number  VARCHAR(10) NOT NULL UNIQUE,
    Room_Type_ID INT         NOT NULL,
    Floor        INT         NOT NULL,
    Room_Status  ENUM('Available','Occupied','Maintenance') NOT NULL DEFAULT 'Available',
    FOREIGN KEY (Room_Type_ID) REFERENCES Room_Types(Room_Type_ID)
) ENGINE=InnoDB;

-- 4. Reservations
CREATE TABLE Reservations (
    Reservation_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID    INT  NOT NULL,
    Room_ID        INT  NOT NULL,
    Check_In_Date  DATE NOT NULL,
    Check_Out_Date DATE NOT NULL,
    Booking_Status ENUM('Confirmed','Pending','Cancelled','Completed') NOT NULL DEFAULT 'Pending',
    CONSTRAINT chk_dates CHECK (Check_Out_Date > Check_In_Date),
    FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
    FOREIGN KEY (Room_ID)     REFERENCES Rooms(Room_ID)
) ENGINE=InnoDB;

-- 5. Payments
CREATE TABLE Payments (
    Payment_ID     INT AUTO_INCREMENT PRIMARY KEY,
    Reservation_ID INT           NOT NULL,
    Amount         DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    Payment_Date   DATE          NOT NULL DEFAULT CURRENT_DATE,
    Payment_Method ENUM('Cash','Card','Bank Transfer') NOT NULL,
    Payment_Status ENUM('Paid','Pending','Refunded')   NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (Reservation_ID) REFERENCES Reservations(Reservation_ID)
) ENGINE=InnoDB;

-- 6. Employees
CREATE TABLE Employees (
    Employee_ID  INT AUTO_INCREMENT PRIMARY KEY,
    First_Name   VARCHAR(50)  NOT NULL,
    Last_Name    VARCHAR(50)  NOT NULL,
    Job_Position VARCHAR(50)  NOT NULL,
    Email        VARCHAR(100) NOT NULL UNIQUE,
    Phone        VARCHAR(30)  NOT NULL
) ENGINE=InnoDB;

-- 7. Services
CREATE TABLE Services (
    Service_ID   INT AUTO_INCREMENT PRIMARY KEY,
    Service_Name VARCHAR(50)   NOT NULL UNIQUE,
    Description  VARCHAR(255),
    Price        DECIMAL(10,2) NOT NULL CHECK (Price > 0)
) ENGINE=InnoDB;

-- 8. Reservation_Services
CREATE TABLE Reservation_Services (
    ID             INT AUTO_INCREMENT PRIMARY KEY,
    Reservation_ID INT NOT NULL,
    Service_ID     INT NOT NULL,
    Quantity       INT NOT NULL DEFAULT 1 CHECK (Quantity > 0),
    FOREIGN KEY (Reservation_ID) REFERENCES Reservations(Reservation_ID),
    FOREIGN KEY (Service_ID)     REFERENCES Services(Service_ID)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Two triggers that stop a room being booked twice for the same dates.
-- Arriving on the day another customer leaves is allowed.
-- ---------------------------------------------------------------------
DELIMITER $$

CREATE TRIGGER trg_no_double_booking_insert
BEFORE INSERT ON Reservations FOR EACH ROW
BEGIN
    IF NEW.Booking_Status IN ('Confirmed','Pending') AND EXISTS (
        SELECT 1 FROM Reservations
        WHERE Room_ID = NEW.Room_ID
          AND Booking_Status IN ('Confirmed','Pending')
          AND Check_In_Date < NEW.Check_Out_Date
          AND Check_Out_Date > NEW.Check_In_Date) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is already booked for these dates';
    END IF;
END$$

CREATE TRIGGER trg_no_double_booking_update
BEFORE UPDATE ON Reservations FOR EACH ROW
BEGIN
    IF NEW.Booking_Status IN ('Confirmed','Pending') AND EXISTS (
        SELECT 1 FROM Reservations
        WHERE Room_ID = NEW.Room_ID
          AND Reservation_ID <> OLD.Reservation_ID
          AND Booking_Status IN ('Confirmed','Pending')
          AND Check_In_Date < NEW.Check_Out_Date
          AND Check_Out_Date > NEW.Check_In_Date) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is already booked for these dates';
    END IF;
END$$

DELIMITER ;
