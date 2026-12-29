/*

=========================================================
Create Database and Schemas

=========================================================

Script Purpose:

This script creates a new database named 'retail_store' after checking if it already exists. 
If the database exists, it is dropped and recreated. Additionally, the script sets up three schemas within 
the database: 'bronze', 'silver', and 'gold'

WARNING:

Running cript will drop the entire 'retail_store' database if it exists.
All data in the database will be permanently deleted. Proceed with caution
and ensure you have proper backups before running this script.
*/

-- Create the 'retail_store' database

CREATE DATABASE IF NOT EXISTS retail_store;

USE retail_store;


-- create Schemas
CREATE SCHEMA bronze;


CREATE SCHEMA silver;

CREATE SCHEMA gold;
