USE n7;
SELECT country,gdp/population gdp_pc,co2_per_capita,population FROM joined_dec
WHERE year=2022 AND gdp>0 AND population>1000000 AND co2_per_capita>0;
