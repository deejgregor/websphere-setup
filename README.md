## Testing for feature-pmi-subcollections feature

Bring everything up:

```
docker compose up
```

You'll see `Ok` from the curl container once everything is up.

In another window, watch for new metrics:

```
docker exec -it websphere-setup-websphere-1 tail -f /opt/IBM/WebSphere/AppServer/profiles/AppSrv01/logs/server1/native_stderr.log | grep 'websphere.jdbc_provider.use_time.total_ms:.*subcollection:default/ds'
```

Within about two minutes, you should see logs like this:

```
[dd.trace 2025-11-12 02:12:14:048 +0000] [dd-jmx-collector] INFO datadog.communication.monitor.LoggingStatsDClient - websphere.jdbc_provider.use_time.total_ms:3|c|#subcollection:default/ds,instance:dd-java-agent for websphere,jmx_domain:WebSphere,dd.internal.jmx_check_name:jmxfetch-websphere-config,node:DefaultNode01,process:server1,Server:server1,J2EEServer:server1,mbeanIdentifier:cells/DefaultCell01/nodes/DefaultNode01/servers/server1/resources.xml#JDBCProvider_1762912381235,j2eeType:JDBCResource,name:Oracle JDBC Driver (XA),type:JDBCProvider,cell:DefaultCell01,version:9.0.5.24,platform:dynamicproxy,spec:1.0,runtime-id:9314ec31-8e12-4392-b193-c573950e3dbe,service:com.ibm.wsspi.bootstrap.WSPreLauncher
```

## Websphere Setup
Docker Compose that runs and configures a [Webpshere Traditional](https://github.com/WASdev/ci.docker.websphere-traditional) server along with an [Oracle XE](https://github.com/gvenzl/oci-oracle-xe) database. This project aims to provide a skeleton to easily configure and test applications on Webpshere.

## Get started

Clone the project and run `docker-compose up`.

## Websphere

Once the server starts up you can reach the admin console at https://localhost:9043/ibm/console/login.do (login with `wsadmin/wsadmin`), while the webapps are deployed under https://localhost:9443/.

Websphere comes with some pre-configured resources:
* a shared library (named `DEFAULT_SHARED_LIBRARY`)
* an xa oracle jdbc provider and an oracle datasource (jndi `default/ds`) which connects to the oracle xe container
* a sample webapp which connects to the oracle database and references the default shared library

The shared library is mounted on the host folder [/mount](https://github.com/cheeghi/websphere-setup/tree/main/mount), so it's not necessary to rebuild the image each time a file is modified. This folder also contains the jdbc driver.

Under [/was-conf](https://github.com/cheeghi/websphere-setup/tree/main/was-conf) there are the jython scripts used to configure Websphere, you can look into them and add your own scripts to install new applications, add new datasources, change jvm properties, etc. If you install a new application, you must copy the war/ear into the container before, like [Dockerfile](https://github.com/cheeghi/websphere-setup/blob/main/Dockerfile) `COPY --chown=was:root webapp-1.0-SNAPSHOT.war /work`

## Oracle
Pretty much a default configuration of the [gvenzl/oracle-xe](https://github.com/gvenzl/oci-oracle-xe) image. You can connect to the database by:
```
jdbc: jdbc:oracle:thin:@//localhost:1521/XEPDB1
host: localhost
port: 1521
serviceName: XEPDB1
user: DEMO
password: DEMO
```
Setup sql must be placed under [/mount/sql](https://github.com/cheeghi/websphere-setup/tree/main/mount/sql).
