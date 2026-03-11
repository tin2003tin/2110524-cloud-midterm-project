#!/bin/bash


# Add second SSH key
sudo mkdir -p /home/ubuntu/.ssh

echo "${second_ssh_key}" | sudo tee -a /home/ubuntu/.ssh/authorized_keys

sudo chown -R ubuntu:ubuntu /home/ubuntu/.ssh
sudo chmod 700 /home/ubuntu/.ssh
sudo chmod 600 /home/ubuntu/.ssh/authorized_keys

# Update and install dependencies
sudo apt update && sudo apt upgrade -y
sudo apt install -y apache2 unzip php8.3 php8.3-cli php8.3-common php8.3-mysql php8.3-xml php8.3-gd php8.3-curl php8.3-mbstring php8.3-zip libapache2-mod-php8.3 mariadb-client

# Prepare web directory
sudo mkdir -p /var/www/html
cd /var/www/html

# Download and extract WordPress if missing
if [ ! -f /var/www/html/wp-config.php ]; then
    sudo curl -O https://wordpress.org/latest.zip
    sudo unzip -o latest.zip
    sudo mv wordpress/* .
    sudo rm -rf wordpress latest.zip
fi

# Set permissions
sudo chown -R www-data:www-data /var/www/html
sudo chmod -R 755 /var/www/html

# Fix WP-CLI cache permission
sudo mkdir -p /var/www/.wp-cli
sudo chown -R www-data:www-data /var/www/.wp-cli

# Configure Apache Virtual Host
sudo tee /etc/apache2/sites-available/wordpress.conf > /dev/null << EOF
<VirtualHost *:80>
    DocumentRoot /var/www/html
    <Directory /var/www/html>
        AllowOverride All
        Require all granted
    </Directory>
    ErrorLog /var/log/apache2/error.log
    CustomLog /var/log/apache2/access.log combined
</VirtualHost>
EOF

# Enable Apache modules
sudo a2ensite wordpress
sudo a2enmod rewrite
sudo systemctl restart apache2

# Install WP-CLI if not installed
if ! command -v wp &> /dev/null
then
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
chmod +x wp-cli.phar
sudo mv wp-cli.phar /usr/local/bin/wp
fi

# Create wp-config.php if missing
cd /var/www/html

if [ ! -f wp-config.php ]; then
cat > wp-config.php << EOF
<?php
define( 'DB_NAME', '${db_name}' );
define( 'DB_USER', '${db_user}' );
define( 'DB_PASSWORD', '${db_pass}' );
define( 'DB_HOST', '${db_host}' );
define( 'DB_CHARSET', 'utf8' );
define( 'DB_COLLATE', '' );

define( 'AUTH_KEY',         '$(openssl rand -base64 64)' );
define( 'SECURE_AUTH_KEY',  '$(openssl rand -base64 64)' );
define( 'LOGGED_IN_KEY',    '$(openssl rand -base64 64)' );
define( 'NONCE_KEY',        '$(openssl rand -base64 64)' );
define( 'AUTH_SALT',        '$(openssl rand -base64 64)' );
define( 'SECURE_AUTH_SALT', '$(openssl rand -base64 64)' );
define( 'LOGGED_IN_SALT',   '$(openssl rand -base64 64)' );
define( 'NONCE_SALT',       '$(openssl rand -base64 64)' );

\$table_prefix = 'wp_';

define( 'WP_DEBUG', false );

define( 'AS3CF_SETTINGS', serialize( array(
    'provider' => 'aws',
    'access-key-id' => '${s3_access_key}',
    'secret-access-key' => '${s3_secret_key}',
    'bucket' => '${s3_bucket}',
    'region' => '${s3_region}',
    'copy-to-s3' => true,
    'serve-from-s3' => true,
) ) );

if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}

require_once ABSPATH . 'wp-settings.php';
EOF
fi


# WordPress installation / enforcement logic

if ! sudo -u www-data wp core is-installed --path=/var/www/html; then

sudo -u www-data wp core install \
--url="http://${public_ip}" \
--admin_user="${admin_user}" \
--admin_password="${admin_pass}" \
--admin_email="example@example.com" \
--title="Cloud" \
--skip-email \
--locale=en_US \
--path=/var/www/html

else

# Ensure site URL stays correct
sudo -u www-data wp option update siteurl "http://${public_ip}" --path=/var/www/html
sudo -u www-data wp option update home "http://${public_ip}" --path=/var/www/html
sudo -u www-data wp option update blogname "Cloud" --path=/var/www/html

# Ensure admin user exists
if ! sudo -u www-data wp user get ${admin_user} --field=ID --path=/var/www/html > /dev/null 2>&1; then
sudo -u www-data wp user create ${admin_user} example@example.com \
--role=administrator \
--user_pass="${admin_pass}" \
--path=/var/www/html
fi

fi


# Install plugin if missing
if ! sudo -u www-data wp plugin is-installed amazon-s3-and-cloudfront --path=/var/www/html; then
sudo -u www-data wp plugin install amazon-s3-and-cloudfront --activate --path=/var/www/html
fi


# Restart Apache
sudo systemctl enable apache2
sudo systemctl restart apache2

echo "WordPress installation completed"
