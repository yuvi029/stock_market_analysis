CREATE DATABASE portfolio_analytics;

USE portfolio_analytics;
SELECT DATABASE();
CREATE TABLE portfolio_prices (
    Date DATE,
    AMZN DECIMAL(12,2),
    DPZ DECIMAL(12,2),
    BTC DECIMAL(12,2),
    NFLX DECIMAL(12,2)
);
SHOW TABLES;
DESCRIBE portfolio_prices;


SELECT COUNT(*) AS total_records
FROM portfolio_analytics.portfolio_prices;

SELECT *
FROM portfolio_analytics.portfolio_prices
LIMIT 10;


SELECT
    COUNT(*) AS total_rows,
    SUM(Date IS NULL) AS missing_dates,
    SUM(AMZN IS NULL) AS missing_amzn,
    SUM(DPZ IS NULL) AS missing_dpz,
    SUM(BTC IS NULL) AS missing_btc,
    SUM(NFLX IS NULL) AS missing_nflx
FROM portfolio_analytics.portfolio_prices;

SELECT
    MIN(Date) AS start_date,
    MAX(Date) AS end_date
FROM portfolio_analytics.portfolio_prices;


SELECT
    Date,
    AMZN,
    LAG(AMZN) OVER (ORDER BY Date) AS previous_amzn
FROM portfolio_analytics.portfolio_prices
LIMIT 10;



SELECT
    Date,
    AMZN,
    LAG(AMZN) OVER (ORDER BY Date) AS previous_amzn,
    ROUND(
        (
            (AMZN - LAG(AMZN) OVER (ORDER BY Date))
            / LAG(AMZN) OVER (ORDER BY Date)
        ) * 100,
        2
    ) AS AMZN_daily_return
FROM portfolio_analytics.portfolio_prices
ORDER BY Date
LIMIT 10;

## for all four 

SELECT
    Date,

    AMZN,
    ROUND(
        ((AMZN - LAG(AMZN) OVER (ORDER BY Date))
        / LAG(AMZN) OVER (ORDER BY Date)) * 100,
        2
    ) AS AMZN_return,

    DPZ,
    ROUND(
        ((DPZ - LAG(DPZ) OVER (ORDER BY Date))
        / LAG(DPZ) OVER (ORDER BY Date)) * 100,
        2
    ) AS DPZ_return,

    BTC,
    ROUND(
        ((BTC - LAG(BTC) OVER (ORDER BY Date))
        / LAG(BTC) OVER (ORDER BY Date)) * 100,
        2
    ) AS BTC_return,

    NFLX,
    ROUND(
        ((NFLX - LAG(NFLX) OVER (ORDER BY Date))
        / LAG(NFLX) OVER (ORDER BY Date)) * 100,
        2
    ) AS NFLX_return

FROM portfolio_analytics.portfolio_prices
ORDER BY Date
LIMIT 10;


## here we have created view called portfolio_analysis 
## so we dont have to call it again and again


CREATE OR REPLACE VIEW portfolio_analytics.portfolio_analysis AS

SELECT
    Date,

    AMZN,
    ROUND(
        ((AMZN - LAG(AMZN) OVER (ORDER BY Date))
        / LAG(AMZN) OVER (ORDER BY Date)) * 100,
        2
    ) AS AMZN_return,

    DPZ,
    ROUND(
        ((DPZ - LAG(DPZ) OVER (ORDER BY Date))
        / LAG(DPZ) OVER (ORDER BY Date)) * 100,
        2
    ) AS DPZ_return,

    BTC,
    ROUND(
        ((BTC - LAG(BTC) OVER (ORDER BY Date))
        / LAG(BTC) OVER (ORDER BY Date)) * 100,
        2
    ) AS BTC_return,

    NFLX,
    ROUND(
        ((NFLX - LAG(NFLX) OVER (ORDER BY Date))
        / LAG(NFLX) OVER (ORDER BY Date)) * 100,
        2
    ) AS NFLX_return

FROM portfolio_analytics.portfolio_prices;



SELECT *
FROM portfolio_analytics.portfolio_analysis
LIMIT 10;


##PERFORMANCE ANALYSIS
##AVERAGE RETURN
SELECT
    ROUND(AVG(AMZN_return), 4) AS avg_amzn_return,
    ROUND(AVG(DPZ_return), 4) AS avg_dpz_return,
    ROUND(AVG(BTC_return), 4) AS avg_btc_return,
    ROUND(AVG(NFLX_return), 4) AS avg_nflx_return
