#!/bin/bash -e
# The screen: labwc with Chromium full screen on tty7 as the user crgkiosk,
# switched on and off with KIOSK in /boot/firmware/crg.txt.

install -m 755 files/common/kiosk/crg-browser "${ROOTFS_DIR}/usr/local/bin/"
install -m 644 files/common/kiosk/crg-kiosk.service "${ROOTFS_DIR}/etc/systemd/system/"
install -m 644 files/common/kiosk/crg-kiosk.pam "${ROOTFS_DIR}/etc/pam.d/crg-kiosk"
install -m 644 files/crg.txt "${ROOTFS_DIR}/boot/firmware/crg.txt"
# invisible mouse pointer
mkdir -p "${ROOTFS_DIR}/usr/share/icons"
cp -a files/icons/crg-blank "${ROOTFS_DIR}/usr/share/icons/"

on_chroot << EOF
id crgkiosk >/dev/null 2>&1 || useradd --create-home --shell /usr/sbin/nologin --groups video,render,input,audio crgkiosk
systemctl enable crg-kiosk
EOF
