$KeyPath = "E:\sliit\mine\aws\aws-server-key.pem"
$TargetIP = "15.135.112.211" 

$LinuxCommands = @'
cd ~/leaf-lanka-api

# This command updates your server.js to use /api/
sed -i "s|app.get('/',|app.get('/api/',|" server.js

# Restart the application to apply the change
pm2 restart leaf-api
echo '--- API route updated to /api/ ---'
'@

$CleanCommands = $LinuxCommands.Replace("`r", "")
ssh -i $KeyPath ubuntu@$TargetIP $CleanCommands