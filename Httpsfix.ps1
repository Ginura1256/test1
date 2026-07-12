$KeyPath = "E:\sliit\mine\aws\aws-server-key.pem"
$TargetIP = "15.135.112.211" 

$LinuxCommands = @'
# Ensure HTTPS is allowed through the firewall
sudo ufw allow 'Nginx Full'
sudo ufw allow 443/tcp

# Verify Nginx configuration and restart
sudo nginx -t
sudo systemctl restart nginx
'@

$CleanCommands = $LinuxCommands.Replace("`r", "")
ssh -i $KeyPath ubuntu@$TargetIP $CleanCommands