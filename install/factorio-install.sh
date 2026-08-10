#!/usr/bin/env bash

# Copyright (c) 2026 community-scripts ORG
# Author: barrow099
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://www.factorio.com
#
source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt install -y \
  curl \
  xz-utils
msg_ok "Installed Dependencies"

msg_info "Creating factorio user"
useradd --system \
  --shell /usr/sbin/nologin \
  factorio
msg_ok "Created factorio user"

msg_info "Downloading factorio"
DOWNLOAD_PATH=/tmp/factorio.tar.gz
curl -sSL "https://www.factorio.com/get-download/experimental/headless/linux64" -o "$DOWNLOAD_PATH"
msg_info "Extracting factorio"
tar -xf "$DOWNLOAD_PATH" "/opt"
msg_ok "Factorio installed"

msg_info "Creating Service"
cat <<EOF >/etc/systemd/system/factorio.service
[Unit]
Description=Factorio Dedicated Server
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
User=factorio
Group=factorio
WorkingDirectory=/opt/factorio
Environment=LANG=C.UTF-8
ExecStart=/opt/factorio/bin/x64/factorio
Restart=on-failure
RestartSec=10
KillSignal=SIGINT
TimeoutStopSec=120
StandardOutput=journal+console
StandardError=journal+console

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now factorio
msg_ok "Created Service"

motd_ssh
customize
cleanup_lxc
