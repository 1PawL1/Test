FROM rockylinux/rockylinux:9

# Instalacja pakietów z obsługą konfliktu curl-minimal vs curl
RUN dnf update -y && \
    dnf install -y --allowerasing \
        systemd \
        wget \
        tar \
        java-21-openjdk-headless \
        curl && \
    dnf clean all && \
    useradd -u 200 -r -m -s /bin/bash nexus && \
    mkdir -p /opt/nexus && \
    chown -R nexus:nexus /opt/nexus

RUN dnf install -y systemd   
# Wyczyść zbędne jednostki systemd
RUN (cd /lib/systemd/system/sysinit.target.wants/; \
     for i in *; do \
       [ "$i" = "systemd-tmpfiles-setup.service" ] || rm -f "$i"; \
     done) && \
    rm -f /lib/systemd/system/multi-user.target.wants/* && \
    rm -f /etc/systemd/system/*.wants/* && \
    rm -f /lib/systemd/system/local-fs.target.wants/* && \
    rm -f /lib/systemd/system/sockets.target.wants/*udev* && \
    rm -f /lib/systemd/system/sockets.target.wants/*initctl*

ENV container=docker

ENV NEXUS_VERSION=3.90.2-06
RUN wget -q https://download.sonatype.com/nexus/3/nexus-${NEXUS_VERSION}-linux-x86_64.tar.gz -P /tmp && \
    tar -xzf /tmp/nexus-${NEXUS_VERSION}-linux-x86_64.tar.gz -C /opt && \
    mv /opt/nexus-${NEXUS_VERSION} /opt/nexus/nexus3 && \
    echo 'run_as_user="nexus"' > /opt/nexus/nexus3/bin/nexus.rc && \
    mkdir -p /nexus-data && \
    chown -R nexus:nexus /nexus-data /opt/nexus && \
    rm -f /tmp/nexus-${NEXUS_VERSION}-linux-x86_64.tar.gz

COPY nexus.service /etc/systemd/system/nexus.service
COPY nexus-init.service /etc/systemd/system/nexus-init.service
COPY init-nexus.sh /opt/nexus/init-nexus.sh

RUN chmod +x /opt/nexus/init-nexus.sh && \
    chmod 664 /etc/systemd/system/nexus.service && \
    chmod 664 /etc/systemd/system/nexus-init.service && \
    systemctl enable nexus.service && \
    systemctl enable nexus-init.service

EXPOSE 8081
VOLUME /nexus-data

CMD ["/usr/lib/systemd/systemd"]   