create database	G_motors ;

select * from dim_date;
select count(*) from dim_date;

select * from electric_vehicle_sales_by_makers;
select count(*) from electric_vehicle_sales_by_makers;

select * from electric_vehicle_sales_by_state;
select count(*) from electric_vehicle_sales_by_state;

# List all unique states
SELECT DISTINCT state FROM electric_vehicle_sales_by_state;

# List all unique makers
SELECT DISTINCT maker FROM electric_vehicle_sales_by_makers;

# How many fiscal years are in the dataset?
SELECT DISTINCT fiscal_year 
FROM dim_date ;

# Total EVs sold (2022–2024)
SELECT 
  SUM(electric_vehicles_sold) AS total_ev_sold 
FROM electric_vehicle_sales_by_state 
WHERE year BETWEEN 2022 AND 2024;

#  Vehicle type with the highest sales
SELECT 
  vehicle_category, 
  SUM(electric_vehicles_sold) AS total_sales
FROM electric_vehicle_sales_by_state
GROUP BY vehicle_category
ORDER BY total_sales DESC
LIMIT 1;

# State with highest total EV sales
SELECT 
  state, 
  SUM(electric_vehicles_sold) AS total_ev_sold
FROM electric_vehicle_sales_by_state
GROUP BY state
ORDER BY total_ev_sold DESC
LIMIT 1;

# Month with highest total EV sales
SELECT 
  MONTHNAME(`date`) AS month, 
  SUM(electric_vehicles_sold) AS total_sales
FROM electric_vehicle_sales_by_state
WHERE `date` BETWEEN '2022-01-01' AND '2024-12-31'
GROUP BY month
ORDER BY total_sales DESC
LIMIT 1;

# total count of 2 and 4 wheelers
select count(*) from electric_vehicle_sales_by_state where vehicle_category = '2-wheelers' ;
select count(*) from electric_vehicle_sales_by_state where vehicle_category = '4-wheelers' ;

# Total EV sales by state
SELECT state, SUM(total_vehicles_sold) AS ev_sales
FROM electric_vehicle_sales_by_state
GROUP BY state
ORDER BY ev_sales DESC;

# percentage of all vehicles sold 
SELECT ROUND(SUM(electric_vehicles_sold)*100.0 / SUM(total_vehicles_sold), 2) AS percentage_rate
FROM electric_vehicle_sales_by_state;

# data cleaning
alter table dim_date
change `ï»¿date` `date` text;
alter table electric_vehicle_sales_by_makers
change `ï»¿date` `date` text;
alter table electric_vehicle_sales_by_state
change `ï»¿date` `date` text;

select * from dim_date ;
describe dim_date ;

select  str_to_date('01-Apr-21', "%d-%b-%y") ;

update dim_date set `date` = str_to_date(`date`, "%d-%b-%y") ;
SHOW COLUMNS FROM dim_date LIKE 'date';
set sql_safe_updates = 0;
ALTER TABLE dim_date MODIFY COLUMN `date` DATE; 

update electric_vehicle_sales_by_makers set `date` = str_to_date(`date`, "%d-%b-%y") ;
ALTER TABLE electric_vehicle_sales_by_makers MODIFY COLUMN `date` DATE;

update electric_vehicle_sales_by_state set `date` = str_to_date(`date`, "%d-%b-%y") ;
ALTER TABLE electric_vehicle_sales_by_state MODIFY COLUMN `date` DATE;

ALTER TABLE electric_vehicle_sales_by_state ADD COLUMN year INT;
UPDATE electric_vehicle_sales_by_state SET year = YEAR(`date`);

# percentage of all vehicles sold as per yr
SELECT year, ROUND(SUM(electric_vehicles_sold)*100.0 / SUM(total_vehicles_sold), 2) AS penetration_rate
FROM electric_vehicle_sales_by_state
GROUP BY year
ORDER BY year;

# Top 5 states by 2-wheeler EV sales in 2024
SELECT state, SUM(electric_vehicles_sold) AS total_2w_sales
FROM electric_vehicle_sales_by_state
WHERE vehicle_category = '2-Wheelers' AND year = 2024
GROUP BY state
ORDER BY total_2w_sales DESC
LIMIT 5;

