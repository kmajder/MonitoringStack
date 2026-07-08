# Grafana + Prometheus AWS Monitoring Stack (Terraform & Ansible)

This project automates the deployment of a monitoring stack on AWS. It uses Terraform to provision the infrastructure and Ansible to install and configure the software. Credentials in repository are only for test purposes.

The entire stack runs in Docker Compose on a single `t3.small` instance and includes:
- **Nginx** (web server and exposes `/stub_status` metrics)
- **Prometheus** (metrics scraper/database)
- **Grafana** (visualization with pre-configured dashboards)
- **Nginx Prometheus Exporter** (converts Nginx metrics for Prometheus)
- **Blackbox Exporter** (monitors HTTP status and SSL certificate expiration)

---

## 1. Infrastructure Provisioning (AWS)

Prerequisites: `terraform` installed and AWS credentials configured.

1. **Generate an SSH key**
   ```bash
   ssh-keygen -t rsa -b 4096 -f ~/.ssh/monitoring_key
   ```

2. Go to the terraform directory:
   ```bash
   cd terraform
   ```

3. Initialize Terraform:
   ```bash
   terraform init
   ```

4. Apply the configuration (pass your public SSH key path so AWS can inject it into the instance):
   ```bash
   terraform apply -var="public_key=$(cat ~/.ssh/monitoring_key.pub)"
   ```

5. Once finished, Terraform will output the `instance_public_ip`. Save this IP address for the next step.

---

## 2. Software Installation (Ansible)

With the EC2 instance up and running, use Ansible to install Docker and start the monitoring stack.

1. **Generate a test SSL certificate (Self-Signed) for Nginx**
   Before running Ansible, generate a test SSL key locally. Ansible will copy it to the server automatically. Nginx is already configured to use it on port 443. Run this from the root `ansible` directory:
   ```bash
   cd ../ansible
   mkdir -p roles/monitoring/files/certs
   openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout roles/monitoring/files/certs/nginx.key -out roles/monitoring/files/certs/nginx.crt -subj "/CN=localhost"
   ```

2. Create an `inventory.ini` file and paste the IP address provided by Terraform:
   ```ini
   [monitoring]
   YOUR_INSTANCE_IP_HERE
   ```

3. Run the playbook (using the private key corresponding to the public one you gave to Terraform):
   ```bash
   ansible-playbook -i inventory.ini playbook.yml --private-key ~/.ssh/monitoring_key
   ```

---

## 3. Accessing the Stack

Once Ansible finishes, everything is accessible via the EC2 instance's IP:

- **Grafana**: `http://<INSTANCE_IP>:3000`
  * Login: `admin`
  * Password: `admin`
  * Dashboards for Nginx and Blackbox are already provisioned.
- **Prometheus**: `http://<INSTANCE_IP>:9090`
- **Nginx (Main page)**: `http://<INSTANCE_IP>` or `https://<INSTANCE_IP>`
