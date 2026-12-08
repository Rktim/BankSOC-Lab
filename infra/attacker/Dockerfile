FROM alpine:3.20

RUN apk add --no-cache \
    nmap \
    nmap-scripts \
    curl \
    openssh-client \
    tshark \
    tcpdump \
    bind-tools \
    iputils \
    iproute2 \
    bash

WORKDIR /root
CMD ["sleep", "infinity"]
