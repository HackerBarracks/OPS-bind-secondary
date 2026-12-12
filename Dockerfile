FROM docker.io/library/ubuntu:26.04
RUN apt-get update && \
    apt-get install -y --no-install-recommends bind9 bind9-utils && \
    rm -f /etc/bind/rndc.key && \
    rm -rf /var/lib/apt/lists/*
COPY named.conf.options /etc/bind/
COPY named.conf.local /etc/bind/
# No secrets in the image: the TSIG transfer key (xfer.key) is mounted read-only
# when the container starts, e.g. -v ~/bind-secondary/xfer.key:/etc/bind/xfer.key:ro
EXPOSE 53/tcp 53/udp
CMD ["/usr/sbin/named", "-g", "-c", "/etc/bind/named.conf"]
