-- Set DB to be used
USE assign2db;

-- Part 1 SQL Updates
-- first instruction
SELECT * FROM customer;
UPDATE customer SET firstname = 'Wonder', lastname = 'Woman' WHERE firstname = 'Super' AND lastname = 'Man';

-- second instruction
SELECT * FROM purchases;
UPDATE purchases SET quantity = 5 WHERE cusID = (SELECT cusID FROM customer WHERE firstname = 'Sideshow');

-- third instruction
SELECT * FROM customer;
UPDATE customer SET city = 'Boston' WHERE agentID = (SELECT agentID FROM agent WHERE firstname = 'Regis');

-- final view of customer and product table
SELECT * FROM customer;
SELECT * FROM purchases;

-- Part 2 SQL Inserts
-- instruct 1
INSERT INTO agent (agentID, firstname, lastname, city, commission) VALUES ('13', 'Eren', 'Yeager', 'Toronto', 99);

-- instruct 2
INSERT INTO product (prodID, description, cost, quantityonhand) VALUES ('7', 'Skates', 299.99, 50);

-- instruct 3
INSERT INTO customer (cusID, firstname, lastname, city, phonenumber, agentID) VALUES ('41', 'Zeke', 'Yeager', 'Toronto', '9056767676', '13');

-- instruct 4
INSERT INTO purchases (cusID, prodID, quantity) VALUES ('41', '7', 10);

-- final view 
SELECT * FROM agent;
SELECT * FROM product;
SELECT * FROM customer;
SELECT * FROM purchases;

-- Part 3 SQL Queries
-- Query 1
-- Show the description of all the products
SELECT description FROM product;

-- Query 2
-- Show the city of all customers with no repeats
SELECT DISTINCT city FROM customer;

-- Query 3
-- Show all the data in the agent table, but show them in order of their cities in ascending order
SELECT * FROM agent ORDER BY city ASC;

-- Query 4
-- Show the first and last name of all customers from the city of Springfield
SELECT firstname, lastname FROM customer WHERE city = 'Springfield';

-- Query 5
-- List the last name of all customers who deal with Hugh (the agent who deals with these customers must have a first name of Hugh)
SELECT c.lastname FROM customer AS c JOIN agent AS a ON c.agentID = a.agentID WHERE a.firstname = 'Hugh';

-- Query 6
-- List the description of any product with the letters "pad" or "Pad" in the description name
SELECT description FROM product WHERE description LIKE '%pad%' OR description LIKE '%Pad%';

-- Query 7
-- For any customer who has actually purchased products, list the first and last name of
-- each customer, the description of each product they have purchase and the quantity they have purchased of that product.
SELECT 
    c.firstname,
    c.lastname,
    p.description AS product_description,
    pr.quantity AS quantity_purchased
FROM
    customer AS c
JOIN
    purchases AS pr
    ON c.cusID = pr.cusID
JOIN
    product AS p
    ON pr.prodID = p.prodID;

-- Query 8
-- Find the total number of products purchased (not that he has purchase 3 different
-- products but the total quantity he bought of each product all totaled together) by
-- Homer. Search using his first name, not his customer id. Just display the amount but
-- give it a title of "Homer's Total Purchases" when the query is run.
SELECT
    SUM(pr.quantity) AS "Homer's Total Purchases"
FROM
    customer AS c
JOIN
    purchases AS pr
    ON c.cusID = pr.cusID
WHERE
    c.firstname = 'Homer';

-- Query 9
-- For any customer who has actually purchased products, find the total quantity of all the
-- products purchased by each customer, print out the first and last name of the customer
-- and their total number of purchases (thus your total, when you print out Homers name,
-- should be the same as in query 8 above).
SELECT
    c.firstname,
    c.lastname,
    SUM(pr.quantity) AS total_purchased_quantity
FROM
    customer AS c
JOIN
    purchases AS pr
    ON c.cusID = pr.cusID
GROUP BY
    c.cusID,
    c.firstname,
    c.lastname;

-- Query 10
-- List the descriptions and quantity on hand of any products that have not been
-- purchased by anyone.
SELECT
    p.description,
    p.quantityonhand
FROM
    product AS p
LEFT JOIN
    purchases AS pr
    ON p.prodID = pr.prodID
WHERE
    pr.cusID IS NULL;

-- Query 11
-- List the first and last name of any agent and customer and the name of the city in
-- situations where the agent who deals with a customer is from the same city as their
-- customer.
SELECT
    a.firstname AS agent_firstname,
    a.lastname AS agent_lastname,
    c.firstname AS customer_firstname,
    c.lastname AS customer_lastname,
    a.city AS common_city
FROM
    agent AS a
JOIN
    customer AS c
    ON a.agentID = c.agentID
WHERE
    a.city = c.city;

