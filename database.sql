CREATE DATABASE IF NOT EXISTS Airline_Reservation;
USE Airline_Reservation;

CREATE TABLE AIRPORT (
    airport_id INT AUTO_INCREMENT,
    airport_name VARCHAR(100) NOT NULL,
    city VARCHAR(60) NOT NULL,
    country VARCHAR(60) NOT NULL,
    airport_code CHAR(3) NOT NULL UNIQUE,
    PRIMARY KEY (airport_id)
) ENGINE=InnoDB;

CREATE TABLE AIRCRAFT (
    aircraft_id INT AUTO_INCREMENT,
    model VARCHAR(80) NOT NULL,
    manufacturer VARCHAR(80) NOT NULL,
    seating_capacity INT NOT NULL,
    maintenance_status VARCHAR(30) NOT NULL,
    PRIMARY KEY (aircraft_id),
    CHECK (seating_capacity > 0)
) ENGINE=InnoDB;

CREATE TABLE FLIGHT (
    flight_id INT AUTO_INCREMENT,
    flight_number VARCHAR(20) NOT NULL UNIQUE,
    departure_airport_id INT NOT NULL,
    arrival_airport_id INT NOT NULL,
    departure_time DATETIME NOT NULL,
    arrival_time DATETIME NOT NULL,
    flight_status VARCHAR(30) NOT NULL,
    aircraft_id INT NOT NULL,
    PRIMARY KEY (flight_id),
    FOREIGN KEY (departure_airport_id) REFERENCES AIRPORT(airport_id),
    FOREIGN KEY (arrival_airport_id) REFERENCES AIRPORT(airport_id),
    FOREIGN KEY (aircraft_id) REFERENCES AIRCRAFT(aircraft_id),
    CHECK (departure_airport_id <> arrival_airport_id),
    CHECK (arrival_time > departure_time)
) ENGINE=InnoDB;

CREATE TABLE PASSENGER (
    passenger_id INT AUTO_INCREMENT,
    full_name VARCHAR(120) NOT NULL,
    passport_number VARCHAR(30) NOT NULL UNIQUE,
    nationality VARCHAR(60) NOT NULL,
    phone_number VARCHAR(25),
    email VARCHAR(120) UNIQUE,
    PRIMARY KEY (passenger_id)
) ENGINE=InnoDB;

