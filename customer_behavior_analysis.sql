SELECT * FROM customer_db.customer_shopping_behavior;
SELECT Category, SUM(`Purchase Amount (USD)`) AS Total_Revenue
FROM customer_db.customer_shopping_behavior
GROUP BY Category
ORDER BY Total_Revenue DESC;
SELECT `Item Purchased`, COUNT(*) AS Purchase_Count
FROM customer_db.customer_shopping_behavior
GROUP BY `Item Purchased`
ORDER BY Purchase_Count DESC
LIMIT 5;
DESCRIBE customer_db.customer_shopping_behavior;
SET sql_mode = 'ANSI_QUOTES';

-- Q1. Male vs Female Revenue
SELECT `Gender`, SUM(`Purchase Amount (USD)`) AS `revenue`
FROM `customer_db`.`customer_shopping_behavior`
GROUP BY `Gender`;

-- Q2. Discount + Above Avg Spend
SELECT `Customer ID`, `Item Purchased`, `Purchase Amount (USD)`
FROM `customer_db`.`customer_shopping_behavior`
WHERE `Discount Applied` = 'Yes'
  AND `Purchase Amount (USD)` > (
      SELECT AVG(`Purchase Amount (USD)`) 
      FROM `customer_db`.`customer_shopping_behavior`
  )
ORDER BY `Purchase Amount (USD)` DESC;

-- Q3. Top 5 Products by Avg Rating
SELECT `Item Purchased`, ROUND(AVG(`Review Rating`),2) AS `Average_Product_Rating`
FROM `customer_db`.`customer_shopping_behavior`
GROUP BY `Item Purchased`
ORDER BY AVG(`Review Rating`) DESC
LIMIT 5;

-- Q4. Standard vs Express Shipping
SELECT `Shipping Type`, ROUND(AVG(`Purchase Amount (USD)`),2) AS `avg_amount`
FROM `customer_db`.`customer_shopping_behavior`
WHERE `Shipping Type` IN ('Standard','Express')
GROUP BY `Shipping Type`;

-- Q5. Subscribed vs Non-Subscribed
SELECT `Subscription Status`,
       COUNT(`Customer ID`) AS `total_customers`,
       ROUND(AVG(`Purchase Amount (USD)`),2) AS `avg_spend`,
       ROUND(SUM(`Purchase Amount (USD)`),2) AS `total_revenue`
FROM `customer_db`.`customer_shopping_behavior`
GROUP BY `Subscription Status`;

-- Q6. Top 5 Products with highest discount %
SELECT `Item Purchased`,
       ROUND(100.0 * SUM(CASE WHEN `Discount Applied` = 'Yes' THEN 1 ELSE 0 END)/COUNT(*),2) AS `discount_rate`
FROM `customer_db`.`customer_shopping_behavior`
GROUP BY `Item Purchased`
ORDER BY `discount_rate` DESC
LIMIT 5;

-- Q7. New, Returning, Loyal
WITH `customer_type` AS (
SELECT `Customer ID`, `Previous Purchases`,
CASE 
    WHEN `Previous Purchases` = 1 THEN 'New'
    WHEN `Previous Purchases` BETWEEN 2 AND 10 THEN 'Returning'
    ELSE 'Loyal'
    END AS `customer_segment`
FROM `customer_db`.`customer_shopping_behavior`
)
SELECT `customer_segment`, COUNT(*) AS `Number_of_Customers` 
FROM `customer_type` 
GROUP BY `customer_segment`;

-- Q8. Top 3 Products in each Category
WITH `item_counts` AS (
    SELECT `Category`,
           `Item Purchased`,
           COUNT(`Customer ID`) AS `total_orders`,
           ROW_NUMBER() OVER (PARTITION BY `Category` ORDER BY COUNT(`Customer ID`) DESC) AS `item_rank`
    FROM `customer_db`.`customer_shopping_behavior`
    GROUP BY `Category`, `Item Purchased`
)
SELECT `item_rank`, `Category`, `Item Purchased`, `total_orders`
FROM `item_counts`
WHERE `item_rank` <= 3;

-- Q9. Repeat Buyers >5 + Subscription
SELECT `Subscription Status`,
       COUNT(`Customer ID`) AS `repeat_buyers`
FROM `customer_db`.`customer_shopping_behavior`
WHERE `Previous Purchases` > 5
GROUP BY `Subscription Status`;

-- Q10. Revenue by Age Group
SELECT 
    CASE 
        WHEN `Age` < 25 THEN '18-24'
        WHEN `Age` BETWEEN 25 AND 34 THEN '25-34'
        WHEN `Age` BETWEEN 35 AND 44 THEN '35-44'
        WHEN `Age` BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+' 
    END AS `age_group`,
    SUM(`Purchase Amount (USD)`) AS `total_revenue`
FROM `customer_db`.`customer_shopping_behavior`
GROUP BY `age_group`
ORDER BY `total_revenue` DESC;