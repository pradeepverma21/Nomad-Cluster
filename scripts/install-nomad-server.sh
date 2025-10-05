#!/bin/bash
set -e

# Variables passed from Terraform
NOMAD_VERSION="${nomad_version}"
CONSUL_VERSION="${consul_version}"
SERVER_COUNT="${server_count}"
REGION="${region}"
DATACENTER="${datacenter}"

# Update system
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get upgrade -y

# Install required packages
apt-get install -y \
    curl \
    unzip \
    jq \
    apt-transport-https \
    ca-certificates \
    software-properties-common \
    gnupg \
    lsb-release

# Install Docker
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io

# Start and enable Docker
systemctl start docker
systemctl enable docker

# Download and install Consul
cd /tmp
curl -fsSL https://releases.hashicorp.com/consul/$${CONSUL_VERSION}/consul_$${CONSUL_VERSION}_linux_amd64.zip -o consul.zip
unzip consul.zip
mv consul /usr/local/bin/
chmod +x /usr/local/bin/consul
rm consul.zip

# Download and install Nomad
curl -fsSL https://releases.hashicorp.com/nomad/$${NOMAD_VERSION}/nomad_$${NOMAD_VERSION}_linux_amd64.zip -o nomad.zip
unzip nomad.zip
mv nomad /usr/local/bin/
chmod +x /usr/local/bin/nomad
rm nomad.zip

# Create directories
mkdir -p /etc/consul.d
mkdir -p /opt/consul
mkdir -p /etc/nomad.d
mkdir -p /opt/nomad

# Get instance metadata
PRIVATE_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)

# Configure Consul Server
cat > /etc/consul.d/consul.hcl <<EOF
datacenter = "$${DATACENTER}"
data_dir = "/opt/consul"
log_level = "INFO"

server = true
bootstrap_expect = 1

bind_addr = "$${PRIVATE_IP}"
client_addr = "0.0.0.0"

ui_config {
  enabled = true
}

advertise_addr = "$${PRIVATE_IP}"

retry_join = ["provider=aws tag_key=Role tag_value=nomad-server"]
EOF

# Create Consul systemd service
cat > /etc/systemd/system/consul.service <<EOF
[Unit]
Description=Consul Agent
Requires=network-online.target
After=network-online.target

[Service]
Type=simple
ExecStart=/usr/local/bin/consul agent -config-dir=/etc/consul.d
ExecReload=/bin/kill -HUP \$MAINPID
KillMode=process
Restart=on-failure
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
EOF

# Start Consul
systemctl daemon-reload
systemctl enable consul
systemctl start consul

# Wait for Consul to be ready
sleep 10

# Configure Nomad Server
cat > /etc/nomad.d/nomad.hcl <<EOF
datacenter = "$${DATACENTER}"
data_dir = "/opt/nomad"
log_level = "INFO"

bind_addr = "0.0.0.0"

advertise {
  http = "$${PRIVATE_IP}"
  rpc  = "$${PRIVATE_IP}"
  serf = "$${PRIVATE_IP}"
}

server {
  enabled = true
  bootstrap_expect = $${SERVER_COUNT}
}

consul {
  address = "127.0.0.1:8500"
}

telemetry {
  collection_interval = "1s"
  disable_hostname = false
  prometheus_metrics = true
  publish_allocation_metrics = true
  publish_node_metrics = true
}
EOF

# Create Nomad systemd service
cat > /etc/systemd/system/nomad.service <<EOF
[Unit]
Description=Nomad
Documentation=https://nomadproject.io/docs/
Wants=network-online.target
After=network-online.target consul.service

[Service]
ExecReload=/bin/kill -HUP \$MAINPID
ExecStart=/usr/local/bin/nomad agent -config /etc/nomad.d
KillMode=process
KillSignal=SIGINT
LimitNOFILE=infinity
LimitNPROC=infinity
Restart=on-failure
RestartSec=2
StartLimitBurst=3
TasksMax=infinity

[Install]
WantedBy=multi-user.target
EOF

# Start Nomad
systemctl daemon-reload
systemctl enable nomad
systemctl start nomad

# Wait for Nomad to be ready
sleep 10

echo "Nomad Server installation completed!"
echo "Nomad UI: http://$${PUBLIC_IP}:4646"
echo "Consul UI: http://$${PUBLIC_IP}:8500"