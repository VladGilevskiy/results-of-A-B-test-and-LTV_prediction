-- Формула логарифмічного предикту: LTV=a⋅ln(lifetime_weeks+1)+b.
WITH base_ltv AS (
    -- Розрахунок фактичного LTV 
    WITH cohort_sizes AS (
        SELECT cohort_week, COUNT(DISTINCT user_id) AS users_count
        FROM ltv_view 
        GROUP BY cohort_week
    ), weekly_revenue AS (
        SELECT cohort_week, lifetime_weeks, COUNT(DISTINCT user_id) * 2.49 AS transactions 
        FROM ltv_data
        GROUP BY 1, 2
   	)
    SELECT 
        wr.lifetime_weeks,
        SUM(wr.transactions) OVER (PARTITION BY wr.cohort_week ORDER BY wr.lifetime_weeks) * 1.0 / cs.users_count AS cumulative_ltv
    FROM weekly_revenue wr
    JOIN cohort_sizes cs ON wr.cohort_week = cs.cohort_week
),
aggregated_ltv AS (
    SELECT 
        lifetime_weeks,
        AVG(cumulative_ltv) AS avg_actual_ltv
    FROM base_ltv
    GROUP BY lifetime_weeks
),
regression_coeffs AS (
    -- Обчислюємо коефіцієнти моделі на основі наявних фактичних даних
    SELECT 
        regr_slope(avg_actual_ltv, ln(lifetime_weeks + 1)) AS a,
        regr_intercept(avg_actual_ltv, ln(lifetime_weeks + 1)) AS b
    FROM aggregated_ltv
),
weeks_series AS (
    -- Я генерую до 52 тижнів, рахуючи не до кінця 2023 року, а по суті від початку дата сету (це від 2023-03-05 і 51 тиждень після)
    SELECT generate_series(0, 52) AS week_num
)
SELECT 
    ws.week_num AS lifetime_weeks,
    act.avg_actual_ltv,
    -- предикт на основі знайдених коефіцієнтів
    (SELECT a FROM regression_coeffs) * ln(ws.week_num + 1) + (SELECT b FROM regression_coeffs) AS predicted_ltv
FROM weeks_series ws
LEFT JOIN aggregated_ltv act ON ws.week_num = act.lifetime_weeks
ORDER BY ws.week_num;

