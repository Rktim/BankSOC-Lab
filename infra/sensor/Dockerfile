FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    suricata \
    tshark \
    tcpdump \
    iproute2 \
    iputils-ping \
    curl \
    ca-certificates \
    gnupg \
    && rm -rf /var/lib/apt/lists/*

# Note: Zeek can be installed via OBS repo or packaged in sensor image at build time.
# Create standard directories for Suricata, Zeek, and PCAP evidence.
RUN mkdir -p /var/log/suricata /var/log/zeek /var/log/banksoc/pcap /etc/suricata/rules /opt/zeek/share/zeek/site

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
