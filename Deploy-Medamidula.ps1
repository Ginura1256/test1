$KeyPath = "E:\sliit\mine\aws\aws-server-key.pem"
$TargetIP = "15.135.112.211" 

$LinuxCommands = @'
echo '--- Phase 1: Building Static Files ---'
cd ~/Medamidula
npm install
npm run build

echo '--- Phase 2: Moving Files to Nginx Root ---'
# Create a folder for the site
sudo mkdir -p /var/www/medamidula
# Move the build output (usually in the 'dist' folder for Vite)
sudo cp -r dist/* /var/www/medamidula/

echo '--- Phase 3: Updating Nginx Configuration ---'
cat << 'EOF' | sudo tee /etc/nginx/sites-available/default
server {
    listen 80;
    server_name _;

    # Medamidula Static Site
    location / {
        root /var/www/medamidula;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    # Leaf Lanka API Proxy
    location /api/ {
        proxy_pass http://localhost:3000/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
    }
}
EOF

sudo systemctl restart nginx
echo '--- Deployment Complete! ---'
'@

$CleanCommands = $LinuxCommands.Replace("`r", "")
ssh -i $KeyPath ubuntu@$TargetIP $CleanCommands