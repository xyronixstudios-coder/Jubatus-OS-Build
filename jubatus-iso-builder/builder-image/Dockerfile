FROM debian:trixie
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends live-build debootstrap debian-archive-keyring zstd imagemagick grub-common perl ca-certificates xorriso && rm -rf /var/lib/apt/lists/*
