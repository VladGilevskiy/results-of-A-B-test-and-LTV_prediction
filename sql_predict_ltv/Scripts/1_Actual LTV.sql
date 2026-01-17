-- так як всюди підписка лише тижнева на суму : 2.99, то я просто враховую, що 1 юзер приносить за тиждень: 2.99 $
with cohort_sizes as  (
	-- унікальні юзери щотижня
	select cohort_week,
		count(distinct user_id) as users_count
	from ltv_view 
	group by cohort_week
), weekly_revenue as (
	-- дохід за кожен тиждень життя (lifetime_weeks) для кожної когорти
    SELECT 
        cohort_week,
        lifetime_weeks,
        COUNT(distinct user_id) * 2.49 as transactions 
    FROM ltv_data
    GROUP BY 1, 2
    order by cohort_week, lifetime_weeks
)
SELECT 
    wr.cohort_week,
    wr.lifetime_weeks,
    -- Накопичувальна сума транзакцій / кількість юзерів = Actual LTV
    SUM(wr.transactions) OVER (PARTITION BY wr.cohort_week ORDER BY wr.lifetime_weeks) * 1.0 / cs.users_count as cumulative_ltv
FROM weekly_revenue wr
JOIN cohort_sizes cs ON wr.cohort_week = cs.cohort_week
ORDER BY 1, 2;

