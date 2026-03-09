/*
Lab 2 report <Albin Löfgren & Ture Ståhl and alblo676 turst683>
*/

/* All non code should be within SQL-comments like this */ 


/*
Drop all user created tables that have been created when solving the lab
*/

DROP TABLE IF EXISTS jbcopy CASCADE;

DROP VIEW IF EXISTS less_than_avg CASCADE;

DROP VIEW IF EXISTS total_cost_of_each_debit CASCADE;

DROP VIEW IF EXISTS total_cost_of_each_debit_2 CASCADE;


/* Have the source scripts in the file so it is easy to recreate!*/
/*
SOURCE company_schema.sql;
SOURCE company_data.sql;
*/

/*1*/
SELECT '';
SELECT '1)' as QUESTION;

SELECT * 
FROM jbemployee;

/*2*/
SELECT '';
SELECT '2)' as QUESTION;

SELECT name 
FROM jbdept 
ORDER BY name asc;

/*3*/
SELECT '';
SELECT '3)' as QUESTION;

SELECT *
FROM jbparts
WHERE qoh = 0;

/*4*/
SELECT '';
SELECT '4)' as QUESTION;

SELECT * 
FROM jbemployee 
WHERE SALARY >= 9000 
  and SALARY <= 10000;

/*5*/
SELECT '';
SELECT '5)' as QUESTION;

SELECT * 
FROM jbemployee 
order by (STARTYEAR - BIRTHYEAR) asc;

/*6*/
SELECT '';
SELECT '6)' as QUESTION;

SELECT * 
FROM jbemployee 
WHERE name LIKE '%son,%';

/*7*/
SELECT '';
SELECT '7)' as QUESTION;

SELECT * 
FROM jbitem 
WHERE SUPPLIER = (
  SELECT ID FROM jbsupplier where name = 'Fisher-Price'
);

/*8*/
SELECT '';
SELECT '8)' as QUESTION;

SELECT * 
FROM jbitem 
JOIN jbsupplier 
ON jbitem.SUPPLIER = jbsupplier.ID 
WHERE jbsupplier.name = 'Fisher-Price';

/*9*/
SELECT '';
SELECT '9)' as QUESTION;

SELECT * 
FROM jbcity 
WHERE ID in (SELECT CITY FROM jbsupplier);

/*10*/
SELECT '';
SELECT '10)' as QUESTION;

SELECT NAME, COLOR 
FROM jbparts 
WHERE WEIGHT > (SELECT WEIGHT FROM jbparts WHERE NAME = 'card reader');

/*11*/
SELECT '';
SELECT '11)' as QUESTION;

SELECT p1.NAME, p1.COLOR 
FROM jbparts p1
JOIN jbparts p2 ON p2.NAME = 'card reader'
WHERE p1.WEIGHT > p2.WEIGHT;

/*12*/
SELECT '';
SELECT '12)' as QUESTION;

SELECT avg(WEIGHT) 
FROM jbparts
WHERE COLOR = 'black';

/*13*/
SELECT '';
SELECT '13)' as QUESTION;

SELECT jbsupplier.NAME, SUM(jbsupply.QUAN * jbparts.WEIGHT) AS TOTALWEIGHT 
FROM jbsupplier 
JOIN jbsupply on jbsupply.SUPPLIER = jbsupplier.ID 
JOIN jbparts on jbparts.ID = jbsupply.PART
WHERE jbsupplier.CITY in (
  SELECT ID FROM jbcity WHERE STATE = 'Mass'
) GROUP BY jbsupplier.NAME;

/*14*/ 
SELECT '';
SELECT '14)' as QUESTION;

CREATE TABLE jbcopy (
  id INT PRIMARY KEY,
  name VARCHAR(20),
  dept INT NOT NULL,
  price INT,
  qoh INT UNSIGNED,
  supplier INT NOT NULL,
  FOREIGN KEY(id) REFERENCES jbitem(id)
);

INSERT INTO jbcopy (id, name, dept, price, qoh, supplier)
SELECT id, name, dept, price, qoh, supplier
FROM jbitem
WHERE price < (SELECT avg(price) FROM jbitem);

SELECT *
FROM jbcopy;


/*15*/
SELECT '';
SELECT '15)' as QUESTION;

CREATE VIEW less_than_avg AS
SELECT *
FROM jbitem
WHERE price < (SELECT avg(price) FROM jbitem);

SELECT * FROM less_than_avg;

/*16*/
SELECT '';
SELECT '16)' as QUESTION;

/*
A table is static because it stores data physically and only 
changes when updated directly. A view is dynamic as it shows 
real-time results from a query on underlying tables.
*/

/*17*/
SELECT '';
SELECT '17)' as QUESTION;

CREATE VIEW total_cost_of_each_debit AS
SELECT jbdebit.id, 
  SUM(jbsale.QUANTITY * (SELECT PRICE FROM jbitem WHERE ID = jbsale.ITEM)) 
  AS TOTALCOST
FROM jbdebit, jbsale, jbitem
WHERE jbdebit.ID = jbsale.DEBIT AND jbsale.ITEM = jbitem.ID
GROUP BY jbdebit.ID;

SELECT * FROM total_cost_of_each_debit;
/*18*/
SELECT '';
SELECT '18)' as QUESTION;

CREATE VIEW total_cost_of_each_debit_2 AS
SELECT jbsale.DEBIT, 
  SUM(jbsale.QUANTITY * jbitem.PRICE) 
  AS TOTALCOST
FROM jbsale
INNER JOIN jbitem on jbsale.ITEM = jbitem.ID
GROUP BY jbsale.DEBIT; 

SELECT * FROM total_cost_of_each_debit_2;
/* Inner join seemed to be the logical choice in this question 
since it lets us combine two lists with matching keys into one
leaving nothing but the desired outcome while left/right join 
would leave unneccecary data */ 


/*19*/
SELECT '';
SELECT '19 a)' as QUESTION;

DROP TABLE IF EXISTS jbcopy CASCADE;

DELETE FROM jbsale 
WHERE ITEM in ( 
  SELECT ID FROM jbitem WHERE SUPPLIER in (
    SELECT ID FROM jbsupplier WHERE CITY  in (
      SELECT ID FROM jbcity WHERE NAME = 'Los Angeles'
    )
  )  
);

DELETE FROM jbitem 
WHERE SUPPLIER in (
  SELECT ID FROM jbsupplier WHERE CITY  in (
    SELECT ID FROM jbcity WHERE NAME = 'Los Angeles'
  )
);

DELETE FROM jbsupplier 
WHERE CITY in (
  SELECT ID FROM jbcity WHERE NAME = 'Los Angeles'
);



SELECT '';
SELECT '19 b)' as QUESTION;
/*
First we tried to delete the suppliers who are located in LA from the supplier list.
Then it said that they were referenced in the jbitem list so we tried to delete the reference that hindered the supplier deletion.
The jbitem list was then referenced by the jbsale list, thus we decided to delete that too.
We ran all three queries and were able to remove the suppliers from LA.
*/

SELECT '';
SELECT '20)' as QUESTION;

DROP VIEW IF EXISTS jbsale_supply CASCADE;

CREATE VIEW jbsale_supply(supplier, item, quantity) AS
SELECT jbsupplier.name, jbitem.name, jbsale.quantity
FROM jbsupplier, jbitem
LEFT JOIN jbsale on jbsale.item = jbitem.id
WHERE jbsupplier.id = jbitem.supplier;

SELECT supplier, item, sum(quantity) AS sum FROM jbsale_supply
GROUP BY supplier;