FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      openjdk-8-jdk-headless python3 python3-pandas python3-numpy python3-matplotlib curl ca-certificates procps \
    && rm -rf /var/lib/apt/lists/* \
    && ln -s "$(dirname "$(dirname "$(readlink -f "$(which javac)")")")" /usr/lib/jvm/java8
ENV JAVA_HOME=/usr/lib/jvm/java8

ARG APACHE=https://archive.apache.org/dist
ARG HADOOP_VERSION=2.10.2
ARG HIVE_VERSION=2.3.9
ARG PIG_VERSION=0.17.0
RUN curl -fsSL --retry 5 $APACHE/hadoop/common/hadoop-$HADOOP_VERSION/hadoop-$HADOOP_VERSION.tar.gz | tar -xz -C /opt \
 && mv /opt/hadoop-$HADOOP_VERSION /opt/hadoop && rm -rf /opt/hadoop/share/doc
RUN curl -fsSL --retry 5 $APACHE/hive/hive-$HIVE_VERSION/apache-hive-$HIVE_VERSION-bin.tar.gz | tar -xz -C /opt \
 && mv /opt/apache-hive-$HIVE_VERSION-bin /opt/hive
RUN curl -fsSL --retry 5 $APACHE/pig/pig-$PIG_VERSION/pig-$PIG_VERSION.tar.gz | tar -xz -C /opt \
 && mv /opt/pig-$PIG_VERSION /opt/pig

ENV HADOOP_HOME=/opt/hadoop HIVE_HOME=/opt/hive PIG_HOME=/opt/pig HADOOP_CONF_DIR=/opt/hadoop/etc/hadoop \
    HADOOP_USER_CLASSPATH_FIRST=true
ENV PATH=$PATH:/opt/hadoop/bin:/opt/hadoop/sbin:/opt/hive/bin:/opt/pig/bin

COPY conf/hadoop/ /opt/hadoop/etc/hadoop/
COPY conf/hive-site.xml /opt/hive/conf/hive-site.xml
RUN sed -i "s|^export JAVA_HOME=.*|export JAVA_HOME=$JAVA_HOME|" /opt/hadoop/etc/hadoop/hadoop-env.sh

WORKDIR /project
COPY . /project
RUN chmod +x /project/docker/*.sh /project/run_pipeline.sh /project/mr/*.py
ENTRYPOINT ["/project/docker/entrypoint.sh"]
CMD ["bash","-c","./run_pipeline.sh; echo \"pipeline exit code: $?\"; echo 'Web UIs: http://localhost:50070 (HDFS)  http://localhost:8088 (YARN)'; sleep infinity"]
