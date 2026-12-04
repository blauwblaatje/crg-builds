# The tools to build the USB image with mkosi. Runs privileged (loop devices,
# chroot), see build.sh.
FROM debian:trixie
RUN apt-get update && apt-get install -y --no-install-recommends \
        mkosi systemd-repart systemd-container apt debian-archive-keyring \
        dosfstools mtools erofs-utils xz-utils fdisk util-linux \
        grub-efi-amd64-bin shim-signed grub-efi-amd64-signed \
        ca-certificates curl unzip python3 \
    && rm -rf /var/lib/apt/lists/*
