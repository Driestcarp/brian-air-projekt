/*
LAB 4C TDDD12
ALBIN LÖFGREN alblo676
TURE STÅHL turst683
*/

-- Brian air database.

DROP PROCEDURE IF EXISTS addYear;
DROP PROCEDURE IF EXISTS addDay;
DROP PROCEDURE IF EXISTS addDestination;
DROP PROCEDURE IF EXISTS addRoute;
DROP PROCEDURE IF EXISTS addFlight; 
DROP PROCEDURE IF EXISTS addReservation;
DROP PROCEDURE IF EXISTS addPerson;
DROP PROCEDURE IF EXISTS addPassenger;
DROP PROCEDURE IF EXISTS addContact;
DROP PROCEDURE IF EXISTS addPayment;
DROP PROCEDURE IF EXISTS addBooking;
DROP PROCEDURE IF EXISTS removeReservation;

-- Functions
DROP FUNCTION IF EXISTS calcFreeSeats;
DROP FUNCTION IF EXISTS calcPrice;
DROP FUNCTION IF EXISTS findPerson;

-- Triggers
DROP TRIGGER IF EXISTS ticketGenerator;

-- Most dependent tables first
DROP TABLE IF EXISTS ba_ticket;
DROP TABLE IF EXISTS ba_booking;
DROP TABLE IF EXISTS ba_contact;
DROP TABLE IF EXISTS ba_payer;
DROP TABLE IF EXISTS ba_passenger;
DROP TABLE IF EXISTS ba_reservation;

-- Still dependent on earlier ones
DROP TABLE IF EXISTS ba_flight;
DROP TABLE IF EXISTS ba_weekly_schedule;
DROP TABLE IF EXISTS ba_weekday_pricing;

-- Base tables with no dependencies
DROP TABLE IF EXISTS ba_route;
DROP TABLE IF EXISTS ba_airport;
DROP TABLE IF EXISTS ba_year;
DROP TABLE IF EXISTS ba_person;

-- Drop views
DROP VIEW IF EXISTS allFlights;

SELECT 'Creating tables' AS 'Message';

CREATE TABLE ba_route (
    route_id INT NOT NULL AUTO_INCREMENT,
    route_price DOUBLE,
    departure_airport_code VARCHAR(3),
    arrival_airport_code VARCHAR(3),
    year INT,
    CONSTRAINT pk_ba_route PRIMARY KEY(route_id)) ENGINE=InnoDB;

CREATE TABLE ba_year (
    year INT,
    profit_factor DOUBLE,
    CONSTRAINT pk_ba_year PRIMARY KEY(year)) ENGINE=InnoDB;

CREATE TABLE ba_airport (
    airport_name VARCHAR(30),
    airport_code VARCHAR(3),
    country VARCHAR(30),
    CONSTRAINT pk_ba_airport PRIMARY KEY(airport_code)) ENGINE=InnoDB;

CREATE TABLE ba_flight (
    flight_id INT NOT NULL AUTO_INCREMENT,
    schedule_id INT,
    week INT,
    year INT,
    CONSTRAINT pk_ba_flight PRIMARY KEY(flight_id)) ENGINE=InnoDB;

CREATE TABLE ba_person (
    person_id INT NOT NULL AUTO_INCREMENT,
    full_name VARCHAR(30),
    passport_number INT,
    CONSTRAINT pk_ba_person PRIMARY KEY(person_id),
    CONSTRAINT uq_ba_person_passport UNIQUE(passport_number)) ENGINE=InnoDB;
    
CREATE TABLE ba_contact (
    person_id INT,
    reservation_number INT,
    email VARCHAR(30),
    phone_number BIGINT
    ) ENGINE=InnoDB;

CREATE TABLE ba_payer (
    creditcard_number BIGINT,
    creditcard_holder VARCHAR(30)
    ) ENGINE=InnoDB;

CREATE TABLE ba_passenger (
    person_id INT,
    reservation_number INT) ENGINE=InnoDB;

CREATE TABLE ba_reservation (
    reservation_number INT,
    flight_id INT,
    CONSTRAINT pk_ba_reservation PRIMARY KEY(reservation_number)) ENGINE=InnoDB;

