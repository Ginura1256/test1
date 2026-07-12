$KeyPath = "E:\sliit\mine\aws\aws-server-key.pem"
$TargetIP = "15.135.112.211"

$LinuxCommands = @"
echo '--- Phase 1: Updating System Packages ---'
sudo apt-get update -y && sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y -q

echo '--- Phase 2: Installing Node.js (v20) ---'
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs

echo '--- Phase 3: Installing Nginx Web Server ---'
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y nginx

echo '--- Phase 4: Configuring UFW Firewall ---'
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw --force enable

echo '--- Provisioning Complete! ---'
echo 'Node Version:' && node -v
echo 'NPM Version:' && npm -v
"@

$CleanCommands = $LinuxCommands.Replace("`r", "")
Write-Host "Initiating remote provisioning on $TargetIP..." -ForegroundColor Cyan
ssh -i $KeyPath ubuntu@$TargetIP $CleanCommands
Write-Host "Deployment script finished." -ForegroundColor Green