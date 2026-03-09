-- Brian air database.

DROP PROCEDURE IF EXISTS addYear;
DROP PROCEDURE IF EXISTS addDay;
DROP PROCEDURE IF EXISTS addDestination;
DROP PROCEDURE IF EXISTS addRoute;
DROP PROCEDURE IF EXISTS addFlight; 
DROP PROCEDURE IF EXISTS addReservation;
DROP PROCEDURE IF EXISTS addPassenger;
DROP PROCEDURE IF EXISTS addContact;
DROP PROCEDURE IF EXISTS addPayment;
DROP PROCEDURE IF EXISTS addBooking;


-- Functions
DROP FUNCTION IF EXISTS calcFreeSeats;
DROP FUNCTION IF EXISTS calcPrice;
DROP FUNCTION IF EXISTS addPerson;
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

SELECT "All tables and views are dropped" as "Message";
SHOW TABLES;