-- Query 12
-- List the total number of Knee Pads that have been purchased and also display the
-- number of knee pads we currently have in stock. Give the result a nice title for both
-- values.
SELECT
    (
        SELECT
            SUM(pr.quantity)
        FROM
            purchases AS pr
        JOIN
            product AS p
            ON pr.prodID = p.prodID
        WHERE
            p.description = 'Knee Pads'
    ) AS "Total Knee Pads Purchased",
    (
        SELECT
            quantityonhand
        FROM
            product
        WHERE
            description = 'Knee Pads'
    ) AS "Knee Pads In Stock";

-- Query 13
-- Find all products (product id and description) which have been purchased by 2 or more
-- customers and also display how many customers have purchased them.
SELECT
    p.prodID,
    p.description,
    COUNT(DISTINCT pr.cusID) AS number_of_customers
FROM
    product AS p
JOIN
    purchases AS pr
    ON p.prodID = pr.prodID
GROUP BY
    p.prodID,
    p.description
HAVING
    COUNT(DISTINCT pr.cusID) >= 2;

-- Query 14
-- Find the first name and last name of the agent who has made the most money for
-- themselves (their customer sales * their commission). Display the total money amount
-- as well. Format the money using the FORMAT command (HINT google FORMAT and
-- CONCAT) so that it money (i.e. 2 decimal places) with a $ at the front (left of number)
-- and give this column the title "Highest Commission Payment".
SELECT
    a.firstname,
    a.lastname,
    CONCAT(
        '$',
        FORMAT(SUM(pr.quantity * p.cost) * (a.commission / 100), 2)
    ) AS "Highest Commission Payment"
FROM
    agent AS a
JOIN
    customer AS c
    ON a.agentID = c.agentID
JOIN
    purchases AS pr
    ON c.cusID = pr.cusID
JOIN
    product AS p
    ON pr.prodID = p.prodID
GROUP BY
    a.agentID,
    a.firstname,
    a.lastname
ORDER BY
    SUM(pr.quantity * p.cost) * (a.commission / 100) DESC
LIMIT 1;

-- Query 15
-- This query answers: For each agent, what is the product (by quantity) that their customers purchase the most,
-- and what is that total quantity? It helps identify specialized agent sales patterns
WITH AgentProductSales AS (
    SELECT
        a.agentID,
        a.firstname AS agent_firstname,
        a.lastname AS agent_lastname,
        p.description AS product_description,
        SUM(pr.quantity) AS total_quantity_sold,
        ROW_NUMBER() OVER (PARTITION BY a.agentID ORDER BY SUM(pr.quantity) DESC) AS rn
    FROM
        agent AS a
    JOIN
        customer AS c
        ON a.agentID = c.agentID
    JOIN
        purchases AS pr
        ON c.cusID = pr.cusID
    JOIN
        product AS p
        ON pr.prodID = p.prodID
    GROUP BY
        a.agentID,
        a.firstname,
        a.lastname,
        p.description
)
SELECT
    agent_firstname,
    agent_lastname,
    product_description AS "Agent's Top Product",
    total_quantity_sold AS "Units of Top Product Sold"
FROM
    AgentProductSales
WHERE
    rn = 1;

-- Part 4 SQL Views/Deletes
-- create a view named CustomerProductPurchasesSummary
CREATE VIEW CustomerProductPurchasesSummary AS
SELECT
    c.firstname AS customer_firstname,
    c.lastname AS customer_lastname,
    p.description AS product_description,
    pr.quantity AS quantity_purchased,
    p.cost AS item_price,
    (pr.quantity * p.cost) AS total_cost
FROM
    customer AS c
JOIN
    purchases AS pr
    ON c.cusID = pr.cusID
JOIN
    product AS p
    ON pr.prodID = p.prodID;

-- proof view works
SELECT * FROM CustomerProductPurchasesSummary;

-- select only the rows from the view where customers spent more than 100 dollars on the total items of a product
SELECT * FROM CustomerProductPurchasesSummary WHERE total_cost > 100;

-- query to show everything currently in the product table
SELECT * FROM product;

-- delete product with the product ID of 44
DELETE FROM product WHERE prodID = '44';
-- The product with ID '44' was deleted because it was not referenced by any
-- entries in the purchases table, so no fk constraints were violated

-- proof the delete worked
SELECT * FROM product;

-- query to show all the data about every agent
SELECT * FROM agent;

-- delete all agents who are from Ottawa
DELETE FROM agent WHERE city = 'Ottawa';
-- The agent from Ottawa was successfully deleted because there were no 
-- customers associated with that agent

-- proof the delete worked
SELECT * FROM agent;

-- delete all the agents who are from Bedrock
DELETE FROM agent WHERE city = 'Bedrock';
-- The row for Agent '33' (David Letterman from Bedrock) was NOT deleted because
-- there is a customer (Super Man, cusID '13') who still references this agentID ('33')
-- This is due to a foreign key constraint in the 'customer' table preventing the deletion
-- of an agent while associated customers exist

-- proof the delete didn't work
SELECT * FROM agent;