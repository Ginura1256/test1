$KeyPath = "E:\sliit\mine\aws\aws-server-key.pem"
$TargetIP = "15.135.112.211" 

$LinuxCommands = @'
echo '--- Generating Self-Signed SSL Certificate ---'
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/nginx-selfsigned.key \
  -out /etc/ssl/certs/nginx-selfsigned.crt \
  -subj "/C=LK/ST=Western/L=Colombo/O=Medamidula/CN=15.135.112.211"

echo '--- Updating Nginx to use SSL ---'
cat << 'EOF' | sudo tee /etc/nginx/sites-available/default
server {
    listen 80;
    server_name 15.135.112.211;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name 15.135.112.211;
    ssl_certificate /etc/ssl/certs/nginx-selfsigned.crt;
    ssl_certificate_key /etc/ssl/private/nginx-selfsigned.key;

    location / {
        root /var/www/medamidula;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://localhost:3000/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
    }
}
EOF

sudo systemctl restart nginx
echo '--- SSL Enabled! ---'
'@

$CleanCommands = $LinuxCommands.Replace("`r", "")
ssh -i $KeyPath ubuntu@$TargetIP $CleanCommands