# Top 5 states by 4-wheeler EV sales in 2024
SELECT state, SUM(electric_vehicles_sold) AS total_4w_sales
FROM electric_vehicle_sales_by_state
WHERE vehicle_category = '4-Wheelers' AND year = 2024
GROUP BY state
ORDER BY total_4w_sales DESC
LIMIT 5;

# total sales by each maker 
SELECT maker, SUM(electric_vehicles_sold) AS total_sales
FROM electric_vehicle_sales_by_makers
GROUP BY maker
ORDER BY total_sales DESC;

# add year colm
ALTER TABLE electric_vehicle_sales_by_makers ADD COLUMN year INT;
ALTER TABLE electric_vehicle_sales_by_makers ADD COLUMN month INT;
UPDATE electric_vehicle_sales_by_makers set year = YEAR(`date`);
UPDATE electric_vehicle_sales_by_makers set month = month(`date`);

# Sales by year
SELECT year, SUM(electric_vehicles_sold) AS total_sales
FROM electric_vehicle_sales_by_makers
GROUP BY year
ORDER BY year;

# How many records per fiscal year
SELECT fiscal_year, COUNT(*) 
FROM dim_date
GROUP BY fiscal_year
ORDER BY fiscal_year;

# Top 3 and Bottom 3 Makers by 2-Wheeler Sales (FY 2023 and 2024)
SELECT fiscal_year, maker, SUM(electric_vehicles_sold) AS total_sales
FROM electric_vehicle_sales_by_makers
JOIN dim_date on electric_vehicle_sales_by_makers.date=dim_date.date
WHERE vehicle_category = '2-Wheelers' AND fiscal_year IN (2023, 2024)
GROUP BY fiscal_year, maker
ORDER BY fiscal_year, total_sales DESC;

SELECT  maker, SUM(electric_vehicles_sold) AS total_sales
FROM electric_vehicle_sales_by_makers
JOIN dim_date on electric_vehicle_sales_by_makers.date=dim_date.date
WHERE vehicle_category = '2-Wheelers' AND fiscal_year IN (2023, 2024)
GROUP BY  maker
ORDER BY  total_sales DESC limit 3;

SELECT  maker, SUM(electric_vehicles_sold) AS total_sales
FROM electric_vehicle_sales_by_makers
JOIN dim_date on electric_vehicle_sales_by_makers.date=dim_date.date
WHERE vehicle_category = '2-Wheelers' AND fiscal_year IN (2023, 2024)
GROUP BY  maker
ORDER BY  total_sales limit 3;

# Overall percentage  Rate in India for 2022 , 2023 and 2024
SELECT dim_date.fiscal_year,
       SUM(electric_vehicle_sales_by_state.electric_vehicles_sold) / SUM(electric_vehicle_sales_by_state.total_vehicles_sold) * 100 
       AS percentage_rate
FROM electric_vehicle_sales_by_state 
JOIN dim_date on electric_vehicle_sales_by_state.date = dim_date.date
WHERE dim_date.fiscal_year IN (2022,2023,2024)
GROUP BY dim_date.fiscal_year;

# Top 5 States by percentage Rate for 2W and 4W in FY 2024
SELECT dim_date.fiscal_year, electric_vehicle_sales_by_state.state, electric_vehicle_sales_by_state.vehicle_category,
       SUM(electric_vehicle_sales_by_state.electric_vehicles_sold) / SUM(electric_vehicle_sales_by_state.total_vehicles_sold) * 100 
       AS percentage_rate
FROM electric_vehicle_sales_by_state
JOIN dim_date  ON electric_vehicle_sales_by_state.date = dim_date.date
WHERE dim_date.fiscal_year = 2024
GROUP BY dim_date.fiscal_year, electric_vehicle_sales_by_state.state, electric_vehicle_sales_by_state.vehicle_category
ORDER BY percentage_rate DESC
LIMIT 5;

# Top 5 States by EVs Sold in 2023 
SELECT state, SUM(electric_vehicles_sold) AS total_evs
FROM electric_vehicle_sales_by_state s
JOIN dim_date d ON s.date = d.date
WHERE fiscal_year = 2023
GROUP BY state
ORDER BY total_evs DESC
LIMIT 5;


