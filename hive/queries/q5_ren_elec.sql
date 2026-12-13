USE n7;
SELECT country,ren_share_elec FROM joined_dec WHERE year=2023 AND ren_share_elec IS NOT NULL ORDER BY ren_share_elec DESC, country LIMIT 15;
