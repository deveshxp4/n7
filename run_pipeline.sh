#!/usr/bin/env bash
# Runs steps 0-5 of N7 on the in-container Hadoop/Pig/Hive. Outputs land in ./output (mounted).
set -uo pipefail
cd /project
O=/project/output; mkdir -p $O/logs $O/results $O/charts
STREAM=$(ls $HADOOP_HOME/share/hadoop/tools/lib/hadoop-streaming-*.jar | head -1)
step(){ echo; echo "=================== $* ==================="; }

step "0. Prep: trim CSVs"
python3 prep.py

step "1. Upload to HDFS"
hive -e "DROP DATABASE IF EXISTS n7 CASCADE" >/dev/null 2>&1
hdfs dfs -rm -r -f /n7 >/dev/null 2>&1
hdfs dfs -mkdir -p /n7/raw/co2 /n7/raw/energy /n7/out /n7/hive
hdfs dfs -put -f data/co2.csv /n7/raw/co2/
hdfs dfs -put -f data/energy.csv /n7/raw/energy/
hdfs dfs -ls -R /n7/raw | tee $O/logs/01_hdfs_listing.txt

step "2a. MapReduce: total CO2 per country"
hadoop jar $STREAM -files mr/mapper_a.py,mr/reducer_a.py \
  -mapper "python3 mapper_a.py" -reducer "python3 reducer_a.py" \
  -input /n7/raw/co2 -output /n7/out/total_co2 2>&1 | tee $O/logs/02a_mapreduce.log | tail -5
hdfs dfs -getmerge /n7/out/total_co2 $O/results/mr_total_co2.tsv
sort -t$'\t' -k2 -nr $O/results/mr_total_co2.tsv | head -10 | tee $O/logs/02a_top10.txt

step "2b. MapReduce: reduce-side join, CO2 per kWh"
hadoop jar $STREAM -files mr/mapper_b.py,mr/reducer_b.py \
  -mapper "python3 mapper_b.py" -reducer "python3 reducer_b.py" \
  -input /n7/raw/co2,/n7/raw/energy -output /n7/out/co2_per_energy 2>&1 | tee $O/logs/02b_mapreduce.log | tail -5
hdfs dfs -getmerge /n7/out/co2_per_energy $O/results/mr_co2_per_energy.tsv
head -5 $O/results/mr_co2_per_energy.tsv | tee $O/logs/02b_sample.txt

step "3. Pig: top 10 emitters, 10-year avg CO2 per person"
pig -x mapreduce pig/top10.pig 2>&1 | tee $O/logs/03_pig.log | tail -5
hdfs dfs -getmerge /n7/out/pig_top10 $O/results/pig_top10.csv
cat $O/results/pig_top10.csv | tee $O/logs/03_pig_top10.txt

step "4. Hive: external tables, ORC, join, decade partitions, rankings"
hive -f hive/n7.hql 2>&1 | tee $O/logs/04_hive_build.log | tail -15
hive -S -f hive/describe.sql > $O/logs/04_hive_describe.txt 2>/dev/null
hdfs dfs -ls -R /n7/hive/joined_dec /user/hive/warehouse/n7.db 2>/dev/null | tee $O/logs/04_orc_files.txt | tail -20
: > $O/logs/04_hive_queries.err
for f in hive/queries/*.sql; do
  n=$(basename $f .sql); echo "query: $n"
  hive -S --hiveconf hive.cli.print.header=true --hiveconf hive.resultset.use.unique.column.names=false \
       -f $f > $O/results/$n.tsv 2>>$O/logs/04_hive_queries.err
done
head -12 $O/results/hive_rank_ren_gain.tsv

step "5. Verify and chart"
python3 verify.py | tee $O/logs/05_verify.txt
python3 charts.py && ls $O/charts
echo; echo "ALL DONE. Results: output/results, charts: output/charts, logs/screenshots source: output/logs"
