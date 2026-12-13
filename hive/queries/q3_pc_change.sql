USE n7;
WITH a AS (SELECT country,co2_per_capita v,population p FROM joined_dec WHERE year=2000),
     b AS (SELECT country,co2_per_capita v FROM joined_dec WHERE year=2023)
SELECT a.country,a.v pc2000,b.v pc2023,b.v-a.v change_t,(b.v-a.v)/a.v*100 pct_change
FROM a JOIN b ON a.country=b.country
WHERE a.v IS NOT NULL AND b.v IS NOT NULL AND a.p>1000000 ORDER BY change_t;
