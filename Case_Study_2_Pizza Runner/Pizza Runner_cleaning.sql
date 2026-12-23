-- starting with Profiling
select * from pz_runners; -- look good have 2 columns 
select * from pz_pizza_names; -- look good have 2 columns
select * from PZ_pizza_toppings;-- seems good

select * from PZ_runner_orders; -- has problem 6 columns, pickup_time , dstance ,duration and canellaton has null emty values
select * from pz_customer_orders;-- has problem has 6 columns here each order id represent each pizza order , jere exculsion and entra has null values null string etc and has group values in a singl row
select * from pz_pizza_recipes; -- good but confusing 2 column has multiple data seprated by comma

-- Check column names and data types
DESCRIBE PZ_customer_orders; -- here order_id can be null x default value as null ,  

DESCRIBE PZ_runner_orders; -- same order_id and runner_id are in drest of them are varchar 

-- Check total records
SELECT COUNT(*) AS total_customer_records
FROM PZ_customer_orders; -- 14

SELECT COUNT(*) AS total_runner_records
FROM PZ_runner_orders; -- 10

-- =========================================================================================================================================
SELECT
    COUNT(*) AS total_records,

    -- Exclusions
    SUM(CASE WHEN exclusions IS NULL THEN 1 ELSE 0 END) AS exclusion_null,
    SUM(CASE WHEN exclusions = '' THEN 1 ELSE 0 END) AS exclusion_empty,
    SUM(CASE WHEN exclusions = 'null' THEN 1 ELSE 0 END) AS exclusion_text_null,

    -- Extras
    SUM(CASE WHEN extras IS NULL THEN 1 ELSE 0 END) AS extras_null,
    SUM(CASE WHEN extras = '' THEN 1 ELSE 0 END) AS extras_empty,
    SUM(CASE WHEN extras = 'null' THEN 1 ELSE 0 END) AS extras_text_null

FROM PZ_customer_orders;

-- to clean we make clone of data:

-- Step 1: Create a cleaned copy
CREATE TABLE PZ_customer_orders_clean AS
SELECT *
FROM PZ_customer_orders;

SET SQL_SAFE_UPDATES = 0;

-- Step 2: Clean exclusions
UPDATE PZ_customer_orders_clean
SET exclusions = NULL
WHERE exclusions = ''
   OR exclusions = 'null';


-- Step 3: Clean extras
UPDATE PZ_customer_orders_clean
SET extras = NULL
WHERE extras = ''
   OR extras = 'null';

SELECT
    COUNT(*) AS total_records,

    -- Exclusions
    SUM(CASE WHEN exclusions IS NULL THEN 1 ELSE 0 END) AS exclusion_null,
    SUM(CASE WHEN exclusions = '' THEN 1 ELSE 0 END) AS exclusion_empty,
    SUM(CASE WHEN exclusions = 'null' THEN 1 ELSE 0 END) AS exclusion_text_null,

    -- Extras
    SUM(CASE WHEN extras IS NULL THEN 1 ELSE 0 END) AS extras_null,
    SUM(CASE WHEN extras = '' THEN 1 ELSE 0 END) AS extras_empty,
    SUM(CASE WHEN extras = 'null' THEN 1 ELSE 0 END) AS extras_text_null

FROM PZ_customer_orders_clean;

SELECT *
FROM PZ_customer_orders_clean
WHERE extras IS NOT NULL;

-- search for duplicated
SELECT
    order_id,
    customer_id,
    pizza_id,
    exclusions,
    extras,
    order_time,
    COUNT(*) AS duplicate_count
FROM PZ_customer_orders_clean
GROUP BY
    order_id,
    customer_id,
    pizza_id,
    exclusions,
    extras,
    order_time
HAVING COUNT(*) > 1;

-- confirm 
SELECT *
FROM PZ_customer_orders_clean
WHERE order_id = 4
  AND customer_id = 103
  AND pizza_id = 1
  AND exclusions = '4'
  AND extras IS NULL;
  
  -- delete 
  DELETE FROM PZ_customer_orders_clean
WHERE order_id = 4
  AND customer_id = 103
  AND pizza_id = 1
  AND exclusions = '4'
  AND extras IS NULL
LIMIT 1;


-- check 
select * from PZ_customer_orders_clean;

-- to slipt rows:
-- 1st make it into json formate 
update pz_customer_orders_clean set extras = replace('1,5',',','","') where order_id =9;

