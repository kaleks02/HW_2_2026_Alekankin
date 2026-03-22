SELECT * FROM customer;

SELECT 
    first_name,
    last_name
FROM customer
WHERE first_name = 'Carolyn';

SELECT 
    CONCAT(first_name, ' ', last_name) AS full_name
FROM customer
WHERE first_name LIKE '%ary%' 
   OR last_name LIKE '%ary%'
ORDER BY full_name;

SELECT 
    amount,
    payment_date
FROM payment
ORDER BY amount DESC
LIMIT 10;

SELECT 
    address
FROM address
WHERE address_id IN (
    SELECT address_id
    FROM store
);

SELECT 
    payment_id,
    payment_date,
    EXTRACT(DAY FROM payment_date) AS day_of_month,
    EXTRACT(MONTH FROM payment_date) AS month,
    EXTRACT(ISODOW FROM payment_date) AS day_of_week
FROM payment;

SELECT 
    customer_id,
    rental_date::DATE AS rental_date,
    staff_id
FROM rental
WHERE rental_date >= '2005-06-01' 
  AND rental_date < '2005-07-01'
ORDER BY rental_date;

SELECT 
    title,
    description,
    length
FROM film
WHERE release_year > 2000
  AND length BETWEEN 60 AND 120
ORDER BY length DESC
LIMIT 20;

SELECT 
    payment_id,
    payment_date::DATE AS payment_date,
    amount
FROM payment
WHERE payment_date >= '2007-04-01' 
  AND payment_date < '2007-05-01'
  AND amount <= 4
ORDER BY amount DESC, payment_date ASC;

SELECT 
    customer_id AS "Идентификатор",
    first_name AS "Имя",
    last_name AS "Фамилия"
FROM customer
WHERE first_name IN ('Jack', 'Bob', 'Sara')
  AND last_name LIKE '%p%'
ORDER BY customer_id ASC;

CREATE TABLE students(
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    age INT NOT NULL,
    birth_date DATE NOT NULL,
    address VARCHAR(200) NOT NULL
);

INSERT INTO students (id, first_name, last_name, age, birth_date, address)
VALUES (51, 'Кирилл', 'Алеканкин', 23, '2002-06-26', 'ул. Мариупольская, д. 7, кв. 100');

SELECT * FROM students;

INSERT INTO students (first_name, last_name, age, birth_date, address) VALUES
('А', 'П', 19, '2006-05-20', 'ул. Садовая, д. 5, кв. 12'),
('Я', 'Т', 21, '2004-08-10', 'пр. Мира, д. 25, кв. 10'),
('У', 'М', 20, '2005-11-30', 'ул. Пушкина, д. 8, кв. 5'),
('Ф', 'Й', 22, '2003-02-18', 'пер. Речной, д. 3, кв. 1123');

SELECT * FROM students;

DELETE FROM students WHERE id = 1;

SELECT * FROM students;

DROP TABLE students;

SELECT * FROM students;

SELECT COUNT(DISTINCT first_name) AS unique_first_names_count
FROM customer;

SELECT 
    amount,
    COUNT(*) AS payment_count,
    SUM(amount) AS total_amount,
    MIN(payment_date) AS first_payment_date,
    MAX(payment_date) AS last_payment_date
FROM payment
GROUP BY amount
ORDER BY payment_count DESC
LIMIT 5;

SELECT 
    store_id,
    COUNT(*) AS inventory_count
FROM inventory
GROUP BY store_id
ORDER BY store_id;

SELECT 
    s.store_id,
    a.address,
    a.district
FROM store s
JOIN address a ON s.address_id = a.address_id;

SELECT 
    first_name || ' ' || last_name AS full_name
FROM customer

UNION ALL

SELECT 
    first_name || ' ' || last_name AS full_name
FROM staff

ORDER BY full_name;

SELECT first_name
FROM customer

EXCEPT

SELECT first_name
FROM staff

ORDER BY first_name;

SELECT 
    r.customer_id,
    r.rental_date::DATE AS rental_date,
    r.staff_id,
    f.title AS film_title
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
WHERE r.rental_date >= '2005-06-01' 
  AND r.rental_date < '2005-07-01'
ORDER BY r.rental_date;

