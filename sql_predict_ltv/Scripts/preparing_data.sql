
create or replace VIEW ltv_view AS
SELECT
    user_id,
    event_timestamp::date AS event_day,
    first_purchase_time::date AS first_purchase_date,
    cohort_week,
    lifetime_weeks,
    product_id
FROM ltv_data;

SELECT user_id, event_timestamp, COUNT(*)
FROM ltv_data
GROUP BY 1, 2
HAVING COUNT(*) > 1
LIMIT 10;
-- потрібно буде враховувати унікальні значення транзакцій
SELECT user_id, lifetime_weeks, COUNT(*)
FROM ltv_data
GROUP BY 1, 2
HAVING COUNT(*) > 1
LIMIT 10;


SELECT
    user_id,
    event_timestamp::date AS event_day,
    first_purchase_time::date AS first_purchase_date,
    cohort_week,
    lifetime_weeks,
    product_id
FROM ltv_data
order by user_id, event_day desc;