CREATE TABLE ba_booking (
    booking_id INT NOT NULL AUTO_INCREMENT,
    flight_id INT,
    ticket_price DOUBLE,
    reservation_number INT,
    CONSTRAINT pk_ba_booking PRIMARY KEY(booking_id)) ENGINE=InnoDB;

CREATE TABLE ba_ticket (
    booking_id INT,
    ticket_id INT,
    passport_number INT,
    CONSTRAINT pk_ba_ticket PRIMARY KEY(ticket_id)) ENGINE=InnoDB;

CREATE TABLE ba_weekly_schedule (
    schedule_id INT NOT NULL AUTO_INCREMENT,
    weekday VARCHAR(9),
    year INT,
    departure_time TIME,
    route_id INT,
    CONSTRAINT pk_ba_weekly_schedule PRIMARY KEY(schedule_id)) ENGINE=InnoDB;

CREATE TABLE ba_weekday_pricing (
    weekday VARCHAR(9),
    year INT,
    weekday_price DOUBLE,
    CONSTRAINT pk_ba_weekday_pricing PRIMARY KEY(weekday)) ENGINE=InnoDB;

SELECT 'COMPLETED creating tables' AS 'Message';

-- Add foreign keys
SELECT 'Creating foreign keys' AS 'Message';
ALTER TABLE ba_route ADD CONSTRAINT fk_route_departure_airport FOREIGN KEY (departure_airport_code) REFERENCES ba_airport(airport_code);
ALTER TABLE ba_route ADD CONSTRAINT fk_route_arrival_airport FOREIGN KEY (arrival_airport_code) REFERENCES ba_airport(airport_code);
ALTER TABLE ba_route ADD CONSTRAINT fk_route_year FOREIGN KEY (year) REFERENCES ba_year(year);

ALTER TABLE ba_flight ADD CONSTRAINT fk_flight_route FOREIGN KEY (schedule_id) REFERENCES ba_weekly_schedule(schedule_id);
ALTER TABLE ba_flight ADD CONSTRAINT fk_flight_year FOREIGN KEY (year) REFERENCES ba_year(year);

ALTER TABLE ba_contact ADD CONSTRAINT fk_contact_reservation FOREIGN KEY (reservation_number) REFERENCES ba_reservation(reservation_number);
ALTER TABLE ba_contact ADD CONSTRAINT fk_contact_person FOREIGN KEY (person_id) REFERENCES ba_person(person_id);

ALTER TABLE ba_passenger ADD CONSTRAINT fk_passenger_person FOREIGN KEY (person_id) REFERENCES ba_person(person_id);
ALTER TABLE ba_passenger ADD CONSTRAINT fk_passenger_reservation FOREIGN KEY (reservation_number) REFERENCES ba_reservation(reservation_number);

ALTER TABLE ba_reservation ADD CONSTRAINT fk_reservation_flight FOREIGN KEY (flight_id) REFERENCES ba_flight(flight_id);

ALTER TABLE ba_booking ADD CONSTRAINT fk_booking_flight FOREIGN KEY (flight_id) REFERENCES ba_flight(flight_id);
ALTER TABLE ba_booking ADD CONSTRAINT fk_booking_reservation_number FOREIGN KEY (reservation_number) REFERENCES ba_reservation(reservation_number);

ALTER TABLE ba_ticket ADD CONSTRAINT fk_ticket_booking FOREIGN KEY (booking_id) REFERENCES ba_booking(booking_id);
ALTER TABLE ba_ticket ADD CONSTRAINT fk_ticket_passport FOREIGN KEY (passport_number) REFERENCES ba_person(passport_number);

ALTER TABLE ba_weekly_schedule ADD CONSTRAINT fk_weekly_schedule_route FOREIGN KEY (route_id) REFERENCES ba_route(route_id);
ALTER TABLE ba_weekly_schedule ADD CONSTRAINT fk_weekly_schedule_weekday FOREIGN KEY (weekday) REFERENCES ba_weekday_pricing(weekday);
ALTER TABLE ba_weekly_schedule ADD CONSTRAINT fk_weekly_schedule_year FOREIGN KEY (year) REFERENCES ba_year(year);

