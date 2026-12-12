FROM eclipse-temurin:8-jre-jammy AS engine
ARG ENGINE_VERSION=2.3.8
ARG MAVEN_REPO=https://repo.maven.apache.org/maven2
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
ENV SEATUNNEL_HOME=/opt/seatunnel TZ=Asia/Shanghai
WORKDIR /opt/seatunnel
RUN set -eux; \
    archive="apache-seatunnel-${ENGINE_VERSION}-bin.tar.gz"; \
    url="https://downloads.apache.org/seatunnel/${ENGINE_VERSION}/${archive}"; \
    curl -fsSL --retry 2 "$url" -o "/tmp/$archive"; \
    curl -fsSL --retry 2 "$url.sha512" -o "/tmp/$archive.sha512"; \
    cd /tmp; sha512sum -c "$archive.sha512"; \
    tar -xzf "$archive" -C "$SEATUNNEL_HOME" --strip-components=1; \
    rm "$archive" "$archive.sha512"
ENV MAVEN_REPO=https://repo1.maven.org/maven2
RUN set -eux; \
    for artifact in connector-cdc-mysql connector-jdbc; do \
      jar="$artifact-$ENGINE_VERSION.jar"; \
      curl -fsSL --retry 2 "$MAVEN_REPO/org/apache/seatunnel/$artifact/$ENGINE_VERSION/$jar" -o "connectors/$jar"; \
    done; \
    curl -fsSL --retry 2 "$MAVEN_REPO/com/mysql/mysql-connector-j/8.0.33/mysql-connector-j-8.0.33.jar" -o lib/mysql-connector-j-8.0.33.jar
COPY engine/hazelcast.yaml config/hazelcast.yaml
RUN set -eux; \
    cp config/hazelcast.yaml config/hazelcast-master.yaml; \
    cp config/hazelcast.yaml config/hazelcast-worker.yaml; \
    artifact=seatunnel-hadoop3-3.1.4-uber; \
    jar="$artifact-$ENGINE_VERSION-optional.jar"; \
    curl -fsSL --retry 2 "$MAVEN_REPO/org/apache/seatunnel/$artifact/$ENGINE_VERSION/$jar" -o "lib/$jar"

FROM engine AS web
ENV SEATUNNEL_WEB_HOME=/opt/seatunnel-web ST_WEB_BASEDIR_PATH=/opt/seatunnel-web
WORKDIR /opt/seatunnel-web
RUN sed -i 's|http://|https://|g' /etc/apt/sources.list \
    && apt-get -o Acquire::Retries=3 update \
    && apt-get -o Acquire::Retries=3 install -y --no-install-recommends default-mysql-client \
    && rm -rf /var/lib/apt/lists/*
RUN set -eux; \
    archive=apache-seatunnel-web-1.0.2-bin.tar.gz; \
    url="https://downloads.apache.org/seatunnel/seatunnel-web/1.0.2/$archive"; \
    curl -fsSL --retry 3 --retry-all-errors "$url" -o "/tmp/$archive"; \
    cd /tmp; \
    printf '%s  %s\n' 6c70a14c0b9fbc7f489341900004f72fb3a1261615bf5317e0311572ad0bab079f0877acbecf5f8e75e13590fca68581fdbf5d48401717e7908821800ad2da14 "$archive" | sha512sum -c -; \
    tar -xzf "$archive" -C "$SEATUNNEL_WEB_HOME" --strip-components=1; \
    rm "$archive"; \
    cp "$SEATUNNEL_HOME/connectors/plugin-mapping.properties" "$SEATUNNEL_WEB_HOME/conf/"
RUN set -eux; \
    cp "$SEATUNNEL_HOME/lib/mysql-connector-j-8.0.33.jar" libs/; \
    mkdir -p datasource; \
    for artifact in datasource-plugins-api datasource-jdbc-mysql datasource-mysql-cdc; do \
      jar="$artifact-1.0.2.jar"; \
      curl -fsSL --retry 3 --retry-all-errors "$MAVEN_REPO/org/apache/seatunnel/$artifact/1.0.2/$jar" -o "datasource/$jar"; \
    done
COPY docker/web-entrypoint.sh /usr/local/bin/web-entrypoint
ENTRYPOINT ["bash", "/usr/local/bin/web-entrypoint"]
