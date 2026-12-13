USE n7;
SELECT country,ren_share_elec FROM joined_dec WHERE year=2023 AND ren_share_elec IS NOT NULL AND population>10000000 ORDER BY ren_share_elec DESC, country LIMIT 10;
