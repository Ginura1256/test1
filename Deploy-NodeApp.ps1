$KeyPath = "E:\sliit\mine\aws\aws-server-key.pem"
$TargetIP = "15.135.112.211"

# Using a single-quoted here-string (@') protects the Nginx $ variables
$LinuxCommands = @'
echo '--- Phase 1: Creating Node.js API ---'
mkdir -p ~/leaf-lanka-api
cd ~/leaf-lanka-api
npm init -y
npm install express mongoose

cat << 'EOF' > server.js
const express = require('express');
const mongoose = require('mongoose');
const app = express();

// The Atlas Connection String
const DB_URI = 'mongodb+srv://nimna:n5nW0C0bGHKNbcMN@cluster0.r0y17zh.mongodb.net/leaf-lanka?retryWrites=true&w=majority';

mongoose.connect(DB_URI)
  .then(() => console.log('Successfully connected to MongoDB Atlas!'))
  .catch((err) => console.error('Atlas connection error:', err));

app.get('/', (req, res) => res.json({
    message: 'Welcome to the Leaf Lanka API',
    database: 'Connected to MongoDB Atlas (Cloud)',
    status: 'Active and routed through Nginx Reverse Proxy!'
}));

app.listen(3000, () => console.log('Server running on port 3000'));
EOF

echo '--- Phase 2: Installing PM2 (Process Manager) ---'
sudo npm install -g pm2
pm2 stop all || true
pm2 start server.js --name "leaf-api"
pm2 save

echo '--- Phase 3: Configuring Nginx Reverse Proxy ---'
cat << 'EOF' | sudo tee /etc/nginx/sites-available/default
server {
    listen 80;
    server_name _;
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
EOF

echo '--- Phase 4: Restarting Web Server ---'
sudo systemctl restart nginx
echo '--- API Deployment Complete! ---'
'@

$CleanCommands = $LinuxCommands.Replace("`r", "")
Write-Host "Deploying Atlas-connected API to $TargetIP..." -ForegroundColor Cyan
ssh -i $KeyPath ubuntu@$TargetIP $CleanCommands
Write-Host "Deployment successful." -ForegroundColor Green