ALTER TABLE ba_weekday_pricing ADD CONSTRAINT fk_date_year FOREIGN KEY (year) REFERENCES ba_year(year);
SELECT 'COMPLETED foreign keys' AS 'Message';

-- Add procedures
DELIMITER //
SELECT 'Creating procedures' AS 'Message';

CREATE PROCEDURE addYear (
    IN in_year INT,
    IN in_profit_factor DOUBLE
)
BEGIN
    INSERT INTO ba_year (year, profit_factor)
    VALUES (in_year, in_profit_factor);
END;
//
SELECT 'COMPLETED addYear' AS 'Message';

CREATE PROCEDURE addDay (
    IN in_year INT,
    IN in_weekday VARCHAR(9),
    IN in_weekday_pricing DOUBLE
)
BEGIN
    INSERT INTO ba_weekday_pricing (year, weekday, weekday_price)
    VALUES (in_year, in_weekday, in_weekday_pricing);
END;
//
SELECT 'COMPLETED addDay' AS 'Message';

CREATE PROCEDURE addDestination (
    IN in_airport_code VARCHAR(3),
    IN in_airport_name VARCHAR(30),
    IN in_country VARCHAR(30)
)
BEGIN
    INSERT INTO ba_airport (airport_code, airport_name, country)
    VALUES (in_airport_code, in_airport_name, in_country);
END;
//
SELECT 'COMPLETED addDestination' AS 'Message';

CREATE PROCEDURE addRoute (
    IN in_departure_airport_code VARCHAR(3),
    IN in_arrival_airport_code VARCHAR(3),
    IN in_year INT,
    IN in_route_price INT
)
BEGIN
    INSERT INTO ba_route (departure_airport_code, arrival_airport_code, year, route_price)
    VALUES (in_departure_airport_code, in_arrival_airport_code, in_year, in_route_price);
END;
//
SELECT 'COMPLETED addRoute' AS 'Message';

CREATE PROCEDURE addFlight (
    IN in_departure_airport_code VARCHAR(3),
    IN in_arrival_airport_code VARCHAR(3),
    IN in_year INT,
    IN in_weekday VARCHAR(9),
    IN in_departure_time TIME
)
BEGIN
SELECT * FROM ba_route;
    SET @this_route_id = (SELECT route_id FROM ba_route 
	    WHERE departure_airport_code = in_departure_airport_code AND arrival_airport_code = in_arrival_airport_code AND year = in_year
    );

    INSERT INTO ba_weekly_schedule (weekday, year, departure_time, route_id)
    VALUES (in_weekday, in_year, in_departure_time, @this_route_id);

    SET @in_schedule_id = (
        SELECT schedule_id FROM ba_weekly_schedule
	    ORDER BY schedule_id DESC
	    LIMIT 1
    );
    SET @i = 1;
	WHILE (@i <= 52) DO
		INSERT INTO ba_flight(schedule_id, week, year)
		VALUES(@in_schedule_id, @i, in_year);
	    SET @i = @i + 1;
	END WHILE;
END;
//

DELIMITER ;
SELECT 'PROCEDURES COMPLETED' AS 'Message';

-- Add Functions
DELIMITER //
CREATE FUNCTION calcFreeSeats (flight INT)
RETURNS INT
BEGIN
    DECLARE seats INT;

    SELECT count(*) INTO seats 
    FROM ba_ticket
    WHERE booking_id IN (
        SELECT booking_id FROM ba_booking 
        WHERE flight_id = flight
    );
    
    RETURN 40 - seats;
END; 
//

SELECT 'COMPLETED calcFreeSeats' AS 'Message';

