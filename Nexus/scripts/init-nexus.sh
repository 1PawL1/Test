#!/bin/bash
# Czekaj na uruchomienie Nexusa
until curl -s http://localhost:8081 > /dev/null; do
  sleep 10
done

# Odczytaj wygenerowane hasło
PASSWORD=$(cat /nexus-data/admin.password)

# Zmień hasło przez API
curl -v -u "admin:${PASSWORD}" \
  -X PUT "http://localhost:8081/service/rest/v1/security/users/admin/change-password" \
  -H "Content-Type: text/plain" \
  --data "admin" >> /opt/nexus/change-password.log 2>&1