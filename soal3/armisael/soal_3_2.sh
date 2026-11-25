cat > soal_3_2.sh << 'EOF'
#!/bin/bash
# Soal 3 - jalankan di Armisael: ping ke Lilith, Sachiel, Comm-Net
for t in 192.226.4.74 192.226.3.130 192.226.2.2; do
  echo "== ping $t"; ping -c 3 -W 1 "$t"
done
EOF
chmod +x soal_3_2.sh
./soal_3_2.sh
