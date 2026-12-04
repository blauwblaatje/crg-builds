#!/bin/sh
set -eu
/opt/crg/bin/crg-seed.sh /opt/crg /data
cd /opt/crg
exec java ${JAVA_OPTS:-} -Done-jar.silent=true -Dorg.eclipse.jetty.server.LEVEL=WARN \
    -jar lib/crg-scoreboard.jar --nogui --port="${CRG_PORT:-8000}" "$@"
