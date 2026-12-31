-- Creates the tables and loads the CSVs. Change the folder path for your computer.
CREATE DATABASE dunnhumby;
USE dunnhumby;

CREATE TABLE campaign_desc (
  description VARCHAR(10), campaign INT PRIMARY KEY,
  start_day SMALLINT, end_day SMALLINT);

CREATE TABLE campaign_table (
  description VARCHAR(10), household_key INT, campaign INT);

CREATE TABLE coupon (
  coupon_upc BIGINT, product_id INT, campaign INT);

CREATE TABLE coupon_redempt (
  household_key INT, day SMALLINT, coupon_upc BIGINT, campaign INT);

CREATE TABLE hh_demographic (
  age_desc VARCHAR(10), marital_status_code CHAR(1), income_desc VARCHAR(20),
  homeowner_desc VARCHAR(30), hh_comp_desc VARCHAR(40),
  household_size_desc VARCHAR(10), kid_category_desc VARCHAR(20),
  household_key INT PRIMARY KEY);

CREATE TABLE product (
  product_id INT PRIMARY KEY, manufacturer INT, department VARCHAR(50),
  brand VARCHAR(20), commodity_desc VARCHAR(100),
  sub_commodity_desc VARCHAR(100), curr_size_of_product VARCHAR(30));

CREATE TABLE transaction_data (
  household_key INT, basket_id BIGINT, day SMALLINT, product_id INT,
  quantity INT, sales_value DECIMAL(10,2), store_id INT,
  retail_disc DECIMAL(10,2), trans_time SMALLINT, week_no SMALLINT,
  coupon_disc DECIMAL(10,2), coupon_match_disc DECIMAL(10,2));

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/campaign_desc.csv'
INTO TABLE campaign_desc
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/campaign_table.csv'
INTO TABLE campaign_table
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/coupon.csv'
INTO TABLE coupon
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/coupon_redempt.csv'
INTO TABLE coupon_redempt
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/hh_demographic.csv'
INTO TABLE hh_demographic
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product.csv'
INTO TABLE product
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/transaction_data.csv'
INTO TABLE transaction_data
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;
