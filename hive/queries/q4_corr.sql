USE n7;
SELECT year,count(*) n,corr(gdp/population,co2_per_capita) pearson,corr(log10(gdp/population),log10(co2_per_capita)) pearson_log
FROM joined_dec WHERE gdp>0 AND population>1000000 AND co2_per_capita>0 AND year IN (2000,2010,2019,2022) GROUP BY year ORDER BY year;
