USE n7;
SELECT country,year,co2_per_capita,population FROM joined_dec WHERE year=2023 AND population>1000000 ORDER BY co2_per_capita DESC LIMIT 10;
