-- pig -x mapreduce top10.pig
c = LOAD '/n7/raw/co2/co2.csv' USING PigStorage(',') AS
    (country:chararray, year:int, iso:chararray, pop:double, gdp:double, co2:double, pc:double);
-- drop regional totals: blank iso_code or OWID_* (World, Asia, EU, ...)
f = FILTER c BY iso IS NOT NULL AND iso != '' AND NOT (iso MATCHES 'OWID.*');
-- 10-year window 2014..2023 (2023 = last year with full energy data)
r = FILTER f BY year >= 2014 AND year <= 2023 AND co2 IS NOT NULL AND pc IS NOT NULL;
g = GROUP r BY country;
s = FOREACH g GENERATE group AS country, SUM(r.co2) AS total_co2_mt, AVG(r.pc) AS avg_co2_per_person_t;
o = ORDER s BY total_co2_mt DESC;
top10 = LIMIT o 10;
STORE top10 INTO '/n7/out/pig_top10' USING PigStorage(',');
