cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Fuyutsuki: ping ujung lain tiap link router<->router
echo "== ping Gendo (192.226.4.145)"; ping -c 2 -W 1 192.226.4.145
echo "== ping Maya (192.226.4.126)"; ping -c 2 -W 1 192.226.4.126
echo "== ping Toji (192.226.4.154)"; ping -c 2 -W 1 192.226.4.154
EOF
