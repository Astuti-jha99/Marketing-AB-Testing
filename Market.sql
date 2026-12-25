 
-- Q1. Find the total number of rows, missing values, and duplicate user IDs.
SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN user_id IS NULL THEN 1 ELSE 0 END) +
    SUM(CASE WHEN test_group IS NULL THEN 1 ELSE 0 END) +
    SUM(CASE WHEN converted IS NULL THEN 1 ELSE 0 END) +
    SUM(CASE WHEN total_ads IS NULL THEN 1 ELSE 0 END) +
    SUM(CASE WHEN most_ads_day IS NULL THEN 1 ELSE 0 END) +
    SUM(CASE WHEN most_ads_hour IS NULL THEN 1 ELSE 0 END)
    AS missing_values,

    COUNT(*) - COUNT(DISTINCT user_id) AS duplicate_user_ids

FROM marketing_AB;

-- Q2. Find the number of users and their percentage in each test group.
SELECT
    test_group,
    COUNT(*) AS total_users,

    COUNT(*) * 100.0 /
    (SELECT COUNT(*) FROM marketing_AB) AS user_percentage

FROM marketing_AB

GROUP BY test_group;

-- Q3. Calculate the total conversions and conversion rate for each test group.
SELECT
    test_group,

    COUNT(*) AS total_users,

    SUM(CAST(converted AS INT)) AS conversions,

    AVG(CAST(converted AS FLOAT)) * 100 AS conversion_rate

FROM marketing_AB

GROUP BY test_group;

-- Q4. Calculate the conversion rate lift in percentage points and relative lift percentage.
SELECT

    (
        AVG(CASE WHEN test_group = 'ad'
        THEN CAST(converted AS FLOAT) END)

        -

        AVG(CASE WHEN test_group = 'psa'
        THEN CAST(converted AS FLOAT) END)
    ) * 100 AS lift_pp,

    (
        AVG(CASE WHEN test_group = 'ad'
        THEN CAST(converted AS FLOAT) END)

        -

        AVG(CASE WHEN test_group = 'psa'
        THEN CAST(converted AS FLOAT) END)
    )

    /

    AVG(CASE WHEN test_group = 'psa'
    THEN CAST(converted AS FLOAT) END) * 100 AS relative_lift

FROM marketing_AB;

-- Q5. Calculate the Ad conversion rate, PSA conversion rate, and lift for each day of the week.
SELECT
    most_ads_day,

    AVG(CASE WHEN test_group = 'ad'
    THEN CAST(converted AS FLOAT) END) * 100 AS ad_rate,

    AVG(CASE WHEN test_group = 'psa'
    THEN CAST(converted AS FLOAT) END) * 100 AS psa_rate,

    (
        AVG(CASE WHEN test_group = 'ad'
        THEN CAST(converted AS FLOAT) END)

        -

        AVG(CASE WHEN test_group = 'psa'
        THEN CAST(converted AS FLOAT) END)
    ) * 100 AS lift

FROM marketing_AB

GROUP BY most_ads_day

ORDER BY
    CASE most_ads_day
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END;

-- Q6. Divide users into four time bands and calculate the conversion rate lift for each band.
SELECT

    CASE
        WHEN most_ads_hour BETWEEN 0 AND 5 THEN 'Night'
        WHEN most_ads_hour BETWEEN 6 AND 11 THEN 'Morning'
        WHEN most_ads_hour BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS time_band,

    AVG(CASE WHEN test_group = 'ad'
    THEN CAST(converted AS FLOAT) END) * 100 AS ad_rate,

    AVG(CASE WHEN test_group = 'psa'
    THEN CAST(converted AS FLOAT) END) * 100 AS psa_rate,

    (
        AVG(CASE WHEN test_group = 'ad'
        THEN CAST(converted AS FLOAT) END)

        -

        AVG(CASE WHEN test_group = 'psa'
        THEN CAST(converted AS FLOAT) END)
    ) * 100 AS lift

FROM marketing_AB

GROUP BY
    CASE
        WHEN most_ads_hour BETWEEN 0 AND 5 THEN 'Night'
        WHEN most_ads_hour BETWEEN 6 AND 11 THEN 'Morning'
        WHEN most_ads_hour BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END

ORDER BY MIN(most_ads_hour);

-- Q7. Divide total ads into four bands and calculate conversion rates, lift, and impression share.
--     Ad Bands:
--     - 1–20
--     - 21–50
--     - 51–100
--     - 101+
SELECT

    CASE
        WHEN total_ads BETWEEN 1 AND 20 THEN '1-20'
        WHEN total_ads BETWEEN 21 AND 50 THEN '21-50'
        WHEN total_ads BETWEEN 51 AND 100 THEN '51-100'
        ELSE '101+'
    END AS ad_band,

    AVG(CASE WHEN test_group = 'ad'
    THEN CAST(converted AS FLOAT) END) * 100 AS ad_rate,

    AVG(CASE WHEN test_group = 'psa'
    THEN CAST(converted AS FLOAT) END) * 100 AS psa_rate,

    (
        AVG(CASE WHEN test_group = 'ad'
        THEN CAST(converted AS FLOAT) END)

        -

        AVG(CASE WHEN test_group = 'psa'
        THEN CAST(converted AS FLOAT) END)
    ) * 100 AS lift,

    SUM(CASE WHEN test_group = 'ad'
    THEN total_ads ELSE 0 END) * 100.0

    /

    (SELECT SUM(total_ads)
     FROM marketing_AB
     WHERE test_group = 'ad') AS impression_share

FROM marketing_AB

GROUP BY
    CASE
        WHEN total_ads BETWEEN 1 AND 20 THEN '1-20'
        WHEN total_ads BETWEEN 21 AND 50 THEN '21-50'
        WHEN total_ads BETWEEN 51 AND 100 THEN '51-100'
        ELSE '101+'
    END

ORDER BY MIN(total_ads);

-- Q8. What percentage of total Ad impressions comes from the top 10% of users based on total ads viewed?
SELECT

    SUM(CASE
        WHEN ad_rank = 1 THEN total_ads
        ELSE 0
    END) * 100.0

    /

    SUM(total_ads) AS impression_share

FROM
(
    SELECT
        total_ads,

        NTILE(10) OVER (
            ORDER BY total_ads DESC
        ) AS ad_rank

    FROM marketing_AB

    WHERE test_group = 'ad'

) AS ranked_users;

-- Q9. Calculate the break-even value per incremental conversion using a variable CPM of $5.
DECLARE @cpm FLOAT = 5;

SELECT

    (SUM(total_ads) / 1000.0) * @cpm

    /

    NULLIF(
        SUM(CAST(converted AS INT))

        -

        COUNT(*) *

        (
            SELECT AVG(CAST(converted AS FLOAT))
            FROM marketing_AB
            WHERE test_group = 'psa'
        ),

        0
    ) AS break_even_value

FROM marketing_AB

WHERE test_group = 'ad';