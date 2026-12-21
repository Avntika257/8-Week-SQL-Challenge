
<h1 align="center">🍜 Danny's Diner – SQL Case Study</h1>

<p align="center">
  <b>My SQL Learning Journey | Data Analytics Skill Class</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/SQL-MySQL-blue?style=for-the-badge&logo=mysql&logoColor=white">
  <img src="https://img.shields.io/badge/Level-Beginner%20to%20Intermediate-green?style=for-the-badge">
  <img src="https://img.shields.io/badge/Questions-10-orange?style=for-the-badge">
</p>

---

## 📌 About the Project

I received this case study as a task in my Data Analytics skill class.

The objective was to analyse restaurant sales data and answer 10 business questions using SQL.

**Dataset contains three tables:**
- `sales` – Customer purchase transactions
- `menu` – Product details and prices
- `members` – Customer membership information

My approach was to understand each question, break it into smaller steps, and solve it using my own SQL logic.

---

## 🔍 My Approach & Learning Diary

| No. | Business Question | My Approach |
|:---:|---|---|
| **01** | Total amount spent by each customer | Joined `sales` and `menu` using `product_id` → Used `SUM()` and `GROUP BY` to calculate customer-wise spending. |
| **02** | Number of days each customer visited | Used `COUNT(DISTINCT order_date)` → Counted unique visiting days for each customer. |
| **03** | First item purchased by each customer | Used `MIN()` to find the first order date → Joined back with sales and menu. Also explored `DENSE_RANK()` as an alternative. |
| **04** | Most purchased item overall | Joined menu and sales → Used `COUNT()` → Sorted in descending order and applied `LIMIT 1`. |
| **05** | Most popular item for each customer | Counted customer-wise product purchases → Used subqueries and `MAX()` to identify the most popular item. Also handled ties. |
| **06** | First purchase after becoming a member | Joined sales and members → Filtered orders on or after `join_date` → Used `DENSE_RANK()` to find the first purchase. |
| **07** | Last purchase before becoming a member | Filtered orders before `join_date` → Used `DENSE_RANK()` in descending order to identify the last purchase. |
| **08** | Total items and amount spent before membership | Joined all three tables → Applied `order_date < join_date` → Used `COUNT()` and `SUM()`. |
| **09** | Customer loyalty points | Calculated normal points (10x) and Sushi points (20x) → Explored `UNION ALL` → Simplified using `CASE WHEN`. |
| **10** | Double points during the first membership week | Created a CTE → Used `BETWEEN` and `INTERVAL` to separate the first 7 days from the remaining January dates → Applied the points conditions. |

---

## 💡 Important Learnings & Challenges

<details>
<summary><b>1. Understanding DISTINCT (Question 3)</b></summary>

I initially thought `DISTINCT` could be applied to only one selected column.

**What I learned:**

`DISTINCT` applies to the complete combination of selected columns, not just one column.

</details>

<details>
<summary><b>2. Finding the Most Popular Item (Question 5)</b></summary>

Counting purchases was not enough. I also needed to identify the maximum count for each customer.

**My approach:**

Product-wise count → Find maximum count per customer → Match both results using JOIN.

</details>

<details>
<summary><b>3. Understanding the First 7 Days (Question 10)</b></summary>

I learned that `BETWEEN` includes both the starting and ending dates.

Therefore, I used:

`join_date + INTERVAL 6 DAY`

This covers exactly 7 calendar days, including the joining date.

</details>

<details>
<summary><b>4. Correct Product Identification (Question 9)</b></summary>

The original menu has:

- Curry = Product ID 1
- Ramen = Product ID 2
- Sushi = Product ID 3

Sushi receives double points, so I used `product_id = 3` in my calculation.

</details>

---

## ⭐ Bonus Questions

| Question | My Approach |
|---|---|
| Membership status | Used `LEFT JOIN` and `CASE WHEN` to identify whether a customer was a member on the purchase date (Y/N). |
| Member purchases | Created CTEs to organise the data → Filtered records where membership status was `Y`. |

---

## 🛠️ SQL Skills Practised

<p>
  <img src="https://img.shields.io/badge/Joins-1E90FF?style=flat-square">
  <img src="https://img.shields.io/badge/Aggregations-green?style=flat-square">
  <img src="https://img.shields.io/badge/Subqueries-orange?style=flat-square">
  <img src="https://img.shields.io/badge/CTEs-purple?style=flat-square">
  <img src="https://img.shields.io/badge/Window_Functions-red?style=flat-square">
  <img src="https://img.shields.io/badge/CASE_WHEN-blue?style=flat-square">
</p>

- **Basic SQL:** SELECT, WHERE, DISTINCT, ORDER BY
- **Joins:** INNER JOIN, LEFT JOIN
- **Aggregations:** SUM(), COUNT(), MIN(), MAX()
- **Grouping:** GROUP BY, HAVING
- **Advanced SQL:** Subqueries, CTEs, UNION ALL
- **Conditional Logic:** CASE WHEN
- **Window Functions:** DENSE_RANK()
- **Date Functions:** BETWEEN, INTERVAL

---

## 🎯 My Key Takeaway

This case study helped me understand how to convert business questions into SQL queries.

I also learned that the same problem can have multiple solutions, and choosing a simpler and more efficient approach is an important skill.

<p align="center">
  <b>One Question → One Approach → One Step Closer to Becoming a Data Analyst 🚀</b>
</p>

<p align="center">
  <i>Learning by solving, improving by practising.</i>
</p>