# Top 5 EV Makers (All Time)
SELECT maker, SUM(electric_vehicles_sold) AS total_sold
FROM electric_vehicle_sales_by_makers where vehicle_category = '4-Wheelers'
GROUP BY maker
ORDER BY total_sold DESC
LIMIT 5;

# Number of 4-Wheeler Makers in India
SELECT * FROM electric_vehicle_sales_by_makers
WHERE vehicle_category = '4-Wheelers';

SELECT COUNT(DISTINCT maker) AS makers_4w
FROM electric_vehicle_sales_by_makers
WHERE vehicle_category = '4-Wheelers';

# Number of 2-Wheeler Makers in India
SELECT * FROM electric_vehicle_sales_by_makers
WHERE vehicle_category = '2-Wheelers';

SELECT COUNT(DISTINCT maker) AS makers_2w
FROM electric_vehicle_sales_by_makers
WHERE vehicle_category = '2-Wheelers';

# Compare Maharashtra vs Tamil Nadu (2024)
SELECT state,
       SUM(electric_vehicles_sold) AS total_ev
FROM electric_vehicle_sales_by_state s
JOIN dim_date d ON s.date = d.date
WHERE fiscal_year = 2024 AND state IN ('Maharashtra', 'Tamil Nadu')
GROUP BY state;

# Which states have shown consistent sales across all 3 years?
SELECT ev.state,
    COUNT(DISTINCT d.fiscal_year) AS active_years
FROM electric_vehicle_sales_by_state ev JOIN 
    dim_date d ON ev.date = d.date
GROUP BY  ev.state
HAVING active_years = 3;

# States with Negative Penetration from 2022 to 2024
SELECT ev.state, d.fiscal_year,
         SUM(ev.electric_vehicles_sold) / SUM(ev.total_vehicles_sold) * 100 AS penetration
  FROM electric_vehicle_sales_by_state ev
  JOIN dim_date d ON ev.date = d.date
  WHERE d.fiscal_year IN (2022, 2024)
  GROUP BY ev.state, d.fiscal_year;
  
WITH penetration_by_year AS (
  SELECT ev.state, d.fiscal_year,
         SUM(ev.electric_vehicles_sold) / SUM(ev.total_vehicles_sold) * 100 AS penetration
  FROM electric_vehicle_sales_by_state ev
  JOIN dim_date d ON ev.date = d.date
  WHERE d.fiscal_year IN (2022, 2024)
  GROUP BY ev.state, d.fiscal_year
)
SELECT a.state
FROM penetration_by_year a
JOIN penetration_by_year b ON a.state = b.state AND a.fiscal_year = 2022 AND b.fiscal_year = 2024
WHERE b.penetration < a.penetration;

# Ratio of 2-Wheeler to 4-Wheeler Makers
SELECT COUNT(DISTINCT maker) FROM electric_vehicle_sales_by_makers WHERE vehicle_category = '2-Wheelers' ;
SELECT COUNT(DISTINCT maker) FROM electric_vehicle_sales_by_makers WHERE vehicle_category = '4-Wheelers' ;

# Top 5 EV Manufacturers in India
SELECT m.maker, SUM(m.electric_vehicles_sold) AS total_sales
FROM electric_vehicle_sales_by_makers m
GROUP BY m.maker ORDER BY total_sales DESC
LIMIT 5;

# What is the average monthly EV sales over the years?
SELECT d.fiscal_year,ROUND(SUM(s.total_vehicles_sold)/12, 2) AS avg_monthly_sales
FROM electric_vehicle_sales_by_state s
JOIN dim_date d ON s.date = d.date
GROUP BY d.fiscal_year
ORDER BY d.fiscal_year;

# What is the CAGR (Compound Annual Growth Rate) of the total EV market?
SELECT ROUND((POW(SUM(CASE WHEN d.fiscal_year = 2024 THEN s.total_vehicles_sold ELSE 0 END) / 
	   SUM(CASE WHEN d.fiscal_year = 2022 THEN s.total_vehicles_sold ELSE 0 END), 1.0 / 2) - 1) * 100, 2) AS cagr_percent
FROM electric_vehicle_sales_by_state s JOIN dim_date d ON s.date = d.date;

select * from electric_vehicle_sales_by_makers where maker = 'ola electric' and vehicle_category = '4-Wheelers';
