FROM portfolio_analytics.portfolio_analysis;

##BEST RETURN
SELECT
    MAX(AMZN_return) AS best_amzn_day,
    MAX(DPZ_return) AS best_dpz_day,
    MAX(BTC_return) AS best_btc_day,
    MAX(NFLX_return) AS best_nflx_day
FROM portfolio_analytics.portfolio_analysis;


##WORST RETURN 
SELECT
    MIN(AMZN_return) AS worst_amzn_day,
    MIN(DPZ_return) AS worst_dpz_day,
    MIN(BTC_return) AS worst_btc_day,
    MIN(NFLX_return) AS worst_nflx_day
FROM portfolio_analytics.portfolio_analysis;


##VOLATILITY---> HIGHER DEVIATION-----> GREATER PRICE FLUCTUATION---->HIGHER VOLATILITY
SELECT
    ROUND(STDDEV_SAMP(AMZN_return), 4) AS amzn_volatility,
    ROUND(STDDEV_SAMP(DPZ_return), 4) AS dpz_volatility,
    ROUND(STDDEV_SAMP(BTC_return), 4) AS btc_volatility,
    ROUND(STDDEV_SAMP(NFLX_return), 4) AS nflx_volatility
FROM portfolio_analytics.portfolio_analysis;



## STARTING AND ENDING PRICE
SELECT
    MIN(Date) AS start_date,
    MAX(Date) AS end_date,

    SUBSTRING_INDEX(
        GROUP_CONCAT(AMZN ORDER BY Date),
        ',',
        1
    ) AS starting_amzn,

    SUBSTRING_INDEX(
        GROUP_CONCAT(AMZN ORDER BY Date DESC),
        ',',
        1
    ) AS ending_amzn

FROM portfolio_analytics.portfolio_prices;

#OVERALL PERFO
SELECT
    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN AMZN END)
    ) AS starting_amzn,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN AMZN END)
    ) AS ending_amzn,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN DPZ END)
    ) AS starting_dpz,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN DPZ END)
    ) AS ending_dpz,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN BTC END)
    ) AS starting_btc,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN BTC END)
    ) AS ending_btc,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN NFLX END)
    ) AS starting_nflx,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN NFLX END)
    ) AS ending_nflx

FROM portfolio_analytics.portfolio_prices;


SELECT
    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN AMZN END)
    ) AS starting_amzn,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN AMZN END)
    ) AS ending_amzn,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN DPZ END)
    ) AS starting_dpz,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN DPZ END)
    ) AS ending_dpz,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN BTC END)
    ) AS starting_btc,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN BTC END)
    ) AS ending_btc,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN NFLX END)
    ) AS starting_nflx,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN NFLX END)
    ) AS ending_nflx

