#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=================================================="
echo "🚀 Starting Simple Storage Server Deployment..."
echo "=================================================="

# 1. Update packages and install dependencies
echo "📦 Updating system packages..."
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg

# 2. Add Docker's official GPG key
echo "🔑 Adding Docker GPG key..."
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://docker.com | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg --yes
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# 3. Add the repository to Apt sources
echo "📝 Adding Docker repository..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://docker.com \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 4. Install Docker Engine and Compose plugin
echo "🐳 Installing Docker..."
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 5. Create storage and configuration directories
echo "📁 Creating application directories..."
mkdir -p ~/hfs-storage/files ~/hfs-storage/data

# 6. Generate the docker-compose.yml file
echo "📄 Generating docker-compose.yml..."
cat << 'EOF' > ~/hfs-storage/docker-compose.yml
services:
  hfs:
    image: reiner/hfs
    container_name: simple-hfs-server
    restart: unless-stopped
    ports:
      - "8080:80"
    volumes:
      - ~/hfs-storage/files:/files
      - ~/hfs-storage/data:/data
    environment:
      - PUID=1000
      - PGID=1000
EOF

# 7. Deploy the container
echo "🚢 Launching the HFS container..."
cd ~/hfs-storage
sudo docker compose up -d

echo "=================================================="
echo "✅ Deployment Successful!"
echo "🌐 Access your storage at: http://$(curl -s ifconfig.me):8080"
echo "📂 Upload files directly to: ~/hfs-storage/files"
echo "=================================================="
