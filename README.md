# N7 Energy Mix and CO2 in Docker (Hadoop + Pig + Hive)

Stack in one container: Hadoop 2.10.2 (HDFS + YARN, pseudo-distributed), Pig 0.17.0, Hive 2.3.9 (Derby metastore, MR engine), Python 3.

## Run
Needs Docker with about 6 GB RAM given to it (Docker Desktop: Settings > Resources). First build downloads about 1 GB from archive.apache.org.

    docker compose up --build

The container starts the cluster, then runs `run_pipeline.sh` (steps 0 to 5). Watch the log in the terminal. When it prints "pipeline exit code: 0" it is done.
Everything appears on your machine in `./output`:
- `output/results/`  mr_total_co2.tsv, mr_co2_per_energy.tsv, pig_top10.csv, Hive query results (*.tsv)
- `output/charts/`   the 6 PNG charts
- `output/logs/`     text you can screenshot for the report: HDFS listing, MapReduce/Pig/Hive logs, DESCRIBE FORMATTED (ORC), partitions, ORC file listing, verification

Web UIs stay up afterwards for screenshots: http://localhost:50070 (HDFS) and http://localhost:8088 (YARN jobs).
Shell inside: `docker exec -it n7 bash` (try `hdfs dfs -ls -R /n7`, `hive`, `pig`).
Re-run: `docker exec -it n7 ./run_pipeline.sh` (it cleans /n7 and the n7 database first).
Stop: `docker compose down` (add `-v` to wipe HDFS data too).

## Pipeline
0. prep.py trims both OWID CSVs (data/raw) to the needed columns
1. HDFS upload to /n7/raw/{co2,energy}
2. MapReduce Streaming: (a) total CO2 per country, (b) reduce-side join on country|year, CO2 per kWh
3. Pig: drop regions via iso_code, 2014-2023 average CO2 per person for top 10 emitters
4. Hive (hive/n7.hql): external CSV tables, ORC copies, external joined table partitioned by decade, ranking views; hive/queries/*.sql answer the 5 questions
5. verify.py checks MapReduce and Pig against pandas; charts.py draws the charts

## If something fails
- Out of memory or jobs stuck ACCEPTED: raise Docker memory, or lower yarn.nodemanager.resource.memory-mb in conf/hadoop/yarn-site.xml.
- Cluster logs: `docker exec n7 ls /opt/hadoop/logs`; per-step logs in output/logs.
- If a Hive query file fails, the error is in output/logs/04_hive_queries.err.
