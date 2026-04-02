#!/bin/bash
set -e

echo ">>> Środowisko: TEST"
echo ">>> Java version:"
java -version

echo ">>> Uruchamianie Tomcat 10..."
exec /opt/tomcat/bin/catalina.sh run