FROM debian:bookworm-slim

ARG IMPACKET_VERSION=0.13.1
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        dbus \
        dbus-x11 \
        libpam-modules \
        openssl \
        pamtester \
        procps \
        python3 \
        python3-pip \
        ssl-cert \
        x11-xserver-utils \
        xorgxrdp \
        xrdp \
        xterm \
    && python3 -m pip install --break-system-packages --no-cache-dir \
        "impacket==${IMPACKET_VERSION}" \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --uid 1000 --shell /bin/bash frame \
    && adduser xrdp ssl-cert \
    && install -d -o frame -g frame -m 0750 /srv/frame-share \
    && printf '%s\n' 'disposable Remote PC lab share' > /srv/frame-share/README.txt \
    && chown frame:frame /srv/frame-share/README.txt

COPY xrdp-sesman.pam /etc/pam.d/xrdp-sesman
COPY startwm.sh /etc/xrdp/startwm.sh
COPY entrypoint.sh /usr/local/sbin/frame-lab-entrypoint
COPY server.py /usr/local/lib/frame-lab-server.py

RUN chmod 0644 /etc/pam.d/xrdp-sesman \
    && chmod 0755 /etc/xrdp/startwm.sh /usr/local/sbin/frame-lab-entrypoint \
    && chmod 0644 /usr/local/lib/frame-lab-server.py

EXPOSE 3389 445

ENTRYPOINT ["/usr/local/sbin/frame-lab-entrypoint"]