CREATE TABLE BOOKING (
    booking_id INT AUTO_INCREMENT,
    passenger_id INT NOT NULL,
    flight_id INT NOT NULL,
    booking_date DATETIME NOT NULL,
    seat_number VARCHAR(10) NOT NULL,
    travel_class VARCHAR(30) NOT NULL,
    booking_status VARCHAR(30) NOT NULL,
    PRIMARY KEY (booking_id),
    FOREIGN KEY (passenger_id) REFERENCES PASSENGER(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES FLIGHT(flight_id),
    UNIQUE (flight_id, seat_number)
) ENGINE=InnoDB;

CREATE TABLE CREW_MEMBER (
    crew_id INT AUTO_INCREMENT,
    name VARCHAR(120) NOT NULL,
    position VARCHAR(60) NOT NULL,
    license_number VARCHAR(40) NOT NULL UNIQUE,
    employment_status VARCHAR(30) NOT NULL,
    PRIMARY KEY (crew_id)
) ENGINE=InnoDB;

CREATE TABLE PAYMENT (
    payment_id INT AUTO_INCREMENT,
    amount DECIMAL(10,2) NOT NULL,
    tax DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    final_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    payment_method VARCHAR(30) NOT NULL,
    payment_date DATETIME NOT NULL,
    payment_status VARCHAR(30) NOT NULL,
    booking_id INT NOT NULL UNIQUE,
    PRIMARY KEY (payment_id),
    FOREIGN KEY (booking_id) REFERENCES BOOKING(booking_id),
    CHECK (amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE FLIGHT_CREW (
    flight_id INT NOT NULL,
    crew_id INT NOT NULL,
    PRIMARY KEY (flight_id, crew_id),
    FOREIGN KEY (flight_id) REFERENCES FLIGHT(flight_id),
    FOREIGN KEY (crew_id) REFERENCES CREW_MEMBER(crew_id)
) ENGINE=InnoDB;

CREATE TABLE USERS (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Booking_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT,
    passenger_id INT,
    flight_id INT,
    booking_date DATETIME,
    seat_number VARCHAR(10),
    travel_class VARCHAR(30),
    booking_status VARCHAR(30),
    deleted_at DATETIME
) ENGINE=InnoDB;

INSERT INTO AIRPORT (airport_id, airport_name, city, country, airport_code) VALUES
(1, 'Hazrat Shahjalal International Airport', 'Dhaka', 'Bangladesh', 'DAC'),
(2, 'Shah Amanat International Airport', 'Chattogram', 'Bangladesh', 'CGP'),
(3, 'Osmani International Airport', 'Sylhet', 'Bangladesh', 'ZYL'),
(4, 'Coxs Bazar Airport', 'Coxs Bazar', 'Bangladesh', 'CXB'),
(5, 'Shah Makhdum Airport', 'Rajshahi', 'Bangladesh', 'RJH');

INSERT INTO AIRCRAFT (aircraft_id, model, manufacturer, seating_capacity, maintenance_status) VALUES
(1, 'Boeing 787-8', 'Boeing', 271, 'Available'),
(2, 'Airbus A320-200', 'Airbus', 180, 'Available'),
(3, 'Boeing 737-900', 'Boeing', 215, 'Available'),
(4, 'ATR 72-600', 'ATR', 72, 'Available'),
(5, 'Airbus A321neo', 'Airbus', 220, 'Available');

INSERT INTO CREW_MEMBER (crew_id, name, position, license_number, employment_status) VALUES
(1, 'Rafiul Islam', 'Pilot', 'LIC1001', 'Active'),
(2, 'Karim Hasan', 'Co-Pilot', 'LIC1002', 'Active'),
(3, 'Nusrat Jahan', 'Flight Attendant', 'LIC1003', 'Active'),
(4, 'Tanvir Hossain', 'Flight Attendant', 'LIC1004', 'Active'),
(5, 'Sadia Akter', 'Pilot', 'LIC1005', 'Active');

INSERT INTO PASSENGER (passenger_id, full_name, passport_number, nationality, phone_number, email) VALUES
(1, 'Tareq Rahman', 'BG123456', 'Bangladeshi', '01712345678', 'tareq@gmail.com'),
(2, 'Mahmudul Hasan', 'BG234567', 'Bangladeshi', '01812345678', 'mahmud@gmail.com'),
(3, 'Nusrat Jahan', 'BG345678', 'Bangladeshi', '01912345678', 'nusrat@gmail.com'),
(4, 'Sabbir Ahmed', 'BG456789', 'Bangladeshi', '01612345678', 'sabbir@gmail.com'),
(5, 'Fatima Islam', 'BG567890', 'Bangladeshi', '01512345678', 'fatima@gmail.com');

INSERT INTO FLIGHT (flight_id, flight_number, departure_airport_id, arrival_airport_id, departure_time, arrival_time, flight_status, aircraft_id) VALUES
(1, 'BG101', 1, 2, '2026-12-01 08:00:00', '2026-12-01 08:50:00', 'Scheduled', 1),
(2, 'BG202', 1, 3, '2026-12-02 10:00:00', '2026-12-02 11:00:00', 'Scheduled', 2),
(3, 'BG303', 1, 4, '2026-12-03 14:00:00', '2026-12-03 15:10:00', 'Scheduled', 3),
(4, 'BG404', 2, 5, '2026-12-04 09:00:00', '2026-12-04 10:00:00', 'Scheduled', 4),
(5, 'BG505', 5, 1, '2026-12-05 16:00:00', '2026-12-05 17:00:00', 'Scheduled', 5);

INSERT INTO BOOKING (booking_id, passenger_id, flight_id, booking_date, seat_number, travel_class, booking_status) VALUES
(1, 1, 1, '2026-11-10 10:00:00', '12A', 'Economy', 'Confirmed'),
(2, 2, 2, '2026-11-12 11:00:00', '14A', 'Economy', 'Confirmed'),
(3, 3, 3, '2026-11-13 12:00:00', '08B', 'Business', 'Confirmed'),
(4, 4, 4, '2026-11-14 13:00:00', '21C', 'Economy', 'Confirmed'),
(5, 5, 5, '2026-11-15 14:00:00', '05A', 'Business', 'Confirmed');

INSERT INTO PAYMENT (payment_id, amount, tax, discount, final_amount, payment_method, payment_date, payment_status, booking_id) VALUES
(1, 5000.00, 0.00, 0.00, 5000.00, 'Credit Card', '2026-11-10 10:15:00', 'Paid', 1),
(2, 4500.00, 0.00, 0.00, 4500.00, 'Mobile Banking', '2026-11-12 11:30:00', 'Paid', 2),
(3, 12500.00, 0.00, 0.00, 12500.00, 'Credit Card', '2026-11-13 12:30:00', 'Paid', 3),
(4, 5200.00, 0.00, 0.00, 5200.00, 'Cash', '2026-11-14 13:30:00', 'Paid', 4),
(5, 15000.00, 0.00, 0.00, 15000.00, 'Debit Card', '2026-11-15 14:30:00', 'Paid', 5);

INSERT INTO FLIGHT_CREW (flight_id, crew_id) VALUES
(1, 1),
(1, 3),
(2, 2),
(2, 3),
(3, 1),
(3, 4),
(4, 3),
(4, 5),
(5, 1),
(5, 2),
(5, 4);

DELIMITER //

CREATE TRIGGER check_seat_availability
BEFORE INSERT ON BOOKING
FOR EACH ROW
BEGIN
    DECLARE seat_exists INT;

    SELECT COUNT(*) INTO seat_exists
    FROM BOOKING
    WHERE flight_id = NEW.flight_id
      AND seat_number = NEW.seat_number
      AND booking_status != 'Cancelled';

    IF seat_exists > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking Error: Selected seat is already booked for this flight.';
    END IF;
END//

CREATE TRIGGER recalculate_final_payment
BEFORE UPDATE ON PAYMENT
FOR EACH ROW
BEGIN
    SET NEW.final_amount = NEW.amount + NEW.tax - NEW.discount;
END//

CREATE TRIGGER log_deleted_booking
AFTER DELETE ON BOOKING
FOR EACH ROW
BEGIN
    INSERT INTO Booking_Log (
        booking_id, passenger_id, flight_id, booking_date,
        seat_number, travel_class, booking_status, deleted_at
    )
    VALUES (
        OLD.booking_id, OLD.passenger_id, OLD.flight_id, OLD.booking_date,
        OLD.seat_number, OLD.travel_class, OLD.booking_status, NOW()
    );
END//

DELIMITER ;