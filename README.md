# Nomad Cluster Deployment on AWS

This project demonstrates the deployment of a secure, scalable HashiCorp Nomad cluster on AWS using Infrastructure as Code (Terraform).

##  Architecture

The infrastructure consists of:

- **1 Nomad Server** - Manages the cluster and schedules jobs
- **1 Nomad Client** - Executes containerized workloads
- **Consul** - Service discovery and health checking
- **Docker** - Container runtime for workloads
- **VPC with public/private subnets** - Network isolation
- **Security Groups** - Controlled access to services

### Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                      AWS VPC (10.0.0.0/16)              │
│  ┌────────────────────────────────────────────────────┐ │
│  │           Public Subnet (10.0.1.0/24)              │ │
│  │                                                     │ │
│  │  ┌──────────────────┐      ┌──────────────────┐   │ │
│  │  │  Nomad Server    │      │  Nomad Client    │   │ │
│  │  │  + Consul Server │      │  + Consul Client │   │ │
│  │  │  Port: 4646      │      │  + Docker        │   │ │
│  │  │  (UI + API)      │      │  Port: 8080      │   │ │
│  │  └──────────────────┘      └──────────────────┘   │ │
│  │                                                     │ │
│  └────────────────────────────────────────────────────┘ │
│                                                          │
│  Internet Gateway ←→ NAT Gateway                        │
└─────────────────────────────────────────────────────────┘
```

## 📋 Prerequisites

- AWS Account with appropriate permissions
- AWS CLI configured
- Terraform >= 1.0
- SSH client
- Git

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd nomad-cluster-aws
```

### 2. Configure Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

Update the following variables with your information:
- `my_ip` - Your public IP address (for UI access)
- `ssh_allowed_cidr` - Your IP for SSH access
- `aws_region` - Your preferred AWS region

### 3. Generate SSH Key Pair

```bash
cd ../scripts
ssh-keygen -t rsa -b 4096 -f nomad-key -N ""
chmod 600 nomad-key
cd ../terraform
```

### 4. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Review the deployment plan
terraform plan

# Deploy the infrastructure
terraform apply
```

The deployment takes approximately 5-10 minutes.

### 5. Access Nomad UI

After deployment completes, you'll see outputs including:

```
nomad_ui_url = "http://X.X.X.X:4646"
nomad_server_public_ip = "X.X.X.X"
```

#### Option A: Direct Access (if security group allows)
Open `http://<nomad_server_public_ip>:4646/ui` in your browser.

#### Option B: SSH Tunnel (recommended)
```bash
ssh -i scripts/nomad-key -L 8080:localhost:4646 ubuntu@<nomad_server_public_ip>
```

Then access: `http://localhost:8080/ui`

### 6. Verify Cluster

SSH into the Nomad server:

```bash
ssh -i scripts/nomad-key ubuntu@<nomad_server_public_ip>
```

Check cluster status:

```bash
# Check server members
nomad server members

# Check client nodes
nomad node status

# Check Consul cluster
consul members
```

## 📦 Deploy Sample Application

### Deploy Hello-World Application

```bash
# From your local machine, copy the job file
scp -i scripts/nomad-key nomad-jobs/hello-world.nomad ubuntu@<nomad_server_ip>:/tmp/

# SSH into the server
ssh -i scripts/nomad-key ubuntu@<nomad_server_ip>

# Deploy the job
nomad job run /tmp/hello-world.nomad

# Check job status
nomad job status hello-world

# View allocations
nomad alloc status <allocation-id>
```

### Access the Application

The hello-world application runs on port 8080 of the client node:

```
http://<nomad_client_public_ip>:8080
```

## 🔧 Configuration Details

### Terraform Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `aws_region` | AWS region for deployment | `us-east-1` |
| `vpc_cidr` | VPC CIDR block | `10.0.0.0/16` |
| `nomad_server_instance_type` | EC2 instance type for server | `t3.small` |
| `nomad_client_instance_type` | EC2 instance type for client | `t3.small` |
| `nomad_client_count` | Number of client nodes | `1` |
| `nomad_version` | Nomad version to install | `1.7.3` |
| `consul_version` | Consul version to install | `1.17.1` |
| `my_ip` | Your IP for UI access | `0.0.0.0/0` |
| `ssh_allowed_cidr` | CIDR for SSH access | `0.0.0.0/0` |

### Security Groups

