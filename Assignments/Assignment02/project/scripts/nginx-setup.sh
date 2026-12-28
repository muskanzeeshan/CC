
#!/bin/bash

dnf update -y
dnf install -y nginx openssl curl

systemctl enable nginx

# Get public IP using IMDSv2
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-ipv4)

# Create SSL certificate
mkdir -p /etc/nginx/ssl

openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout /etc/nginx/ssl/nginx.key \
  -out /etc/nginx/ssl/nginx.crt \
  -subj "/CN=$PUBLIC_IP" \
  -addext "subjectAltName=IP:$PUBLIC_IP"

chmod 600 /etc/nginx/ssl/nginx.key

# Create cache directory
mkdir -p /var/cache/nginx/proxy_cache
chown -R nginx:nginx /var/cache/nginx

# Create Nginx configuration
cat > /etc/nginx/conf.d/assignment.conf <<'EOF'
proxy_cache_path /var/cache/nginx/proxy_cache
    levels=1:2
    keys_zone=backend_cache:10m
    max_size=100m
    inactive=60m;

upstream backend_servers {
    server 127.0.0.1:8081;
    server 127.0.0.1:8082;
    server 127.0.0.1:8083 backup;
}

server {
    listen 80;
    server_name _;

    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name _;

    ssl_certificate /etc/nginx/ssl/nginx.crt;
    ssl_certificate_key /etc/nginx/ssl/nginx.key;

    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    location = /health {
        access_log off;
        default_type text/plain;
        return 200 "Nginx is healthy\n";
    }

    location = / {
        root /usr/share/nginx/html;
        index index.html;
    }

    location /backend-check {
        proxy_pass http://backend_servers;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;

        proxy_cache backend_cache;
        proxy_cache_valid 200 10m;
        add_header X-Cache-Status $upstream_cache_status;
    }
}
EOF

# Create a default welcome page
cat > /usr/share/nginx/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Assignment 02</title>
</head>
<body>
    <h1>Multi-Tier Web Stack</h1>
    <h2>Nginx Reverse Proxy Server</h2>
    <p>Nginx is installed and running successfully.</p>
</body>
</html>
EOF

nginx -t
systemctl restart nginx
