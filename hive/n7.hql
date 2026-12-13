-- Run on Hive: hive -f n7.hql   (paths /n7/... on HDFS)
CREATE DATABASE IF NOT EXISTS n7; USE n7;

CREATE EXTERNAL TABLE IF NOT EXISTS co2_csv(country STRING, year INT, iso_code STRING, population DOUBLE,
  gdp DOUBLE, co2 DOUBLE, co2_per_capita DOUBLE)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' LOCATION '/n7/raw/co2/';

CREATE EXTERNAL TABLE IF NOT EXISTS energy_csv(country STRING, year INT, iso_code STRING, primary_energy DOUBLE,
  ren_share_energy DOUBLE, ren_share_elec DOUBLE, fossil_share DOUBLE, coal_share DOUBLE, oil_share DOUBLE,
  gas_share DOUBLE, nuclear_share DOUBLE, hydro_share DOUBLE, solar_share DOUBLE, wind_share DOUBLE,
  biofuel_share DOUBLE, other_ren_share DOUBLE)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' LOCATION '/n7/raw/energy/';

CREATE TABLE co2_orc    STORED AS ORC AS SELECT * FROM co2_csv;
CREATE TABLE energy_orc STORED AS ORC AS SELECT * FROM energy_csv;

SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

CREATE EXTERNAL TABLE IF NOT EXISTS joined_dec (country STRING, year INT, iso_code STRING, population DOUBLE,
  gdp DOUBLE, co2 DOUBLE, co2_per_capita DOUBLE, primary_energy DOUBLE, ren_share_energy DOUBLE, ren_share_elec DOUBLE,
  fossil_share DOUBLE, coal_share DOUBLE, oil_share DOUBLE, gas_share DOUBLE, nuclear_share DOUBLE,
  hydro_share DOUBLE, solar_share DOUBLE, wind_share DOUBLE, biofuel_share DOUBLE, other_ren_share DOUBLE)
PARTITIONED BY (decade INT) STORED AS ORC LOCATION '/n7/hive/joined_dec';

INSERT OVERWRITE TABLE joined_dec PARTITION(decade)
SELECT c.country,c.year,c.iso_code,c.population,c.gdp,c.co2,c.co2_per_capita,
       e.primary_energy,e.ren_share_energy,e.ren_share_elec,e.fossil_share,e.coal_share,e.oil_share,e.gas_share,
       e.nuclear_share,e.hydro_share,e.solar_share,e.wind_share,e.biofuel_share,e.other_ren_share,
       CAST(floor(c.year/10)*10 AS INT)
FROM co2_orc c JOIN energy_orc e ON c.country=e.country AND c.year=e.year
WHERE c.iso_code IS NOT NULL AND c.iso_code<>'' AND c.iso_code NOT LIKE 'OWID%';

-- R1: rank by increase in renewable share of primary energy, 2000 -> 2023
CREATE VIEW IF NOT EXISTS rank_ren_gain AS
WITH a AS (SELECT country, ren_share_energy v FROM joined_dec WHERE year=2000),
     b AS (SELECT country, ren_share_energy v FROM joined_dec WHERE year=2023)
SELECT b.country, a.v AS r2000, b.v AS r2023, b.v-a.v AS gain, RANK() OVER (ORDER BY b.v-a.v DESC) rnk
FROM a JOIN b ON a.country=b.country WHERE a.v IS NOT NULL AND b.v IS NOT NULL;

-- R2: rank by CO2 per person, each year
CREATE VIEW IF NOT EXISTS rank_pc_by_year AS
SELECT year, country, co2_per_capita, RANK() OVER (PARTITION BY year ORDER BY co2_per_capita DESC) rnk
FROM joined_dec WHERE co2_per_capita IS NOT NULL;