CREATE FUNCTION calcPrice (flight INT)
RETURNS DOUBLE 
BEGIN
    DECLARE calc_route_price DOUBLE;
    DECLARE calc_weekday_factor DOUBLE;
    DECLARE calc_profit_factor DOUBLE;
    DECLARE calc_seat_factor DOUBLE;
    
    SET calc_seat_factor = (40 - calcFreeSeats(flight) + 1) / 40;
    
    SELECT profit_factor INTO calc_profit_factor FROM ba_year
    WHERE year = (SELECT year FROM ba_flight WHERE flight_id = flight);

    SELECT weekday_price INTO calc_weekday_factor FROM ba_weekday_pricing
    WHERE weekday = (SELECT weekday FROM ba_weekly_schedule 
        WHERE schedule_id = (SELECT schedule_id FROM ba_flight 
            WHERE flight_id = flight));    

    SELECT route_price INTO calc_route_price FROM ba_route
    WHERE route_id = (SELECT route_id FROM ba_weekly_schedule 
        WHERE schedule_id = (SELECT schedule_id FROM ba_flight 
            WHERE flight_id = flight));

    RETURN ROUND(calc_route_price * calc_weekday_factor * calc_seat_factor * calc_profit_factor, 3);
END;
//

DELIMITER ;
SELECT 'COMPLETED calcPrice' AS 'Message';
SELECT 'COMPLETED FUNCTIONS' AS 'Message';

-- Add Triggers
DELIMITER //
CREATE TRIGGER ticketGenerator AFTER INSERT ON ba_booking FOR EACH ROW
BEGIN 
    DECLARE new_ticket_id INT;
    DECLARE ticket_exists INT;
    DECLARE number_of_passengers INT;
    DECLARE current_passanger INT;

    SELECT count(*) INTO number_of_passengers FROM ba_passenger WHERE reservation_number = NEW.reservation_number;

    REPEAT
        REPEAT
            SET new_ticket_id = FLOOR(RAND() * 1000000000);

            SELECT COUNT(*) INTO ticket_exists
            FROM ba_ticket
            WHERE ticket_id = new_ticket_id;

        UNTIL ticket_exists = 0
        END REPEAT;

        SET number_of_passengers = number_of_passengers - 1;

        SELECT passport_number INTO current_passanger
        FROM ba_person WHERE person_id in (SELECT person_id FROM ba_passenger
        WHERE reservation_number = NEW.reservation_number)
        LIMIT 1 OFFSET number_of_passengers;

        INSERT INTO ba_ticket (ticket_id, passport_number, booking_id)
        VALUES (new_ticket_id, current_passanger, NEW.booking_id);

    UNTIL number_of_passengers <= 0
    END REPEAT;
END;
//

DELIMITER ;

SELECT 'COMPLETED ticketGenerator' AS 'Message';
SELECT 'COMPLETED TRIGGERS' AS 'Message';



DELIMITER //
CREATE PROCEDURE addReservation(
    IN in_departure_airport_code VARCHAR(3), 
    IN in_arrival_airport_code VARCHAR(3), 
    IN in_year INT, 
    IN in_week INT,
    IN in_weekday VARCHAR(9), 
    IN in_departure_time TIME,
    IN in_number_of_passengers INT, 
    OUT output_reservation_number INT
)
BEGIN
    DECLARE local_flight_id INT;
    DECLARE number_of_free_seats INT;
    DECLARE new_reservation_number INT;
    DECLARE reservation_exists INT;

    SELECT flight_id INTO local_flight_id FROM ba_flight WHERE schedule_id = (
        SELECT schedule_id FROM ba_weekly_schedule WHERE route_id = (
            SELECT route_id FROM ba_route 
            WHERE departure_airport_code = in_departure_airport_code 
            AND arrival_airport_code = in_arrival_airport_code
            AND year = in_year
        ) 
        AND year = in_year 
        AND weekday = in_weekday 
        AND departure_time = in_departure_time
    ) 
    AND week = in_week
    AND year = in_year;
    
    SET number_of_free_seats = calcFreeSeats(local_flight_id);

    REPEAT
        SET new_reservation_number = FLOOR(RAND() * 1000000000);

        SELECT COUNT(*) INTO reservation_exists
        FROM ba_reservation
        WHERE reservation_number = new_reservation_number;

    UNTIL reservation_exists = 0
    END REPEAT;
    
    IF number_of_free_seats >= in_number_of_passengers AND local_flight_id IS NOT NULL 
    THEN
        SET output_reservation_number = new_reservation_number; 
        INSERT INTO ba_reservation (reservation_number, flight_id) 
        VALUES (new_reservation_number, local_flight_id);
    ELSE
        IF local_flight_id IS NULL 
        THEN
            SELECT 'There exist no flight for the given route, date and time' as "ERROR";
    
        ELSEIF number_of_free_seats < in_number_of_passengers 
        THEN
            SELECT 'There are not enough seats available on the chosen flight' as "ERROR";
        END IF;
        
        SET output_reservation_number = NULL;
        
    END IF;
