cat > soal_2_2.sh << 'EOF'
#!/bin/bash
# Soal 2 - Ritsuko: ping ujung lain tiap link router<->router
echo "== ping Asuka (192.226.4.141)"; ping -c 2 -W 1 192.226.4.141
EOF