-- coze by mistak i updated both the rows 
delete from pz_customer_orders_clean where order_id = 10;
INSERT INTO pz_customer_orders_clean VALUES
(10, 104, 1, NULL, NULL, '2020-01-11 18:34:49'),
(10, 104, 1, '2, 6', '1, 4', '2020-01-11 18:34:49');

update pz_customer_orders_clean set exclusions = replace('2,6',',','","') where 
order_id =10 and 
extras is not null and 
exclusions is not null;

-- NOw we Concatinate the with  
update pz_customer_orders_clean set extras = concat('["','1","5','"]') where order_id =9;
update pz_customer_orders_clean set extras = concat('["','1","4','"]') where 
order_id =10 and 
extras is not null and 
exclusions is not null;

-- use JSON_Table()
create table extras (
SELECT
    p.order_id,
    p.customer_id,
    p.pizza_id,
    p.exclusions,
    j.extras,
    p.order_time

FROM PZ_customer_orders_clean p

LEFT JOIN JSON_TABLE(
    p.extras,
    '$[*]'
    COLUMNS (
        extras INT PATH '$'
    )
) AS j ON TRUE
);

Create table exclusions (
SELECT
    p.order_id,
    p.customer_id,
    p.pizza_id,
    j.exclusions,
    p.extras,
    p.order_time

FROM PZ_customer_orders_clean p
LEFT JOIN 
JSON_TABLE(
    p.exclusions,
    '$[*]'
    COLUMNS (exclusions INT PATH '$')
) 
AS j ON TRUE);

-- All TABLES
select * from exclusions;
select * from extras;
select * from pz_customer_orders_clean;
DESCRIBE PZ_customer_orders;

-- =======================================================================================================================================
-- RUNNER TABLE
select * from pz_runner_orders;
DESCRIBE PZ_runner_orders_Clean;
/* 
here i see pickup_timme is varchar ---> Date/Time
in cancellation column their is some empty cell, NULL and 'Null' text written null change all of them into ---> NULL 
in Duration column their are some minutes mins etc we need to fix that 
in distance also we need to put km in all rows
*/
select 
sum(case when cancellation is null then 1 else 0 end) as null_C,
sum(case when cancellation = '' then 1 else 0 end) as space_C,
sum(case when cancellation = 'null'  then 1 else 0 end) as null_s_C
from pz_runner_orders;

select * from pz_runner_orders_clean;
Update pz_runner_orders_clean set cancellation = null where cancellation = '' or Cancellation = 'null';

-- distance
UPDATE PZ_runner_orders_clean
SET distance = REPLACE(
    REPLACE(distance, 'km', ''),
    ' ',
    ''
)
WHERE distance IS NOT NULL;

-- duration 
UPDATE PZ_runner_orders_clean
SET duration = REPLACE(
    REPLACE(
        REPLACE(
            REPLACE(duration, 'minutes', ''),
            'minute', ''
        ),
        'mins', ''
    ),
    ' ',
    ''
)
WHERE duration IS NOT NULL;

-- null in duration and distance 
UPDATE PZ_runner_orders_clean
SET pickup_time = NULL
WHERE TRIM(pickup_time) = 'null';

UPDATE PZ_runner_orders_clean
SET distance = NULL
WHERE TRIM(distance) = 'null';

UPDATE PZ_runner_orders_clean
SET duration = NULL
WHERE TRIM(duration) = 'null';

-- ALTER
ALTER TABLE PZ_runner_orders_clean
MODIFY pickup_time DATETIME,
MODIFY distance DECIMAL(5,2),
MODIFY duration INT;

-- =================================================================================================================================
-- PIZZA RECIPES CLEANING
select * from pz_pizza_recipes_split;
rename table pz_pizza_recipes_split to pz_pizza_recipes_clean;
CREATE TABLE PZ_pizza_recipes_split AS
SELECT
    p.pizza_id,
    j.topping_id
FROM PZ_pizza_recipes_clean p
JOIN 
JSON_TABLE(
    CONCAT(
        '["',
        REPLACE(REPLACE(p.toppings, ' ', ''), ',', '","'),
        '"]'
    ),
    '$[*]'
    COLUMNS (
        topping_id INT PATH '$'
    )
) AS j;

-- RENAME TABLE:
rename table pz_pizza_recipes_split to pz_pizza_recipes_clean;
select * from pz_pizza_recipes_clean;