END;
//

SELECT 'COMPLETED addReservation' AS 'Message';

CREATE PROCEDURE addPerson(
    IN in_name VARCHAR(30),
    IN in_passport_number INT,
    OUT out_person_id INT
)
BEGIN
    INSERT INTO ba_person (full_name, passport_number) VALUES (in_name, in_passport_number);
    SELECT person_id INTO out_person_id FROM ba_person ORDER BY person_id DESC LIMIT 1;
END;
//

SELECT 'COMPLETED addPerson' AS 'Message';

CREATE FUNCTION findPerson(in_passport_number INT)
RETURNS INT
BEGIN
    RETURN (
        SELECT person_id FROM ba_person 
        WHERE passport_number = in_passport_number
    );
END;
//

SELECT 'COMPLETED findPerson' AS 'Message';

CREATE PROCEDURE addPassenger(
    IN in_reservation_number INT,
    IN in_passport_number INT,
    IN in_name VARCHAR(30)
)
BEGIN
    DECLARE local_person_id INT;
    DECLARE number_of_reservations INT;
    DECLARE does_person_exists INT;
    DECLARE reservation_alredy_paid INT;
    
    SELECT count(*) INTO number_of_reservations 
    FROM ba_reservation 
    WHERE reservation_number = in_reservation_number;
    
    SET does_person_exists = findPerson(in_passport_number);
    
    SELECT count(*) INTO reservation_alredy_paid 
    FROM ba_booking WHERE reservation_number = in_reservation_number;

    IF number_of_reservations > 0 AND reservation_alredy_paid = 0
    THEN
        IF does_person_exists IS NULL
        THEN
            CALL addPerson(in_name, in_passport_number, local_person_id);
        ELSE
            SET local_person_id = does_person_exists;
        END IF;
        INSERT INTO ba_passenger(person_id, reservation_number)
        VALUES (local_person_id, in_reservation_number);
    ELSE
        IF reservation_alredy_paid > 0
        THEN
            SELECT ' The booking has already been payed and no futher passengers can be added' AS 'ERROR';
        ELSEIF number_of_reservations <= 0
        THEN
            SELECT 'The given reservation number does not exist' AS 'ERROR';
        END IF;
    END IF;
END;
//

SELECT 'COMPLETED addPassenger' AS 'Message';

CREATE PROCEDURE addContact(
    IN in_reservation_number INT, 
    IN in_passport_number INT,
    IN in_email VARCHAR(30),
    in in_phone_number BIGINT
)
BEGIN
    DECLARE person_id INT;
    DECLARE number_of_reservations INT;
    DECLARE is_person_on_flight INT;
    
    SET person_id = findPerson(in_passport_number);
    SELECT count(*) INTO number_of_reservations 
    FROM ba_reservation 
    WHERE reservation_number = in_reservation_number;
    
    SELECT count(*) INTO is_person_on_flight 
    FROM ba_passenger
    WHERE reservation_number = in_reservation_number 
    AND person_id = (
        SELECT person_id FROM ba_person 
        WHERE passport_number = in_passport_number
    );

    IF number_of_reservations > 0 AND is_person_on_flight > 0 
    THEN
        INSERT INTO ba_contact(person_id, reservation_number, email, phone_number)
        VALUES (person_id, in_reservation_number, in_email, in_phone_number);
    ELSE
        IF  number_of_reservations <= 0
        THEN
            SELECT 'The given reservation number does not exist' AS 'ERROR';
        ELSEIF is_person_on_flight <= 0 
        THEN
            SELECT 'The person is not a passenger of the reservation' AS 'ERROR';
        END IF;
    END IF;
