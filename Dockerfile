FROM ibmcom/websphere-traditional:9.0.5.24

# log basic instead of json
ENV ENABLE_BASIC_LOGGING=true

COPY --chown=was:root webapp-1.0-SNAPSHOT.war /work
COPY --chown=was:root was-conf/ /work/config/

RUN /work/configure.sh

RUN curl -f -L -o /work/dd-java-agent.jar https://github.com/deejgregor/dd-trace-java/releases/download/v0.0.1-alpha-feature-pmi-subcollections-2025-11-11/dd-java-agent-1.56.0-SNAPSHOT.jar
RUN curl -f -L -o /work/jmxterm-1.0.4-uber.jar https://github.com/jiaqi/jmxterm/releases/download/v1.0.4/jmxterm-1.0.4-uber.jar

ENV JAVA_TOOL_OPTIONS="-javaagent:/work/dd-java-agent.jar -Ddatadog.slf4j.simpleLogger.log.org.datadog.jmxfetch=DEBUG"
ENV DD_JMXFETCH_WEBSPHERE_ENABLED=true
ENV DD_WRITER_TYPE=LoggingWriter

#COPY --chown=was:root jmxfetch-jar-with-dependencies.jar /work
#COPY --chown=was:root jmxfetch /work

COPY --chown=was:root jmxterm /work
