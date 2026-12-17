
#!/bin/bash
set -Eeuo pipefail

APP_DIR="/opt/devops-server"
LOG_FILE="/var/log/devops-server-setup.log"

exec > >(tee -a "$LOG_FILE") 2>&1

echo "Starting DevOps server bootstrap..."

export DEBIAN_FRONTEND=noninteractive

# Install base packages
apt-get update
apt-get install -y ca-certificates curl gnupg git jq unzip openssl

# Install Docker from official repository
install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc

chmod a+r /etc/apt/keyrings/docker.asc

. /etc/os-release

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  ${UBUNTU_CODENAME:-$VERSION_CODENAME} stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update

apt-get install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

systemctl enable docker
systemctl start docker

# Configure SonarQube host requirements
cat > /etc/sysctl.d/99-sonarqube.conf <<'EOF'
vm.max_map_count=524288
fs.file-max=131072
EOF

sysctl --system

# Docker log rotation
mkdir -p /etc/docker

cat > /etc/docker/daemon.json <<'EOF'
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
EOF

systemctl restart docker

# Create application directory
mkdir -p "$APP_DIR"

# Copy Compose file from bootstrap directory
cp /opt/devops-server-bootstrap/docker-compose.yaml "$APP_DIR/"

# Generate database password only if one does not exist
if [ ! -f "$APP_DIR/.env" ]; then
  SONAR_DB_PASSWORD="$(openssl rand -hex 32)"
  printf 'SONAR_DB_PASSWORD=%s\n' "$SONAR_DB_PASSWORD" > "$APP_DIR/.env"
  chmod 600 "$APP_DIR/.env"
fi

# Create systemd service
cat > /etc/systemd/system/devops-server.service <<'EOF'
[Unit]
Description=DevOps Tools Docker Compose Stack
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/devops-server
ExecStart=/usr/bin/docker compose up -d
ExecStop=/usr/bin/docker compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable devops-server.service

# Start Jenkins, SonarQube and PostgreSQL
systemctl start devops-server.service

echo "DevOps server bootstrap completed."
docker --version
docker compose version
docker compose -f "$APP_DIR/docker-compose.yaml" ps
