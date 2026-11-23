-- запрос считает общее количество строк (покупателей) в таблице customers

select 
count(customer_id) as customers_count
from customers;