END;
//

SELECT 'COMPLETED addContact' AS 'Message';

CREATE PROCEDURE addBooking(
    IN in_flight_id INT,
    IN in_reservation_number INT
) 
BEGIN
    DECLARE new_ticket_price DOUBLE;
    SET new_ticket_price = calcPrice(in_flight_id);

    SELECT * FROM ba_flight WHERE flight_id = in_flight_id;
    SELECT * FROM ba_reservation WHERE reservation_number = in_reservation_number;

    INSERT INTO ba_booking(flight_id, ticket_price, reservation_number) 
    VALUES (in_flight_id, new_ticket_price, in_reservation_number);
END;
//

SELECT 'COMPLETED addBooking' AS 'Message';

CREATE PROCEDURE removeReservation(
    IN in_reservation_number INT
)
BEGIN
    DELETE FROM ba_passenger 
    WHERE reservation_number = in_reservation_number;
    DELETE FROM ba_contact 
    WHERE reservation_number = in_reservation_number;
    DELETE FROM ba_reservation 
    WHERE reservation_number = in_reservation_number;
END;
//

SELECT 'COMPLETED removeReservation' AS 'MESSAGE';

CREATE PROCEDURE addPayment(
    IN in_reservation_number INT,
    IN in_creditcard_holder VARCHAR(30),
    IN in_creditcard_number BIGINT
) 
BEGIN
    DECLARE passengers INT;
    DECLARE contact INT;
    DECLARE local_flight_id INT;
    DECLARE free_seats INT;

    SELECT count(person_id) INTO passengers 
    FROM ba_passenger 
    WHERE reservation_number = in_reservation_number;

    SELECT phone_number INTO contact 
    FROM ba_contact 
    WHERE reservation_number = in_reservation_number;

    SELECT flight_id INTO local_flight_id 
    FROM ba_reservation 
    WHERE reservation_number = in_reservation_number;

    SET free_seats = calcFreeSeats(local_flight_id);
    -- SELECT SLEEP(5); -- for 10d
    IF passengers > 0 
        AND contact IS NOT NULL 
        AND passengers IS NOT NULL 
        AND local_flight_id IS NOT NULL
        AND passengers <= free_seats
    THEN
        INSERT INTO ba_payer(creditcard_number, creditcard_holder) 
        VALUES (in_creditcard_number, in_creditcard_holder);
        CALL addBooking(local_flight_id, in_reservation_number);
    ELSE
        IF  passengers > free_seats
        THEN 
            SELECT "There are not enough seats available on the flight anymore, deleting reservation" AS 'ERROR';
            CALL removeReservation(in_reservation_number);
        ELSEIF local_flight_id IS NULL 
        THEN
            SELECT "The given reservation number does not exist" AS 'ERROR';
        ELSEIF contact IS NULL
        THEN
            SELECT "The reservation has no contact yet" AS 'ERROR';
        END IF;
    END IF;
END;
//

DELIMITER ;
SELECT 'COMPLETED addPayment' AS 'Message';


CREATE VIEW allFlights AS 
SELECT
    dep_airport.airport_name AS departure_city_name,
    arr_airport.airport_name AS destination_city_name,
    ws.departure_time AS departure_time,
    ws.weekday AS departure_day,
    f.week AS departure_week,
    f.year AS departure_year,
    calcFreeSeats(f.flight_id) AS nr_of_free_seats,
    calcPrice(f.flight_id) AS current_price_per_seat
FROM ba_flight f
JOIN ba_weekly_schedule ws ON f.schedule_id = ws.schedule_id
JOIN ba_route r ON ws.route_id = r.route_id
JOIN ba_airport dep_airport ON r.departure_airport_code = dep_airport.airport_code
JOIN ba_airport arr_airport ON r.arrival_airport_code = arr_airport.airport_code;

SELECT 'COMPLETED VIEW allFlights' AS 'MESSAGE';

SELECT 'ALL COMPLETED' AS 'YAY!';