#!/bin/bash -xe

#This bootstrap is to install packages for the ami build

#set -ex

exec > >(tee /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

# LOGFILE="/tmp/clixx_bootstrap.log"
# exec > >(tee -a $LOGFILE) 2>&1

echo "Installing important packages....."

# ==================================================================
# Install required packages
# ==================================================================
dnf update -y
dnf install -y git httpd amazon-efs-utils nfs-utils
sudo dnf install mariadb105 -y
dnf install -y php8.2 php8.2-cli php8.2-common php8.2-mysqlnd php8.2-pdo php8.2-xml php8.2-mbstring php8.2-gd php8.2-opcache
echo "Base packages successfully installed....."

# ==================================================================
# Set correct /var/www permissions for WordPress
# ==================================================================
echo "Setting permissions..."
usermod -a -G apache ec2-user
chown -R ec2-user:apache /var/www
find /var/www -type d -exec chmod 2775 {} \;
find /var/www -type f -exec chmod 0664 {} \;

# Allow WordPress permalinks
echo "Configuring Apache..."
sed -i 's/AllowOverride None/AllowOverride All/' /etc/httpd/conf/httpd.conf


# ==================================================================
#Enable Apache and PHP
# ==================================================================
systemctl enable httpd
echo "Package installation complete..."