cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Rei: ping ujung lain tiap link router<->router
echo "== ping Yui (192.226.4.109)"; ping -c 2 -W 1 192.226.4.109
EOF
