# prod/Dockerfile
FROM rockylinux/rockylinux:9

LABEL maintainer="CI/CD"
LABEL description="Tomcat 10 + Java 21 - Środowisko PROD"
LABEL environment="production"

ENV JAVA_HOME=/usr/lib/jvm/java-21-openjdk \
    TOMCAT_HOME=/opt/tomcat \
    TOMCAT_USER=tomcat \
    CATALINA_HOME=/opt/tomcat \
    JAVA_OPTS="-Xms512m -Xmx1024m -server"

# ── Instalacja Java 21 + zależności ──────────────────────────────
RUN dnf update -y && \
    dnf install -y \
        java-21-openjdk \
        java-21-openjdk-devel \
        wget \
        tar \
        shadow-utils \
        procps-ng && \
    dnf install -y --allowerasing curl && \
    dnf clean all

# ── Weryfikacja Java ──────────────────────────────────────────────
RUN java -version

# ── Użytkownik tomcat ─────────────────────────────────────────────
RUN useradd -r -m -d ${TOMCAT_HOME} -s /bin/false ${TOMCAT_USER}

# ── Pobieranie i instalacja Tomcat 10 ─────────────────────────────
RUN set -eux && \
    TOMCAT_MAJOR=10 && \
    TOMCAT_VERSION=$(curl -s \
        "https://downloads.apache.org/tomcat/tomcat-${TOMCAT_MAJOR}/" \
        | grep -oP 'v10\.\d+\.\d+' | sort -V | tail -1 | tr -d 'v') && \
    echo ">>> Wykryta wersja Tomcat: ${TOMCAT_VERSION}" && \
    wget -q \
        "https://downloads.apache.org/tomcat/tomcat-${TOMCAT_MAJOR}/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz" \
        -O /tmp/tomcat.tar.gz && \
    tar -xzf /tmp/tomcat.tar.gz -C /tmp && \
    cp -r /tmp/apache-tomcat-${TOMCAT_VERSION}/. /opt/tomcat && \
    rm -rf /tmp/apache-tomcat-${TOMCAT_VERSION} /tmp/tomcat.tar.gz && \
    chmod +x /opt/tomcat/bin/*.sh && \
    echo ">>> Tomcat ${TOMCAT_VERSION} zainstalowany pomyślnie"

# ── Hardening PROD ────────────────────────────────────────────────
RUN rm -rf ${TOMCAT_HOME}/webapps/examples \
           ${TOMCAT_HOME}/webapps/docs \
           ${TOMCAT_HOME}/webapps/manager \
           ${TOMCAT_HOME}/webapps/host-manager

# ── Uprawnienia ───────────────────────────────────────────────────
RUN chown -R ${TOMCAT_USER}:${TOMCAT_USER} ${TOMCAT_HOME}

# ── Systemd service ───────────────────────────────────────────────
COPY tomcat.service /etc/systemd/system/tomcat.service
RUN systemctl enable tomcat || true

# ── Entrypoint ────────────────────────────────────────────────────
COPY tomcat-entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]