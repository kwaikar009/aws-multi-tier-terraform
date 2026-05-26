#!/bin/bash
# userdata.sh

# Force apt to be completely silent and skip interactive choices
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

# Fix: Commented out the description line properly
# Waiting for the Internet (The Network Loop)
until ping -c 1 -W 1 8.8.8.8 >/dev/null 2>&1; do
  sleep 3
done

# Wait until the background automatic upgrades release the system lock
while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; do
  echo "Waiting for other apt processes to finish..."
  sleep 5
done

# Run installations with environment flags inherited (-E)
sudo -E apt-get update -y
sudo -E apt-get install nginx -y

# Start and enable Nginx service
sudo systemctl start nginx
sudo systemctl enable nginx

# Overwrite the default landing page with a dynamic variable injected by Terraform
echo "<h1>Hello from your Multi-Tier Web Server! Environment: ${environment_name}</h1>" | sudo tee /var/www/html/index.html
