
Select * from sales;
Select * from menu;
Select * from members;

-- 1. What is the total amount each customer spent at the restaurant?
Select s.Customer_id, sum(m.price)
from sales s left join menu m
on s.product_id = m.product_id
group by s.customer_id;

-- 2. How many days has each customer visited the restaurant?
Select Customer_id, count( distinct order_date) as no_of_day_visited
from sales group by customer_id;

-- 3. What was the first item from the menu purchased by each customer?
SELECT distinct t.customer_id, t.first_date, m.product_name
FROM
(
    SELECT s.customer_id, MIN(s.order_date) AS first_date
    FROM sales s
    GROUP BY s.customer_id
) t
JOIN sales s
    ON t.customer_id = s.customer_id
    AND t.first_date = s.order_date
JOIN menu m
on s.product_id = m.product_id;    

-- why i cant use distinct with m.product_name why on whole select, Remove duplicate combinations of customer + date + product. and get
-- unique combinations of ALL the columns I'm selecting.

-- or

select * from 
(
select customer_id, product_id, order_date, dense_rank() over(partition by customer_id order by order_date asc) as d
from sales
)as a 
where d =1;

-- 4. What is the most purchased item on the menu and how many times was it purchased by all customers?
Select m.product_name, count(s.product_id) as count_of_purchased
from menu m left join sales s 
on m.product_id = s.product_id
group by m.product_name
order by count_of_purchased desc
limit 1;

-- 5. Which item was the most popular for each customer?
select s.customer_id, m.product_name, count(s.product_id)
From sales s join menu m 
on s.product_id = m.product_id
group by s.customer_id, m.product_name;

SELECT a.customer_id,
       a.product_name
FROM (
    SELECT s.customer_id,
           m.product_name,
           COUNT(s.product_id) AS c
    FROM sales s
    JOIN menu m
        ON s.product_id = m.product_id
    GROUP BY s.customer_id, m.product_name
) AS a
JOIN (
    SELECT customer_id,
           MAX(c) AS max_count
    FROM (
        SELECT s.customer_id,
               m.product_name,
               COUNT(s.product_id) AS c
        FROM sales s
        JOIN menu m
            ON s.product_id = m.product_id
        GROUP BY s.customer_id, m.product_name
    ) AS x
    GROUP BY customer_id
) AS b
ON a.customer_id = b.customer_id
AND a.c = b.max_count
ORDER BY a.customer_id;

-- or
-- 
select customer_id,
count(case 
when product_id =1 then 1 end) as 'p1',
count(case 
when product_id =2 then 1 end) as 'p2',
count(case 
when product_id =3 then 1 end) as 'p3'
from sales
group by customer_id;




-- 6. Which item was purchased first by the customer after they became a member?
select b.customer_id, b.product_name, b.order_date
from(
select * , dense_rank() over(partition by customer_id order by order_date asc) as r 
from(
select s.customer_id, s.product_id, s.order_date, mm.product_name
from sales as s inner join members as m
on s.customer_id = m.customer_id and s.order_date>= m.join_date
join menu mm on 
s.product_id = mm.product_id
) as a
)as b
where r = 1
; 

-- 7. Which item was purchased just before the customer became a member?
with p_sales as (
select * , dense_rank() over(partition by customer_id order by order_date desc) as r 
from(
select s.customer_id, s.product_id, s.order_date, mm.product_name, m.join_date
from sales as s inner join members as m
on s.customer_id = m.customer_id and s.order_date<m.join_date
join menu mm on 
s.product_id = mm.product_id
) as a
) 
select customer_id, order_date, product_name, join_date
 from p_sales
where r =1;

-- 8. What is the total items and amount spent for each member before they became a member?
Select s.customer_id, count(s.product_id) as total_item, sum(me.price) as total_amount 
from 
sales s join members m 
on s.customer_id =  m.customer_id
and s.order_date < m.join_date
join menu as me
on s.product_id = me.product_id
group by s.customer_id 
order by s.customer_id; 

-- 9.  If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?
select s.customer_id, s.product_id, m.product_name, m.price
from sales s join menu m 
on s.product_id = m.product_id; 

-- for product 1 and 2
select s.customer_id,sum(m.price)*10 as price
from sales s join menu m 
on s.product_id = m.product_id
where s.product_id <> 1
group by s.customer_id;

-- for product 3 only 
select s.customer_id,sum(m.price)*20 as price
from sales s join menu m 
on s.product_id = m.product_id
where s.product_id = 1
group by s.customer_id;

-- combing both 

select customer_id, sum(price) as total_points 
from(
select s.customer_id,sum(m.price)*10 as price
from sales s join menu m 
on s.product_id = m.product_id
where s.product_id <> 1
group by s.customer_id

union all 

select s.customer_id,sum(m.price)*20 as price
from sales s join menu m 
on s.product_id = m.product_id
where s.product_id = 1
group by s.customer_id
) as a
group by customer_id;

-- ALTERNATIVELY MORE EFFICTIVE WAY 
Select s.customer_id, sum( case when m.product_name = 'sushi' then m.price * 20 else m.price *10 end ) as total
from sales s join menu m 
on s.product_id = m.product_id
group by s.customer_id; 

-- 10. In the first week after a customer joins the program (including their join date) they earn 2x points on all items, 
-- not just sushi - how many points do customer A and B have at the end of January?

-- after memebership joining
with sample as(select s.customer_id, s.order_date, mem.join_date, m.price, m.product_name
from
sales s join members mem on s.customer_id = mem.customer_id and s.order_date >= mem.join_date
join menu m on s.product_id = m.product_id)

select customer_id, sum(points) from (
select customer_id, sum(price)*20 as points
from sample
where order_date between join_date and join_date + interval 6 day 
-- with between it inculde both starting and ending date  if i use 7 day it count 8 dates so that why i use 6 day 
group by customer_id
union all
select customer_id, sum(case when product_name ='sushi' then price*20 else price * 10 end) as points
from sample
where order_date between join_date + interval 7 day and '2021-01-31' 
-- with between it inculde both starting and ending date  if i use 7 day it count 8 dates so that why i use 6 day 
group by customer_id) as a
group by customer_id;


-- Bonus Questions
Select s.customer_id, s.order_date, m.product_name, m.price, 
case when s.customer_id = mem.customer_id and s.order_date >= mem.join_date then 'Y' else 'N' end  as 'member'
from 
sales s left join members mem on s.customer_id = mem.customer_id 
join  menu m on s.product_id = m.product_id; 


with cte_1 as(Select s.customer_id, s.order_date, m.product_name, m.price, 
case when s.customer_id = mem.customer_id and s.order_date >= mem.join_date then 'Y' else 'N' end  as 'member' 
from 
sales s left join members mem on s.customer_id = mem.customer_id 
join  menu m on s.product_id = m.product_id),
cte_2 as (Select customer_id, order_date, product_name, price, member as m from cte_1)
Select * from cte_2
where m <> 'N'

