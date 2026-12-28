#!/bin/bash
dnf update -y
dnf install -y httpd

SERVER_NAME="${server_name}"
SERVER_ROLE="${server_role}"

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Backend Server</title>
</head>
<body>
    <h1>Assignment 02 - Multi-Tier Web Stack</h1>
    <h2>Server: $SERVER_NAME</h2>
    <h3>Role: $SERVER_ROLE</h3>
    <p>Apache backend server is running successfully.</p>
</body>
</html>
EOF

systemctl enable httpd
systemctl start httpd
