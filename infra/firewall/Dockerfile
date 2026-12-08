FROM alpine:3.20

RUN apk add --no-cache \
    nftables \
    rsyslog \
    iproute2 \
    iputils \
    tcpdump \
    curl

COPY nftables.conf /etc/nftables.conf
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
