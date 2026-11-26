cat > soal_17_2.sh << 'EOF'
#!/bin/bash
apt-get update
apt-get install -y conntrack && conntrack -L -p tcp
EOF
chmod +x soal_17_2.sh
./soal_17_2.sh