FROM portfolio_analytics.portfolio_prices;
SELECT
    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN AMZN END)
    ) AS starting_amzn,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN AMZN END)
    ) AS ending_amzn,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN DPZ END)
    ) AS starting_dpz,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN DPZ END)
    ) AS ending_dpz,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN BTC END)
    ) AS starting_btc,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN BTC END)
    ) AS ending_btc,

    (MAX(CASE WHEN Date = (SELECT MIN(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN NFLX END)
    ) AS starting_nflx,

    (MAX(CASE WHEN Date = (SELECT MAX(Date)
        FROM portfolio_analytics.portfolio_prices)
        THEN NFLX END)
    ) AS ending_nflx

FROM portfolio_analytics.portfolio_prices;


WITH price_summary AS (
    SELECT
        MAX(CASE WHEN Date = (SELECT MIN(Date)
            FROM portfolio_analytics.portfolio_prices)
            THEN AMZN END) AS start_amzn,

        MAX(CASE WHEN Date = (SELECT MAX(Date)
            FROM portfolio_analytics.portfolio_prices)
            THEN AMZN END) AS end_amzn,

        MAX(CASE WHEN Date = (SELECT MIN(Date)
            FROM portfolio_analytics.portfolio_prices)
            THEN DPZ END) AS start_dpz,

        MAX(CASE WHEN Date = (SELECT MAX(Date)
            FROM portfolio_analytics.portfolio_prices)
            THEN DPZ END) AS end_dpz,

        MAX(CASE WHEN Date = (SELECT MIN(Date)
            FROM portfolio_analytics.portfolio_prices)
            THEN BTC END) AS start_btc,

        MAX(CASE WHEN Date = (SELECT MAX(Date)
            FROM portfolio_analytics.portfolio_prices)
            THEN BTC END) AS end_btc,

        MAX(CASE WHEN Date = (SELECT MIN(Date)
            FROM portfolio_analytics.portfolio_prices)
            THEN NFLX END) AS start_nflx,

        MAX(CASE WHEN Date = (SELECT MAX(Date)
            FROM portfolio_analytics.portfolio_prices)
            THEN NFLX END) AS end_nflx

    FROM portfolio_analytics.portfolio_prices
)

SELECT
    ROUND(((end_amzn - start_amzn) / start_amzn) * 100, 2)
        AS AMZN_total_return,

    ROUND(((end_dpz - start_dpz) / start_dpz) * 100, 2)
        AS DPZ_total_return,

    ROUND(((end_btc - start_btc) / start_btc) * 100, 2)
        AS BTC_total_return,

    ROUND(((end_nflx - start_nflx) / start_nflx) * 100, 2)
        AS NFLX_total_return

FROM price_summary;


##BEST DATE OF RETURN
SELECT
    Date,
    BTC,
    BTC_return
FROM portfolio_analytics.portfolio_analysis
WHERE BTC_return = (
    SELECT MAX(BTC_return)
    FROM portfolio_analytics.portfolio_analysis
);


##MOVING AVERAGE 

SELECT
    Date,

    AMZN,
    ROUND(
        AVG(AMZN) OVER (
            ORDER BY Date
            ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        ), 2
    ) AS AMZN_20D_MA,

    DPZ,
    ROUND(
        AVG(DPZ) OVER (
            ORDER BY Date
            ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        ), 2
    ) AS DPZ_20D_MA,

    BTC,
    ROUND(
        AVG(BTC) OVER (
            ORDER BY Date
            ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        ), 2
    ) AS BTC_20D_MA,

    NFLX,
    ROUND(
        AVG(NFLX) OVER (
            ORDER BY Date
            ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        ), 2
    ) AS NFLX_20D_MA

FROM portfolio_analytics.portfolio_prices
ORDER BY Date;



##MONTHLY PERFOMANCE 
SELECT
    YEAR(Date) AS year,
    MONTH(Date) AS month,

    MAX(Date) AS last_trading_date,

    SUBSTRING_INDEX(
        GROUP_CONCAT(AMZN ORDER BY Date DESC),
        ',',
        1
    ) AS month_end_amzn,

    SUBSTRING_INDEX(
        GROUP_CONCAT(DPZ ORDER BY Date DESC),
        ',',
        1
    ) AS month_end_dpz,

    SUBSTRING_INDEX(
        GROUP_CONCAT(BTC ORDER BY Date DESC),
        ',',
        1
    ) AS month_end_btc,

    SUBSTRING_INDEX(
        GROUP_CONCAT(NFLX ORDER BY Date DESC),
        ',',
        1
    ) AS month_end_nflx

FROM portfolio_analytics.portfolio_prices
GROUP BY YEAR(Date), MONTH(Date)
ORDER BY year, month;

##DRAWDOWN --ITS MAXIMUM PERCENTAGE DROP IN ASSETS VALUE FROM HIGH POINT TO LOW POINT
WITH running_peaks AS (
    SELECT
        Date,
        AMZN,
        DPZ,
        BTC,
        NFLX,

        MAX(AMZN) OVER (
            ORDER BY Date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS peak_amzn,

        MAX(DPZ) OVER (
            ORDER BY Date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS peak_dpz,

        MAX(BTC) OVER (
            ORDER BY Date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS peak_btc,

        MAX(NFLX) OVER (
            ORDER BY Date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS peak_nflx

    FROM portfolio_analytics.portfolio_prices
),

drawdowns AS (
    SELECT
        Date,

        ((AMZN - peak_amzn) / peak_amzn) * 100 AS amzn_drawdown,

        ((DPZ - peak_dpz) / peak_dpz) * 100 AS dpz_drawdown,

        ((BTC - peak_btc) / peak_btc) * 100 AS btc_drawdown,

        ((NFLX - peak_nflx) / peak_nflx) * 100 AS nflx_drawdown

    FROM running_peaks
)

SELECT
    ROUND(MIN(amzn_drawdown), 2) AS AMZN_max_drawdown,
    ROUND(MIN(dpz_drawdown), 2) AS DPZ_max_drawdown,
    ROUND(MIN(btc_drawdown), 2) AS BTC_max_drawdown,
    ROUND(MIN(nflx_drawdown), 2) AS NFLX_max_drawdown
FROM drawdowns;