$KeyPath = "E:\sliit\mine\aws\aws-server-key.pem"
$TargetIP = "15.135.112.211" 

$LinuxCommands = @'
echo '--- Overwriting server.js with correct /api/ routing ---'
cd ~/leaf-lanka-api

cat << 'EOF' > server.js
const express = require('express');
const mongoose = require('mongoose');
const app = express();

const DB_URI = 'mongodb+srv://nimna:n5nW0C0bGHKNbcMN@cluster0.r0y17zh.mongodb.net/leaf-lanka?retryWrites=true&w=majority';

mongoose.connect(DB_URI)
  .then(() => console.log('Successfully connected to MongoDB Atlas!'))
  .catch((err) => console.error('Atlas connection error:', err));

// Route defined with the /api/ prefix
app.get('/api/', (req, res) => res.json({
    message: 'Welcome to the Leaf Lanka API',
    database: 'Connected to MongoDB Atlas (Cloud)',
    status: 'Active and routed through Nginx Reverse Proxy!'
}));

app.listen(3000, () => console.log('Server running on port 3000'));
EOF

echo '--- Restarting PM2 process ---'
pm2 restart leaf-api
echo '--- Route fixed! ---'
'@

$CleanCommands = $LinuxCommands.Replace("`r", "")
ssh -i $KeyPath ubuntu@$TargetIP $CleanCommands