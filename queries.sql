
-- Первый отчет - количество покупателей в разных возрастных группах: 16-25, 26-40 и 40+. 
-- Группируем покупателей по возрастным категориям и считаем количество в каждой. 
-- Результат сортируется по возрастной группе по возрастанию. (GROUP BY age_category ORDER BY age_category)

SELECT
    CASE
        WHEN age BETWEEN 16 AND 25 THEN '16-25'
        WHEN age BETWEEN 26 AND 40 THEN '26-40'
        ELSE '40+'
    END AS age_category,
    COUNT(*) AS age_count
FROM customers
GROUP BY age_category
ORDER BY age_category;

-- Во втором отчете предоставьте данные по количеству уникальных покупателей и выручке, которую они принесли. 
-- Для каждого месяца (в формате ГОД-МЕСЯЦ) считаем: количество уникальных покупателей (DISTINCT customer_id); общую выручку (SUM(quantity * price))
-- Округляем выручку до 2 знаков после запятой.
-- Результат сортируется по месяцу по возрастанию.

SELECT
    TO_CHAR(s.sale_date, 'YYYY-MM') AS selling_month,
    COUNT(DISTINCT s.customer_id)   AS total_customers,
    ROUND(SUM(s.quantity * p.price), 2) AS income
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY selling_month
ORDER BY selling_month;


-- Третий отчет следует составить о покупателях, первая покупка которых была в ходе проведения акций (акционные товары отпускали со стоимостью равной 0).
-- Находим для каждого покупателя его самую раннюю дату покупки.
-- Затем проверяем, была ли эта первая покупка совершена с товаром ценой 0.
-- Выводим имя покупателя, дату покупки и имя продавца.
-- Результат сортируется по customer_id.

SELECT
    c.first_name || ' ' || c.last_name                          AS customer,
    first_sale.sale_date                                        AS sale_date,
    e.first_name || ' ' || e.last_name                          AS seller
FROM customers c
JOIN (
    SELECT
        customer_id,
        MIN(sale_date) AS sale_date
    FROM sales
    GROUP BY customer_id
) first_sale ON c.customer_id = first_sale.customer_id
JOIN sales s
    ON  s.customer_id  = first_sale.customer_id
    AND s.sale_date    = first_sale.sale_date
JOIN products p ON s.product_id = p.product_id
JOIN employees e ON s.sales_person_id = e.employee_id
WHERE p.price = 0
ORDER BY c.customer_id;



