#!/bin/bash -e
# CRG itself: program in /opt/crg, games and uploads in /var/lib/crg, run by
# the system user crg as the service crg.service on port 8000, and on port 80
# through a redirect (crg-port80.service).

zip="${STAGE_WORK_DIR}/crg-scoreboard_${CRG_VERSION}.zip"
curl -fsSL -o "${zip}" \
	"https://github.com/rollerderby/scoreboard/releases/download/${CRG_VERSION}/crg-scoreboard_${CRG_VERSION}.zip"
rm -rf "${ROOTFS_DIR}/opt/crg" "${ROOTFS_DIR}/tmp/crg-install"
mkdir -p "${ROOTFS_DIR}/tmp/crg-install"
cp -a files/common/. "${zip}" "${ROOTFS_DIR}/tmp/crg-install/"

install -m 644 files/common/system/crg.service files/common/system/crg-port80.service "${ROOTFS_DIR}/etc/systemd/system/"
install -m 644 files/common/system/crg-port80.nft "${ROOTFS_DIR}/etc/"

on_chroot << EOF
/tmp/crg-install/crg-install.sh /tmp/crg-install/crg-scoreboard_${CRG_VERSION}.zip /opt/crg /var/lib/crg
echo "${CRG_VERSION}" > /opt/crg/VERSION
rm -rf /tmp/crg-install
id crg >/dev/null 2>&1 || useradd --system --home-dir /var/lib/crg --shell /usr/sbin/nologin crg
install -d -o crg -g crg /var/lib/crg
/opt/crg/bin/crg-seed.sh /opt/crg /var/lib/crg
chown -R crg:crg /var/lib/crg
systemctl enable crg crg-port80
EOF