#### Nomad Server Security Group
- **Port 22**: SSH access
- **Port 4646**: Nomad HTTP API/UI
- **Port 4647**: Nomad RPC
- **Port 4648**: Nomad Serf (TCP/UDP)
- **Port 8500**: Consul HTTP API
- **Port 8300**: Consul Server RPC
- **Port 8301**: Consul Serf LAN (TCP/UDP)

#### Nomad Client Security Group
- **Port 22**: SSH access
- **Port 4646-4648**: Nomad communication
- **Port 8301**: Consul Serf
- **Port 8080**: Sample application
- **Port 20000-32000**: Dynamic port range for tasks

## 📂 Project Structure

```
nomad-cluster-aws/
├── terraform/
│   ├── main.tf                    # Main infrastructure definition
│   ├── variables.tf               # Input variables
│   ├── outputs.tf                 # Output values
│   ├── providers.tf               # Provider configuration
│   ├── terraform.tfvars.example   # Example variables
│   └── security_group_update.tf   # Security group rules
├── scripts/
│   ├── install-nomad-server.sh    # Server installation script
│   ├── install-nomad-client.sh    # Client installation script
│   ├── nomad-key                  # SSH private key (generated)
│   └── nomad-key.pub              # SSH public key (generated)
├── nomad-jobs/
│   └── hello-world.nomad          # Sample Nomad job
├── .gitignore                     # Git ignore rules
└── README.md                      # This file
```

## 🎯 Design Choices

### Infrastructure as Code
- **Terraform** chosen for its AWS provider maturity and declarative syntax
- Modular design allows easy scaling (increase `nomad_client_count`)
- State management can be moved to S3 for team collaboration

### Networking
- **Public subnets** for simplified access during development
- **NAT Gateway** for secure outbound internet access from private resources
- **Security Groups** provide fine-grained access control

### Service Discovery
- **Consul** integrated for automatic service discovery
- Nomad automatically registers tasks with Consul
- Enables health checking and service mesh capabilities

### Container Runtime
- **Docker** chosen for wide compatibility and ecosystem
- Pre-installed on all client nodes
- Configured to allow privileged containers for flexibility

## 🔐 Security Best Practices

1. **Restrict IP Access**: Always set `my_ip` and `ssh_allowed_cidr` to your specific IP
2. **SSH Keys**: Never commit `nomad-key` to version control (already in .gitignore)
3. **Security Groups**: Minimal required ports exposed
4. **IAM Roles**: EC2 instances use IAM roles, not access keys
5. **Updates**: Keep Nomad/Consul versions updated

## 🔄 Scaling the Cluster

To add more client nodes:

```bash
cd terraform
nano terraform.tfvars
# Change: nomad_client_count = 3

terraform apply
```

To add more server nodes (for HA):

1. Update `server_count` variable in `main.tf`
2. Modify bootstrap_expect in server configuration
3. Apply changes with `terraform apply`

## 📊 Monitoring (Bonus)

Nomad includes built-in telemetry:

- Metrics available at: `http://<server-ip>:4646/v1/metrics`
- Prometheus format enabled
- CloudWatch integration possible via AWS provider

## 🧹 Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy
```

Type `yes` when prompted. This will remove all AWS resources created by Terraform.

## 📝 Outputs Reference

After deployment, Terraform provides these outputs:

- `nomad_server_public_ip` - Public IP of Nomad server
- `nomad_client_public_ips` - Public IPs of client nodes
- `nomad_ui_url` - Direct URL to Nomad UI
- `ssh_command_server` - SSH command for server
- `ssh_command_clients` - SSH commands for clients
- `vpc_id` - VPC identifier

## 🐛 Troubleshooting

### Nomad UI Not Accessible
1. Check security group allows your IP on port 4646
2. Use SSH tunnel as alternative
3. Verify Nomad service is running: `sudo systemctl status nomad`

### Job Won't Start
1. Check client nodes are connected: `nomad node status`
2. View allocation logs: `nomad alloc logs <alloc-id>`
3. Check Docker is running: `sudo systemctl status docker`

### Consul Issues
1. Check Consul members: `consul members`
2. View Consul logs: `sudo journalctl -u consul -f`
3. Verify network connectivity between nodes

## 📚 Additional Resources

- [Nomad Documentation](https://www.nomadproject.io/docs)
- [Consul Documentation](https://www.consul.io/docs)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

## 👨‍💻 Author

**Pradeep Verma**

## 📄 License

This project is provided as-is for educational and testing purposes.

---

**Note**: This is a development/testing setup. For production use, implement additional security measures, monitoring, backup strategies, and high availability configurations.