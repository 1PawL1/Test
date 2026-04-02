#!/bin/bash
set -e

echo ">>> Środowisko: PRODUCTION"
echo ">>> Java version:"
java -version

echo ">>> Uruchamianie Tomcat 10 (PROD)..."
exec /opt/tomcat/bin/catalina.sh run