SELECT 
    customer_id,
    COUNT(*) AS payment_count,
    ROUND(AVG(amount), 2) AS avg_payment_amount
FROM payment
GROUP BY customer_id
HAVING COUNT(*) >= 40
ORDER BY payment_count DESC;

SELECT 
    a.actor_id,
    a.first_name || ' ' || a.last_name AS full_name,
    COUNT(fa.film_id) AS film_count
FROM actor a
LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY film_count DESC;

SELECT 
    TO_CHAR(DATE_TRUNC('month', r.rental_date), 'YYYY-MM') AS month,
    ROUND(SUM(p.amount), 1) AS revenue
FROM payment p
JOIN rental r ON p.rental_id = r.rental_id
GROUP BY DATE_TRUNC('month', r.rental_date)
ORDER BY DATE_TRUNC('month', r.rental_date);

SELECT 
    c.name AS genre,
    ROUND(AVG(p.amount), 2) AS avg_payment
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN film f ON fc.film_id = f.film_id
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN payment p ON r.rental_id = p.rental_id
GROUP BY c.category_id, c.name
HAVING COUNT(DISTINCT f.film_id) > 60
ORDER BY avg_payment DESC;

SELECT 
    f.title AS film_title,
    COUNT(r.rental_id) AS rental_count
FROM film f
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
WHERE EXTRACT(DOW FROM r.rental_date) = 6  -- если 0 воскресенье, 6 - суббота
GROUP BY f.film_id, f.title
ORDER BY rental_count DESC, f.title ASC
LIMIT 5;

SELECT 
    amount,
    payment_date::DATE AS payment_date,
    TO_CHAR(payment_date, 'Day') AS weekday
FROM payment
ORDER BY payment_date;

WITH film_categories AS (
    SELECT 
        f.film_id,
        f.title,
        f.length,
        CASE 
            WHEN f.length < 70 THEN 'Короткие'
            WHEN f.length >= 70 AND f.length < 130 THEN 'Средние'
            WHEN f.length >= 130 THEN 'Длинные'
        END AS duration_category
    FROM film f
),
film_rentals AS (
    SELECT 
        f.film_id,
        COUNT(r.rental_id) AS rental_count
    FROM film f
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY f.film_id
)
SELECT 
    fc.duration_category,
    COUNT(DISTINCT fc.film_id) AS film_count,
    SUM(fr.rental_count) AS total_rentals
FROM film_categories fc
JOIN film_rentals fr ON fc.film_id = fr.film_id
GROUP BY fc.duration_category
ORDER BY 
    CASE fc.duration_category
        WHEN 'Короткие' THEN 1
        WHEN 'Средние' THEN 2
        WHEN 'Длинные' THEN 3
    END;


create table weekly_revenue as
select
    extract(year from rental_date) as r_year,
    extract(week from rental_date) as r_week,
    sum(amount) as revenue
from rental r
left join payment p on p.rental_id = r.rental_id
group by 1, 2;

select *
from weekly_revenue
order by 1, 2;

SELECT 
    r_year,
    r_week,
    revenue,
    ROUND(SUM(revenue) OVER (ORDER BY r_year, r_week)::numeric, 0) AS cumulative_revenue
FROM weekly_revenue
ORDER BY r_year, r_week;

SELECT 
    r_year,
    r_week,
    revenue,
    ROUND(SUM(revenue) OVER (ORDER BY r_year, r_week), 0) AS cumulative_revenue,
    ROUND(AVG(revenue) OVER (ORDER BY r_year, r_week 
        ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING), 0) AS moving_avg
FROM weekly_revenue
ORDER BY r_year, r_week;

SELECT 
    r_year,
    r_week,
    revenue,
    ROUND(SUM(revenue) OVER (ORDER BY r_year, r_week), 0) AS cumulative_revenue,
    ROUND(AVG(revenue) OVER (ORDER BY r_year, r_week 
        ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING), 0) AS moving_avg,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY r_year, r_week)) / 
        NULLIF(LAG(revenue) OVER (ORDER BY r_year, r_week), 0) * 100, 
        2
    ) AS revenue_growth_percent
FROM weekly_revenue
ORDER BY r_year, r_week;