USE n7;
SELECT year,coal_share,oil_share,gas_share,nuclear_share,hydro_share,solar_share,wind_share,biofuel_share,other_ren_share,ren_share_energy,fossil_share
FROM energy_orc WHERE country='India' AND coal_share IS NOT NULL ORDER BY year;
