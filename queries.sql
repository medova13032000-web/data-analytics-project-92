-- Первый отчет о десятке лучших продавцов
-- Соединяем имя и фамилию (два столбца) с помощью CONCAT
-- Считаем количество сделок через COUNT
-- Округляем выручку вниз до целого
-- Далее соединяем через JOIN, группируем по e.employee_id, e.first_name, e.last_name, сортировка по убыванию и показываем только 10 продавцов

SELECT 
    CONCAT(e.first_name, ' ', e.last_name) AS seller,
    COUNT(s.sales_id) AS operations,
    FLOOR(SUM(p.price * s.quantity)) AS income
FROM sales s
JOIN employees e ON e.employee_id = s.sales_person_id
JOIN products  p ON p.product_id  = s.product_id
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY income DESC
LIMIT 10;


-- Второй отчет содержит информацию о продавцах, чья средняя выручка за сделку меньше средней выручки за сделку по всем продавцам
-- Соединяем имя и фамилию (два столбца) с помощью CONCAT
-- Средняя выручка продавца за одну сделку = AVG(price * quantity) по его сделкам.
-- В HAVING сравниваем её с общей средней выручкой за сделку по ВСЕМ сделкам 
-- Округляем выручку вниз до целого

SELECT 
    CONCAT(e.first_name, ' ', e.last_name) AS seller,
    FLOOR(AVG(p.price * s.quantity)) AS average_income
FROM sales s
JOIN employees e ON e.employee_id = s.sales_person_id
JOIN products  p ON p.product_id  = s.product_id
GROUP BY e.employee_id, e.first_name, e.last_name
HAVING AVG(p.price * s.quantity) < (
    SELECT AVG(p2.price * s2.quantity)
    FROM sales s2
    JOIN products p2 ON p2.product_id = s2.product_id
)
ORDER BY average_income ASC;


-- Третий отчет содержит информацию о выручке по дням недели.     
-- LOWER(TO_CHAR(sale_date,'FMDay')) даёт день недели в нижнем регистре (monday...).
-- EXTRACT(ISODOW FROM sale_date) = порядковый номер дня (1=пн ... 7=вс) 
-- Округляем выручку вниз до целого


SELECT 
    CONCAT(e.first_name, ' ', e.last_name) AS seller,
    LOWER(TO_CHAR(s.sale_date, 'FMDay')) AS day_of_week,
    FLOOR(SUM(p.price * s.quantity)) AS income
FROM sales s
JOIN employees e ON e.employee_id = s.sales_person_id
JOIN products  p ON p.product_id  = s.product_id
GROUP BY e.employee_id, e.first_name, e.last_name,
         LOWER(TO_CHAR(s.sale_date, 'FMDay')),
         EXTRACT(ISODOW FROM s.sale_date)
ORDER BY EXTRACT(ISODOW FROM s.sale_date) ASC, seller ASC;