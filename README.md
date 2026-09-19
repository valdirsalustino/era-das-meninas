# WooCommerce Docker Stack on Hetzner

This project contains the Infrastructure as Code (IaC) configuration to deploy a WooCommerce/WordPress online store on a Hetzner VPS using Docker Compose.

The stack utilizes Nginx Proxy Manager to route traffic and handle SSL certificates via Cloudflare, ensuring a secure and performant setup.

## Prerequisites
- A Hetzner VPS (e.g., CX22) running Ubuntu 24.04.
- Docker and Docker Compose installed on the server.
- A domain managed by Cloudflare.

## Setup Instructions

### 1. Clone this repository
Log in to your Hetzner server via SSH and clone this repository:
```bash
git clone <your-repo-url> era-das-meninas
cd era-das-meninas
```

### 2. Configure Environment Variables
Copy the example environment file and fill in your secure credentials:
```bash
cp .env.example .env
nano .env
```
Ensure you set strong passwords for both the WordPress database and the NPM database.

### 3. Point DNS in Cloudflare
1. Go to your Cloudflare dashboard and navigate to the DNS settings for your domain.
2. Add an `A` record pointing to your Hetzner VPS public IP address.
3. Ensure the proxy status is **Proxied (Orange Cloud)**.
4. Go to SSL/TLS settings and set the encryption mode to **Full (strict)**.

### 4. Bring up the stack
Start the Docker Compose stack in detached mode:
```bash
docker compose up -d
```

### 5. Access and Configure Nginx Proxy Manager
To configure your domain to route to the WordPress container, you need to access the Nginx Proxy Manager GUI. Since we prioritize security, the admin interface (port 81) is only bound to `127.0.0.1`.

You can access it by creating an SSH tunnel from your local machine:
```bash
ssh -L 8081:localhost:81 root@<your-vps-ip>
```
Then, open `http://localhost:8081` in your browser.
Default credentials for NPM:
- **Email:** admin@example.com
- **Password:** changeme

Once logged in:
1. Add a new **Proxy Host**.
2. **Domain Names:** yourdomain.com
3. **Scheme:** http
4. **Forward Hostname / IP:** `wordpress`
5. **Forward Port:** `80`
6. Go to the **SSL** tab, select "Request a new SSL Certificate", check "Force SSL", and agree to the terms.
7. Save. The proxy is now routing securely to your WordPress container!

### 6. Install WordPress & WooCommerce
Visit your domain (e.g., `https://yourdomain.com`). You should see the WordPress installation wizard. Follow the steps, and once in the admin dashboard, install the WooCommerce plugin.

## Backups
A basic backup script is provided in `scripts/backup.sh`. You can set up a cron job to run it periodically.
```bash
# Make the script executable
chmod +x scripts/backup.sh

# Edit crontab
crontab -e

# Example: Run backup every day at 3 AM
0 3 * * * /path/to/era-das-meninas/scripts/backup.sh
```
