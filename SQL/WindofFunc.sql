USE PRACTICE;

SELECT * FROM ipl_data;

SELECT
    CONCAT(
        'MATCH',
        '-',
        CAST(ROW_NUMBER() OVER () AS CHAR)
    ),
    SUM(batsman_run) AS RUNS,
    SUM(SUM(batsman_run)) OVER (
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS CUMULATIVE_SUM,
    ROUND(
        AVG(SUM(batsman_run)) OVER (
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS CUMULATIVE_AVG,
    ROUND(
        AVG(SUM(batsman_run)) OVER (
            ROWS BETWEEN 9 PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS RUNNING_AVG
FROM ipl_data
WHERE
    batter = 'V Kohli'
GROUP BY
    ID;

SELECT batter, SUM(batsman_run), ROUND(
        (
            SUM(batsman_run) / SUM(SUM(batsman_run)) OVER ()
        ) * 100, 2
    ) AS "TOTAL%FOR_TEAM"
FROM ipl_data
WHERE
    `BattingTeam` = 'Mumbai Indians'
GROUP BY
    batter

-- PERCENTILES , DECILES , QUARTILES
SELECT *
FROM (
        SELECT *, PERCENT_RANK() OVER (
                ORDER BY MARKS
            ) AS percentile_rank
        FROM marks
    ) TEMP
WHERE
    TEMP.PERCENTILE_RANK <= 0.5
ORDER BY TEMP.PERCENTILE_RANK DESC
LIMIT 1;

-- CUME_DIST
SELECT *, CUME_DIST() OVER ( ORDER BY MARKS ) FROM marks;

-- HIGHEST MARKS  using FIRST_VALUE()

SELECT *, FIRST_VALUE(NAME) OVER ( ORDER BY MARKS DESC ) FROM MARKS;

-- LOWES USING LAST_VALUE

-- NTH VALUE

-- FIND SECOND HIGEST MARKS IN EACH DEPARTMENT
SELECT *
FROM (
        SELECT *, NTH_VALUE(MARKS, 2) OVER (
                PARTITION BY
                    BRANCH
                ORDER BY
                    MARKS DESC ROWS BETWEEN UNBOUNDED PRECEDING
                    AND UNBOUNDED FOLLOWING
            ) SEC_HIGHEST_MARKS
        FROM MARKS
    ) TEMP
WHERE
    TEMP.MARKS = TEMP.SEC_HIGHEST_MARKS;

-- TOP 10 BATSMEN USING ROW_NUMBER()
WITH
    TEMP AS (
        SELECT
            BATTER,
            SUM(BATSMAN_RUN) AS TOTAL_RUNS,
            ROW_NUMBER() OVER (
                ORDER BY SUM(BATSMAN_RUN) DESC
            ) AS RANKING
        FROM IPL_DATA
        GROUP BY
            BATTER
    )
SELECT *
FROM TEMP
WHERE
    RANKING <= 10;

-- IMP
-- BATSMAN HAVING SAME NUMBER OF RUNS IN RECORD
WITH
    TEMP AS (
        SELECT
            BATTER,
            SUM(BATSMAN_RUN) AS TOTAL_RUNS,
            COUNT(*) OVER (
                PARTITION BY
                    SUM(BATSMAN_RUN)
            ) AS TIE_COUNT
        FROM IPL_DATA
        GROUP BY
            BATTER
    )
SELECT BATTER, TOTAL_RUNS, TIE_COUNT
FROM TEMP
WHERE
    TIE_COUNT > 1
ORDER BY TOTAL_RUNS DESC;