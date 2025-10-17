#!/bin/bash
yum update -y
# Install Node.js
curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
yum install -y nodejs git amazon-cloudwatch-agent

# Create demo Node.js app
mkdir -p /home/ec2-user/app
cat > /home/ec2-user/app/app.js <<'EOF'
const http = require('http');
const os = require('os');
const server = http.createServer((req,res) => {
  const body = `Hello from CodTech Task 2 - chaman2025 - ${new Date().toISOString()} - Host: ${os.hostname()}\n`;
  console.log(body);
  res.writeHead(200, {'Content-Type':'text/plain'});
  res.end(body);
});
server.listen(80, () => console.log('Server started on port 80'));
EOF

cat > /home/ec2-user/app/package.json <<'EOF'
{
  "name": "codtech-task2",
  "version": "1.0.0",
  "scripts": {"start": "node app.js"}
}
EOF

# Systemd service
cat > /etc/systemd/system/codtech-app.service <<'EOF'
[Unit]
Description=CodTech Demo Node App
After=network.target

[Service]
ExecStart=/usr/bin/node /home/ec2-user/app/app.js
Restart=always
User=ec2-user

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable codtech-app
systemctl start codtech-app

# CloudWatch agent config
cat > /opt/aws/amazon-cloudwatch-agent/bin/config.json <<'EOF'
{
  "agent": {"metrics_collection_interval": 60},
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/messages",
            "log_group_name": "/var/log/messages",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  },
  "metrics": {
    "append_dimensions": {"InstanceId": "${aws:InstanceId}"},
    "metrics_collected": {
      "mem": {"measurement": ["mem_used_percent"], "metrics_collection_interval": 60}
    }
  }
}
EOF

/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
 -a fetch-config -m ec2 -c file:/opt/aws/amazon-cloudwatch-agent/bin/config.json -s
