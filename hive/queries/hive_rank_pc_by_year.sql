USE n7;
SELECT * FROM rank_pc_by_year WHERE rnk<=10 AND year>=1990 ORDER BY year, rnk;
