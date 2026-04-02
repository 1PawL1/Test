# Jenkins/Dockerfile
FROM jenkins/jenkins:lts-jdk21

USER root

# ─── Instalacja narzędzi + Git ────────────────────────────────────────────────
RUN apt-get update && apt-get install -y \
    git \
    curl \
    wget \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    openssh-client \
    && update-ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# ─── Instalacja Docker CLI ────────────────────────────────────────────────────
RUN curl -fsSL https://download.docker.com/linux/debian/gpg \
      | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg \
 && echo "deb [arch=$(dpkg --print-architecture) \
      signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
      https://download.docker.com/linux/debian \
      $(lsb_release -cs) stable" \
      > /etc/apt/sources.list.d/docker.list \
 && apt-get update \
 && apt-get install -y docker-ce-cli \
 && rm -rf /var/lib/apt/lists/*

# ─── Dodanie jenkins do grupy docker ─────────────────────────────────────────
RUN groupadd -f docker && usermod -aG docker jenkins

# ─── Ustawienie JENKINS_HOME ──────────────────────────────────────────────────
ENV JENKINS_HOME=/var/jenkins_home

# ─── Pluginy instalowane przez wbudowany mechanizm obrazu ────────────────────
# install-plugins.sh używa tego samego JVM ale honoruje zmienne środowiskowe
# Przekazujemy flagę wyłączającą weryfikację SSL dla pobierania pluginów
COPY plugins.txt /usr/share/jenkins/ref/plugins.txt

USER jenkins

# ─── Wyłączamy weryfikację SSL tylko dla jenkins-plugin-cli ──────────────────
ENV JAVA_OPTS="-Dhudson.model.UpdateCenter.never=false \
               -Djavax.net.ssl.trustAll=true \
               -Dcom.sun.jndi.ldap.object.disableEndpointIdentification=true"

RUN jenkins-plugin-cli \
    --plugin-file /usr/share/jenkins/ref/plugins.txt \
    --latest true \
    -d /usr/share/jenkins/ref/plugins \
    --skip-failed-plugins

EXPOSE 8080 50000