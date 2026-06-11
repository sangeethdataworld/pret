
use role accountadmin;

create warehouse if not exists compute_wh
    warehouse_size = 'XSMALL'
    auto_suspend = 60
    auto_resume = true
    initially_suspended = true;

-- BRONZE = raw landing; ANALYTICS = silver + gold models.
create database if not exists bronze;
create database if not exists analytics;

create schema if not exists bronze.uk_starkis;
create schema if not exists bronze.us_starkis;
show databases like 'BRONZE';
show databases like 'ANALYTICS';
show warehouses like 'COMPUTE_WH';
