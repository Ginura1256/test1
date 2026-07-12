$KeyPath = "E:\sliit\mine\aws\aws-server-key.pem"
$TargetIP = "15.135.112.211" 

$LinuxCommands = @'
echo '--- Phase 1: Installing Certbot ---'
sudo apt-get update -y
sudo apt-get install -y certbot python3-certbot-nginx

echo '--- Phase 2: Generating SSL Certificate ---'
# Note: You will need a domain name (like medamidula.com) 
# for this to work. If you are just using the IP address, 
# standard browsers won't issue a public SSL certificate.
sudo certbot --nginx -d 15.135.112.211 --non-interactive --agree-tos -m your-email@example.com

echo '--- Phase 3: Setup Complete! ---'
'@

$CleanCommands = $LinuxCommands.Replace("`r", "")
ssh -i $KeyPath ubuntu@$TargetIP $CleanCommands
