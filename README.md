# Jarkom-Modul-5-2026-K-30

| Nama | NRP |
| --- | --- |
| Yuan Banny Albyan | 5027241027 |
| Akbar Reyhan Fabian Susanto | 5027251053 |

---

## Struktur Repository

Script disusun per soal dan per node: `soalN/<node>/soal_N_<step>.sh`. Setiap file berbentuk
`cat > soal_N_<step>.sh << 'EOF' ... EOF`, jadi isi file cukup di-paste ke terminal node lalu dijalankan dengan `bash soal_N_<step>.sh`.
Semua script idempotent sehingga aman dijalankan berulang kali.

```
soal1/   vlsm.md, tree.txt
soal2/   <router>/soal_2_1.sh (IP + forwarding), soal_2_2.sh (ping link) | <end-pc>/soal_2_1.sh
soal3/   <router>/soal_3_1.sh (routing) | armisael/soal_3_2.sh (uji)
soal4/   gendo/soal_4_1.sh (NAT), soal_4_2.sh | armisael, lilith, semua-node (DNS + uji)
soal5/   gendo/soal_5_1.sh (gendo.sh final) | armisael/soal_5_1.sh
soal6/   <end-pc>/soal_6_1.sh
soal7/   magi-*/soal_7_1.sh | lilith/soal_7_1.sh
soal8/   pen-pen/soal_8_1.sh, tokyo3-core/soal_8_1.sh | lilith/soal_8_1.sh
soal9/   shigeru/soal_9_1.sh | lilith/soal_9_1.sh
soal10/  misato/soal_10_1.sh, gendo/soal_10_1.sh | unit-01/soal_10_1.sh
```

**Topology**

![](./assets/0-1-topology.png)

---

## 1. Pembagian IP dengan VLSM

Prefix kelompok adalah `192.226.0.0/16`. Terdapat 17 LAN (satu per router) dan 16 link antar-router.

Aturan perhitungan:
- Kebutuhan IP LAN = jumlah host + 1 (gateway router). Link antar-router membutuhkan 2 IP (`/30`).
- Prefix yang dipakai adalah prefix terkecil yang muat: `2^(32-prefix) - 2 >= kebutuhan`.
- Alokasi diurutkan dari subnet terbesar. Jika ukurannya sama, LAN didahulukan daripada link, lalu mengikuti urutan tabel. Link diurutkan sesuai urutan router anak di tabel host.
- Gateway adalah IP usable pertama. Node mendapat IP berikutnya sesuai urutan dari kiri ke kanan di gambar (Switch-Medic: Medic-Bay `.194`, Pen-Pen `.195`).

Total alamat yang terpakai adalah `192.226.0.0` sampai `192.226.4.171` (1188 alamat). Subnet bertanda ⭕ adalah jalur **Dummy-Plug → Armisael**.

### Tabel VLSM

| No | Subnet | Host | Butuh | Network | Prefix | Netmask | Gateway (1st) | Last usable | Broadcast | IP terpakai | Sisa |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Quarters (Switch-Quarters, gw Rei) | quarters=500 | 501 | 192.226.0.0 | /23 | 255.255.254.0 | 192.226.0.1 | 192.226.1.254 | 192.226.1.255 | 501 | 9 |
| 2 | Comm (Switch-Comm, gw Hikari) | comm-net=200 | 201 | 192.226.2.0 | /24 | 255.255.255.0 | 192.226.2.1 | 192.226.2.254 | 192.226.2.255 | 201 | 53 |
| 3 | Hangar (Switch-Hangar, gw Yui) | hangar-crew=100 | 101 | 192.226.3.0 | /25 | 255.255.255.128 | 192.226.3.1 | 192.226.3.126 | 192.226.3.127 | 101 | 25 |
| 4 | Bunker (Switch-Bunker, gw Kensuke) | sachiel=55 | 56 | 192.226.3.128 | /26 | 255.255.255.192 | 192.226.3.129 | 192.226.3.190 | 192.226.3.191 | 56 | 6 |
| 5 | Medic (Switch-Medic, gw Maya) | medic-bay=25, pen-pen=1 | 27 | 192.226.3.192 | /27 | 255.255.255.224 | 192.226.3.193 | 192.226.3.222 | 192.226.3.223 | 27 | 3 |
| 6 | Relay (Switch-Relay, gw Kaworu) | relay-node=25 | 26 | 192.226.3.224 | /27 | 255.255.255.224 | 192.226.3.225 | 192.226.3.254 | 192.226.3.255 | 26 | 4 |
| 7 | Garden (Switch-Garden, gw Shinji) | garden-staff=14 | 15 | 192.226.4.0 | /27 | 255.255.255.224 | 192.226.4.1 | 192.226.4.30 | 192.226.4.31 | 15 | 15 |
| 8 | Dock (Switch-Dock, gw Mari) | dock-crew=12 | 13 | 192.226.4.32 | /28 | 255.255.255.240 | 192.226.4.33 | 192.226.4.46 | 192.226.4.47 | 13 | 1 |
| 9 | Lab (Switch-Lab, gw Ritsuko) ⭕ | entry-plug=3, dummy-plug=2 | 6 | 192.226.4.48 | /29 | 255.255.255.248 | 192.226.4.49 | 192.226.4.54 | 192.226.4.55 | 6 | 0 |
| 10 | Terminal (Switch-Terminal, gw Fuyutsuki) | magi-casper=1, magi-balthasar=1, magi-melchior=1 | 4 | 192.226.4.56 | /29 | 255.255.255.248 | 192.226.4.57 | 192.226.4.62 | 192.226.4.63 | 4 | 2 |
| 11 | Cage (Switch-Cage, gw Misato) | unit-01=1, unit-02=1, unit-00=1 | 4 | 192.226.4.64 | /29 | 255.255.255.248 | 192.226.4.65 | 192.226.4.70 | 192.226.4.71 | 4 | 2 |
| 12 | Dogma (Switch-Dogma, gw Toji) | lilith=1, adam=1 | 3 | 192.226.4.72 | /29 | 255.255.255.248 | 192.226.4.73 | 192.226.4.78 | 192.226.4.79 | 3 | 3 |
| 13 | Monolith (Switch-Monolith, gw Shigeru) ⭕ | zeruel=1, armisael=1 | 3 | 192.226.4.80 | /29 | 255.255.255.248 | 192.226.4.81 | 192.226.4.86 | 192.226.4.87 | 3 | 3 |
| 14 | Radar (Switch-Radar, gw Makoto) | radar-array=4 | 5 | 192.226.4.88 | /29 | 255.255.255.248 | 192.226.4.89 | 192.226.4.94 | 192.226.4.95 | 5 | 1 |
| 15 | Archive (Switch-Archive, gw Asuka) | archive-vault=1 | 2 | 192.226.4.96 | /30 | 255.255.255.252 | 192.226.4.97 | 192.226.4.98 | 192.226.4.99 | 2 | 0 |
| 16 | Intel (Switch-Intel, gw Kaji) | spy=1 | 2 | 192.226.4.100 | /30 | 255.255.255.252 | 192.226.4.101 | 192.226.4.102 | 192.226.4.103 | 2 | 0 |
| 17 | Cmd (Switch-Cmd, gw Gendo) | tokyo3-core=1 | 2 | 192.226.4.104 | /30 | 255.255.255.252 | 192.226.4.105 | 192.226.4.106 | 192.226.4.107 | 2 | 0 |
| 18 | Link Yui-Rei | 2 router | 2 | 192.226.4.108 | /30 | 255.255.255.252 | 192.226.4.109 | 192.226.4.110 | 192.226.4.111 | 2 | 0 |
| 19 | Link Gendo-Hikari | 2 router | 2 | 192.226.4.112 | /30 | 255.255.255.252 | 192.226.4.113 | 192.226.4.114 | 192.226.4.115 | 2 | 0 |
| 20 | Link Gendo-Yui | 2 router | 2 | 192.226.4.116 | /30 | 255.255.255.252 | 192.226.4.117 | 192.226.4.118 | 192.226.4.119 | 2 | 0 |
| 21 | Link Asuka-Kensuke | 2 router | 2 | 192.226.4.120 | /30 | 255.255.255.252 | 192.226.4.121 | 192.226.4.122 | 192.226.4.123 | 2 | 0 |
| 22 | Link Fuyutsuki-Maya | 2 router | 2 | 192.226.4.124 | /30 | 255.255.255.252 | 192.226.4.125 | 192.226.4.126 | 192.226.4.127 | 2 | 0 |
| 23 | Link Hikari-Kaworu | 2 router | 2 | 192.226.4.128 | /30 | 255.255.255.252 | 192.226.4.129 | 192.226.4.130 | 192.226.4.131 | 2 | 0 |
| 24 | Link Yui-Shinji | 2 router | 2 | 192.226.4.132 | /30 | 255.255.255.252 | 192.226.4.133 | 192.226.4.134 | 192.226.4.135 | 2 | 0 |
| 25 | Link Yui-Mari | 2 router | 2 | 192.226.4.136 | /30 | 255.255.255.252 | 192.226.4.137 | 192.226.4.138 | 192.226.4.139 | 2 | 0 |
| 26 | Link Asuka-Ritsuko ⭕ | 2 router | 2 | 192.226.4.140 | /30 | 255.255.255.252 | 192.226.4.141 | 192.226.4.142 | 192.226.4.143 | 2 | 0 |
| 27 | Link Gendo-Fuyutsuki | 2 router | 2 | 192.226.4.144 | /30 | 255.255.255.252 | 192.226.4.145 | 192.226.4.146 | 192.226.4.147 | 2 | 0 |
| 28 | Link Gendo-Misato | 2 router | 2 | 192.226.4.148 | /30 | 255.255.255.252 | 192.226.4.149 | 192.226.4.150 | 192.226.4.151 | 2 | 0 |
| 29 | Link Fuyutsuki-Toji | 2 router | 2 | 192.226.4.152 | /30 | 255.255.255.252 | 192.226.4.153 | 192.226.4.154 | 192.226.4.155 | 2 | 0 |
| 30 | Link Gendo-Shigeru ⭕ | 2 router | 2 | 192.226.4.156 | /30 | 255.255.255.252 | 192.226.4.157 | 192.226.4.158 | 192.226.4.159 | 2 | 0 |
| 31 | Link Shigeru-Makoto | 2 router | 2 | 192.226.4.160 | /30 | 255.255.255.252 | 192.226.4.161 | 192.226.4.162 | 192.226.4.163 | 2 | 0 |
| 32 | Link Gendo-Asuka ⭕ | 2 router | 2 | 192.226.4.164 | /30 | 255.255.255.252 | 192.226.4.165 | 192.226.4.166 | 192.226.4.167 | 2 | 0 |
| 33 | Link Gendo-Kaji | 2 router | 2 | 192.226.4.168 | /30 | 255.255.255.252 | 192.226.4.169 | 192.226.4.170 | 192.226.4.171 | 2 | 0 |

### Contoh Perhitungan: Switch-Bunker (Sachiel = 55 host)

1. Kebutuhan = 55 host + 1 gateway (Kensuke) = **56 IP**.
2. `/27` hanya menyediakan 2^5 - 2 = 30 IP (kurang), sedangkan `/26` menyediakan 2^6 - 2 = **62 IP** (cukup). Jadi prefix = `/26`, netmask `255.255.255.192`.
3. Alamat kosong berikutnya setelah Hangar (`192.226.3.0/25`) adalah `192.226.3.128`. Alamat ini kelipatan 64, sehingga valid untuk `/26`.
4. Network `192.226.3.128`, gateway `192.226.3.129` (Kensuke), Sachiel `192.226.3.130`, usable terakhir `192.226.3.190`, broadcast `192.226.3.191`.
5. IP terpakai 56, sisa 62 - 56 = **6**.

### Pohon IP

![](./assets/1-1-tree-vlsm.png)

<details>
<summary>Versi teks</summary>

```
192.226.0.0/16
├── 192.226.0.0/17
│   ├── 192.226.0.0/18
│   │   ├── 192.226.0.0/19
│   │   │   ├── 192.226.0.0/20
│   │   │   │   ├── 192.226.0.0/21
│   │   │   │   │   ├── 192.226.0.0/22
│   │   │   │   │   │   ├── 192.226.0.0/23  = Quarters
│   │   │   │   │   │   └── 192.226.2.0/23
│   │   │   │   │   │       ├── 192.226.2.0/24  = Comm
│   │   │   │   │   │       └── 192.226.3.0/24
│   │   │   │   │   │           ├── 192.226.3.0/25  = Hangar
│   │   │   │   │   │           └── 192.226.3.128/25
│   │   │   │   │   │               ├── 192.226.3.128/26  = Bunker
│   │   │   │   │   │               └── 192.226.3.192/26
│   │   │   │   │   │                   ├── 192.226.3.192/27  = Medic
│   │   │   │   │   │                   └── 192.226.3.224/27  = Relay
│   │   │   │   │   └── 192.226.4.0/22
│   │   │   │   │       ├── 192.226.4.0/23
│   │   │   │   │       │   ├── 192.226.4.0/24
│   │   │   │   │       │   │   ├── 192.226.4.0/25
│   │   │   │   │       │   │   │   ├── 192.226.4.0/26
│   │   │   │   │       │   │   │   │   ├── 192.226.4.0/27  = Garden
│   │   │   │   │       │   │   │   │   └── 192.226.4.32/27
│   │   │   │   │       │   │   │   │       ├── 192.226.4.32/28  = Dock
│   │   │   │   │       │   │   │   │       └── 192.226.4.48/28
│   │   │   │   │       │   │   │   │           ├── 192.226.4.48/29  = Lab   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │   │   │           └── 192.226.4.56/29  = Terminal
│   │   │   │   │       │   │   │   └── 192.226.4.64/26
│   │   │   │   │       │   │   │       ├── 192.226.4.64/27
│   │   │   │   │       │   │   │       │   ├── 192.226.4.64/28
│   │   │   │   │       │   │   │       │   │   ├── 192.226.4.64/29  = Cage
│   │   │   │   │       │   │   │       │   │   └── 192.226.4.72/29  = Dogma
│   │   │   │   │       │   │   │       │   └── 192.226.4.80/28
│   │   │   │   │       │   │   │       │       ├── 192.226.4.80/29  = Monolith   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │   │       │       └── 192.226.4.88/29  = Radar
│   │   │   │   │       │   │   │       └── 192.226.4.96/27
│   │   │   │   │       │   │   │           ├── 192.226.4.96/28
│   │   │   │   │       │   │   │           │   ├── 192.226.4.96/29
│   │   │   │   │       │   │   │           │   │   ├── 192.226.4.96/30  = Archive
│   │   │   │   │       │   │   │           │   │   └── 192.226.4.100/30  = Intel
│   │   │   │   │       │   │   │           │   └── 192.226.4.104/29
│   │   │   │   │       │   │   │           │       ├── 192.226.4.104/30  = Cmd
│   │   │   │   │       │   │   │           │       └── 192.226.4.108/30  = Link Yui-Rei
│   │   │   │   │       │   │   │           └── 192.226.4.112/28
│   │   │   │   │       │   │   │               ├── 192.226.4.112/29
│   │   │   │   │       │   │   │               │   ├── 192.226.4.112/30  = Link Gendo-Hikari
│   │   │   │   │       │   │   │               │   └── 192.226.4.116/30  = Link Gendo-Yui
│   │   │   │   │       │   │   │               └── 192.226.4.120/29
│   │   │   │   │       │   │   │                   ├── 192.226.4.120/30  = Link Asuka-Kensuke
│   │   │   │   │       │   │   │                   └── 192.226.4.124/30  = Link Fuyutsuki-Maya
│   │   │   │   │       │   │   └── 192.226.4.128/25
│   │   │   │   │       │   │       ├── 192.226.4.128/26
│   │   │   │   │       │   │       │   ├── 192.226.4.128/27
│   │   │   │   │       │   │       │   │   ├── 192.226.4.128/28
│   │   │   │   │       │   │       │   │   │   ├── 192.226.4.128/29
│   │   │   │   │       │   │       │   │   │   │   ├── 192.226.4.128/30  = Link Hikari-Kaworu
│   │   │   │   │       │   │       │   │   │   │   └── 192.226.4.132/30  = Link Yui-Shinji
│   │   │   │   │       │   │       │   │   │   └── 192.226.4.136/29
│   │   │   │   │       │   │       │   │   │       ├── 192.226.4.136/30  = Link Yui-Mari
│   │   │   │   │       │   │       │   │   │       └── 192.226.4.140/30  = Link Asuka-Ritsuko   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │       │   │   └── 192.226.4.144/28
│   │   │   │   │       │   │       │   │       ├── 192.226.4.144/29
│   │   │   │   │       │   │       │   │       │   ├── 192.226.4.144/30  = Link Gendo-Fuyutsuki
│   │   │   │   │       │   │       │   │       │   └── 192.226.4.148/30  = Link Gendo-Misato
│   │   │   │   │       │   │       │   │       └── 192.226.4.152/29
│   │   │   │   │       │   │       │   │           ├── 192.226.4.152/30  = Link Fuyutsuki-Toji
│   │   │   │   │       │   │       │   │           └── 192.226.4.156/30  = Link Gendo-Shigeru   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │       │   └── 192.226.4.160/27
│   │   │   │   │       │   │       │       ├── 192.226.4.160/28
│   │   │   │   │       │   │       │       │   ├── 192.226.4.160/29
│   │   │   │   │       │   │       │       │   │   ├── 192.226.4.160/30  = Link Shigeru-Makoto
│   │   │   │   │       │   │       │       │   │   └── 192.226.4.164/30  = Link Gendo-Asuka   (( LINGKARAN: jalur Dummy-Plug -> Armisael ))
│   │   │   │   │       │   │       │       │   └── 192.226.4.168/29
│   │   │   │   │       │   │       │       │       ├── 192.226.4.168/30  = Link Gendo-Kaji
│   │   │   │   │       │   │       │       │       └── 192.226.4.172/30  (free)
│   │   │   │   │       │   │       │       └── 192.226.4.176/28  (free)
│   │   │   │   │       │   │       └── 192.226.4.192/26  (free)
│   │   │   │   │       │   └── 192.226.5.0/24  (free)
│   │   │   │   │       └── 192.226.6.0/23  (free)
│   │   │   │   └── 192.226.8.0/21  (free)
│   │   │   └── 192.226.16.0/20  (free)
│   │   └── 192.226.32.0/19  (free)
│   └── 192.226.64.0/18  (free)
└── 192.226.128.0/17  (free)
```
</details>

---

## 2. Konfigurasi IP Router dan Client

Semua node di-deploy sesuai topologi. Setiap `soal_2_1.sh` terlebih dahulu **membersihkan config lama** (IP, rute, iptables, dan `/etc/network/interfaces`), lalu memasang IP baru dan mengaktifkan `net.ipv4.ip_forward=1` di router.
Hanya Gendou yang terhubung ke NAT1 dan mendapat IP lewat DHCP. Karena image debinet tidak memiliki `dhclient`, DHCP dijalankan memakai busybox bawaan GNS3 (`/gns3/bin/busybox udhcpc`).

### Konfigurasi Interface Router

#### Gendou

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | NAT1 | DHCP |
| `eth1` | link ke Yui | `192.226.4.117/30` |
| `eth2` | link ke Hikari | `192.226.4.113/30` |
| `eth3` | link ke Asuka | `192.226.4.165/30` |
| `eth4` | link ke Kaji | `192.226.4.169/30` |
| `eth5` | link ke Misato | `192.226.4.149/30` |
| `eth6` | link ke Shigeru | `192.226.4.157/30` |
| `eth7` | link ke Fuyutsuki | `192.226.4.145/30` |
| `eth8` | Switch-Cmd | `192.226.4.105/30` |

#### Yui

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Gendo | `192.226.4.118/30` |
| `eth1` | Switch-Hangar | `192.226.3.1/25` |
| `eth2` | link ke Mari | `192.226.4.137/30` |
| `eth3` | link ke Rei | `192.226.4.109/30` |
| `eth4` | link ke Shinji | `192.226.4.133/30` |

#### Rei

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Yui | `192.226.4.110/30` |
| `eth1` | Switch-Quarters | `192.226.0.1/23` |

#### Shinji

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Yui | `192.226.4.134/30` |
| `eth1` | Switch-Garden | `192.226.4.1/27` |

#### Mari

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Yui | `192.226.4.138/30` |
| `eth1` | Switch-Dock | `192.226.4.33/28` |

#### Hikari

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Gendo | `192.226.4.114/30` |
| `eth1` | link ke Kaworu | `192.226.4.129/30` |
| `eth2` | Switch-Comm | `192.226.2.1/24` |

#### Kaworu

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Hikari | `192.226.4.130/30` |
| `eth1` | Switch-Relay | `192.226.3.225/27` |

#### Asuka

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Gendo | `192.226.4.166/30` |
| `eth1` | Switch-Archive | `192.226.4.97/30` |
| `eth2` | link ke Ritsuko | `192.226.4.141/30` |
| `eth3` | link ke Kensuke | `192.226.4.121/30` |

#### Kensuke

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Asuka | `192.226.4.122/30` |
| `eth1` | Switch-Bunker | `192.226.3.129/26` |

#### Ritsuko

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Asuka | `192.226.4.142/30` |
| `eth1` | Switch-Lab | `192.226.4.49/29` |

#### Kaji

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Gendo | `192.226.4.170/30` |
| `eth1` | Switch-Intel | `192.226.4.101/30` |

#### Misato

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Gendo | `192.226.4.150/30` |
| `eth1` | Switch-Cage | `192.226.4.65/29` |

#### Shigeru

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Gendo | `192.226.4.158/30` |
| `eth1` | Switch-Monolith | `192.226.4.81/29` |
| `eth2` | link ke Makoto | `192.226.4.161/30` |

#### Makoto

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Shigeru | `192.226.4.162/30` |
| `eth1` | Switch-Radar | `192.226.4.89/29` |

#### Fuyutsuki

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Gendo | `192.226.4.146/30` |
| `eth1` | Switch-Terminal | `192.226.4.57/29` |
| `eth2` | link ke Maya | `192.226.4.125/30` |
| `eth3` | link ke Toji | `192.226.4.153/30` |

#### Maya

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Fuyutsuki | `192.226.4.126/30` |
| `eth1` | Switch-Medic | `192.226.3.193/27` |

#### Toji

| Interface | Terhubung ke | IP |
|---|---|---|
| `eth0` | uplink ke Fuyutsuki | `192.226.4.154/30` |
| `eth1` | Switch-Dogma | `192.226.4.73/29` |

### Konfigurasi Client

#### Switch-Quarters

Switch-Quarters terhubung ke `eth1` pada Rei.

| Node | IP Address | Gateway |
|---|---|---|
| quarters | `192.226.0.2/23` | `192.226.0.1` |

#### Switch-Comm

Switch-Comm terhubung ke `eth2` pada Hikari.

| Node | IP Address | Gateway |
|---|---|---|
| comm-net | `192.226.2.2/24` | `192.226.2.1` |

#### Switch-Hangar

Switch-Hangar terhubung ke `eth1` pada Yui.

| Node | IP Address | Gateway |
|---|---|---|
| hangar-crew | `192.226.3.2/25` | `192.226.3.1` |

#### Switch-Bunker

Switch-Bunker terhubung ke `eth1` pada Kensuke.

| Node | IP Address | Gateway |
|---|---|---|
| sachiel | `192.226.3.130/26` | `192.226.3.129` |

#### Switch-Medic

Switch-Medic terhubung ke `eth1` pada Maya.

| Node | IP Address | Gateway |
|---|---|---|
| medic-bay | `192.226.3.194/27` | `192.226.3.193` |
| pen-pen | `192.226.3.195/27` | `192.226.3.193` |

#### Switch-Relay

Switch-Relay terhubung ke `eth1` pada Kaworu.

| Node | IP Address | Gateway |
|---|---|---|
| relay-node | `192.226.3.226/27` | `192.226.3.225` |

#### Switch-Garden

Switch-Garden terhubung ke `eth1` pada Shinji.

| Node | IP Address | Gateway |
|---|---|---|
| garden-staff | `192.226.4.2/27` | `192.226.4.1` |

#### Switch-Dock

Switch-Dock terhubung ke `eth1` pada Mari.

| Node | IP Address | Gateway |
|---|---|---|
| dock-crew | `192.226.4.34/28` | `192.226.4.33` |

#### Switch-Lab

Switch-Lab terhubung ke `eth1` pada Ritsuko.

| Node | IP Address | Gateway |
|---|---|---|
| entry-plug | `192.226.4.50/29` | `192.226.4.49` |
| dummy-plug | `192.226.4.51/29` | `192.226.4.49` |

#### Switch-Terminal

Switch-Terminal terhubung ke `eth1` pada Fuyutsuki.

| Node | IP Address | Gateway |
|---|---|---|
| magi-casper | `192.226.4.58/29` | `192.226.4.57` |
| magi-balthasar | `192.226.4.59/29` | `192.226.4.57` |
| magi-melchior | `192.226.4.60/29` | `192.226.4.57` |

#### Switch-Cage

Switch-Cage terhubung ke `eth1` pada Misato.

| Node | IP Address | Gateway |
|---|---|---|
| unit-01 | `192.226.4.66/29` | `192.226.4.65` |
| unit-02 | `192.226.4.67/29` | `192.226.4.65` |
| unit-00 | `192.226.4.68/29` | `192.226.4.65` |

#### Switch-Dogma

Switch-Dogma terhubung ke `eth1` pada Toji.

| Node | IP Address | Gateway |
|---|---|---|
| lilith | `192.226.4.74/29` | `192.226.4.73` |
| adam | `192.226.4.75/29` | `192.226.4.73` |

#### Switch-Monolith

Switch-Monolith terhubung ke `eth1` pada Shigeru.

| Node | IP Address | Gateway |
|---|---|---|
| zeruel | `192.226.4.82/29` | `192.226.4.81` |
| armisael | `192.226.4.83/29` | `192.226.4.81` |

#### Switch-Radar

Switch-Radar terhubung ke `eth1` pada Makoto.

| Node | IP Address | Gateway |
|---|---|---|
| radar-array | `192.226.4.90/29` | `192.226.4.89` |

#### Switch-Archive

Switch-Archive terhubung ke `eth1` pada Asuka.

| Node | IP Address | Gateway |
|---|---|---|
| archive-vault | `192.226.4.98/30` | `192.226.4.97` |

#### Switch-Intel

Switch-Intel terhubung ke `eth1` pada Kaji.

| Node | IP Address | Gateway |
|---|---|---|
| spy | `192.226.4.102/30` | `192.226.4.101` |

#### Switch-Cmd

Switch-Cmd terhubung ke `eth8` pada Gendou.

| Node | IP Address | Gateway |
|---|---|---|
| tokyo3-core | `192.226.4.106/30` | `192.226.4.105` |

**`ip -br a` di tiap router**

![](./assets/2-1-ip-br-router.png)

**Ping dua ujung link router ke router** (`soal_2_2.sh`)

![](./assets/2-2-ping-link.png)

---

## 3. Routing Statis

Router selain Gendou hanya memiliki satu default route ke router di atasnya, ditambah rute untuk subnet di bawahnya. Gendou memakai default route ke NAT1 (dari DHCP) dan rute ke setiap cabang.
Subnet dalam satu cabang yang bisa digabung tepat menjadi satu CIDR diringkas: **Monolith `192.226.4.80/29` + Radar `192.226.4.88/29` = `192.226.4.80/28`** pada cabang Shigeru.
Subnet lain tidak sejajar sehingga tidak bisa diringkas (contoh: `4.132/30` + `4.136/30` bukan `/29` yang valid).

| Router | Tujuan | Next hop |
|---|---|---|
| Gendou | `default` | NAT1 (DHCP) |
| Gendou | `192.226.0.0/23` | `192.226.4.118` (Yui) |
| Gendou | `192.226.3.0/25` | `192.226.4.118` (Yui) |
| Gendou | `192.226.4.0/27` | `192.226.4.118` (Yui) |
| Gendou | `192.226.4.32/28` | `192.226.4.118` (Yui) |
| Gendou | `192.226.4.108/30` | `192.226.4.118` (Yui) |
| Gendou | `192.226.4.132/30` | `192.226.4.118` (Yui) |
| Gendou | `192.226.4.136/30` | `192.226.4.118` (Yui) |
| Gendou | `192.226.2.0/24` | `192.226.4.114` (Hikari) |
| Gendou | `192.226.3.224/27` | `192.226.4.114` (Hikari) |
| Gendou | `192.226.4.128/30` | `192.226.4.114` (Hikari) |
| Gendou | `192.226.3.128/26` | `192.226.4.166` (Asuka) |
| Gendou | `192.226.4.48/29` | `192.226.4.166` (Asuka) |
| Gendou | `192.226.4.96/30` | `192.226.4.166` (Asuka) |
| Gendou | `192.226.4.120/30` | `192.226.4.166` (Asuka) |
| Gendou | `192.226.4.140/30` | `192.226.4.166` (Asuka) |
| Gendou | `192.226.4.100/30` | `192.226.4.170` (Kaji) |
| Gendou | `192.226.4.64/29` | `192.226.4.150` (Misato) |
| Gendou | `192.226.4.80/28` | `192.226.4.158` (Shigeru) |
| Gendou | `192.226.4.160/30` | `192.226.4.158` (Shigeru) |
| Gendou | `192.226.3.192/27` | `192.226.4.146` (Fuyutsuki) |
| Gendou | `192.226.4.56/29` | `192.226.4.146` (Fuyutsuki) |
| Gendou | `192.226.4.72/29` | `192.226.4.146` (Fuyutsuki) |
| Gendou | `192.226.4.124/30` | `192.226.4.146` (Fuyutsuki) |
| Gendou | `192.226.4.152/30` | `192.226.4.146` (Fuyutsuki) |
| Yui | `default` | `192.226.4.117` (Gendou) |
| Yui | `192.226.0.0/23` | `192.226.4.110` (Rei) |
| Yui | `192.226.4.0/27` | `192.226.4.134` (Shinji) |
| Yui | `192.226.4.32/28` | `192.226.4.138` (Mari) |
| Rei | `default` | `192.226.4.109` (Yui) |
| Shinji | `default` | `192.226.4.133` (Yui) |
| Mari | `default` | `192.226.4.137` (Yui) |
| Hikari | `default` | `192.226.4.113` (Gendou) |
| Hikari | `192.226.3.224/27` | `192.226.4.130` (Kaworu) |
| Kaworu | `default` | `192.226.4.129` (Hikari) |
| Asuka | `default` | `192.226.4.165` (Gendou) |
| Asuka | `192.226.3.128/26` | `192.226.4.122` (Kensuke) |
| Asuka | `192.226.4.48/29` | `192.226.4.142` (Ritsuko) |
| Kensuke | `default` | `192.226.4.121` (Asuka) |
| Ritsuko | `default` | `192.226.4.141` (Asuka) |
| Kaji | `default` | `192.226.4.169` (Gendou) |
| Misato | `default` | `192.226.4.149` (Gendou) |
| Shigeru | `default` | `192.226.4.157` (Gendou) |
| Shigeru | `192.226.4.88/29` | `192.226.4.162` (Makoto) |
| Makoto | `default` | `192.226.4.161` (Shigeru) |
| Fuyutsuki | `default` | `192.226.4.145` (Gendou) |
| Fuyutsuki | `192.226.3.192/27` | `192.226.4.126` (Maya) |
| Fuyutsuki | `192.226.4.72/29` | `192.226.4.154` (Toji) |
| Maya | `default` | `192.226.4.125` (Fuyutsuki) |
| Toji | `default` | `192.226.4.153` (Fuyutsuki) |

**Armisael ping Lilith, Sachiel, dan Comm-Net**

![](./assets/3-1-ping-armisael.png)

---

## 4. NAT dan DNS

Seluruh jaringan internal mendapat akses internet lewat Gendou:

```bash
iptables -t nat -A POSTROUTING -s 192.226.0.0/16 -o eth0 -j MASQUERADE
```

- `MASQUERADE` memakai IP `eth0` yang aktif saat paket keluar, sehingga konfigurasi tidak perlu diubah walaupun IP dari NAT1 berganti.
- Rule hanya berlaku untuk paket dari prefix internal yang **keluar lewat `eth0`**. Traffic antar-LAN tidak melewati `eth0`, sehingga tetap membawa alamat asli pengirimnya.
- Semua node diberi resolver (`nameserver 8.8.8.8`, cadangan `192.168.122.1`) agar bisa me-resolve domain sebelum memasang paket.

**Ping 8.8.8.8 dan deb.debian.org dari Armisael dan Lilith**

![](./assets/4-1-ping-armisael.png)
![](./assets/4-2-ping-lilith.png)

**Counter rule NAT**

![](./assets/4-3-nat-counter.png)

---

## 5. Firewall Gendou

Policy `INPUT` dan `FORWARD` diubah menjadi `DROP`, lalu hanya traffic berikut yang diizinkan:

| Rule | Keterangan |
|---|---|
| `-A INPUT -i lo -j ACCEPT` | loopback |
| `-A INPUT/FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT` | (a) balasan koneksi yang sudah ada |
| `-A INPUT -i eth0 -p udp --sport 67 --dport 68 -j ACCEPT` | DHCP dari NAT1 |
| `-A INPUT ! -i eth0 -s 192.226.0.0/16 -j ACCEPT` | (d) internal ke Gendou |
| `-A FORWARD ! -i eth0 -s 192.226.0.0/16 -o eth0 -j ACCEPT` | (b) internal ke internet |
| `-A FORWARD ! -i eth0 -s 192.226.0.0/16 -d 192.226.0.0/16 ! -o eth0 -j ACCEPT` | (c) antar-LAN |

Koneksi baru dari sisi NAT1 tidak cocok dengan rule mana pun, sehingga jatuh ke policy `DROP`. Konfigurasi soal 2 sampai 5 seluruhnya ada di `soal5/gendo/soal_5_1.sh` (`gendo.sh`).

**`iptables -S` di Gendou**

![](./assets/5-1-iptables-gendou.png)

**Ping 8.8.8.8 dari Armisael**

![](./assets/5-2-ping-armisael.png)

---

## 6. IP Statis Node

Setiap node non-router diberi IP statis dan gateway sesuai tabel di soal 2. Konfigurasi ditulis ke `/etc/network/interfaces` agar bertahan setelah restart, karena GNS3 menyimpan `/etc/network` secara persisten dan menjalankan `ifup` saat boot.

```
auto eth0
iface eth0 inet static
    address 192.226.4.66
    netmask 255.255.255.248
    gateway 192.226.4.65
    up echo "nameserver 8.8.8.8" > /etc/resolv.conf
```

**`ip -br a` dan ping ke gateway di Unit-01**

![](./assets/6-1-unit01.png)

---

## 7. Membangunkan MAGI

Di setiap MAGI dipasang `iptables` dan `netcat-traditional`, lalu listener dijalankan di dalam loop sehingga tetap hidup setelah menerima koneksi. Pesan yang diterima disimpan ke `/root/nc_<port>.log`.

| Node | IP | Port |
|---|---|---|
| Magi-Casper | `192.226.4.58` | 5000 |
| Magi-Balthasar | `192.226.4.59` | 5000, 5001 |
| Magi-Melchior | `192.226.4.60` | 5000 |

Dari Lilith dikirim pesan dengan `echo "..." | nc.traditional -q 1 -w 3 <ip> <port>`.

**Pengiriman dari Lilith**

![](./assets/7-1-lilith-send.png)

**Pesan yang diterima di tiap MAGI**

![](./assets/7-2-casper.png)
![](./assets/7-3-balthasar.png)
![](./assets/7-4-melchior.png)

---

## 8. Kondisi Normal Pen-Pen dan Tokyo3-Core

| Node | IP | Port | Balasan |
|---|---|---|---|
| Pen-Pen | `192.226.3.195` | 80 | `Welcome to Pen-Pen` |
| Tokyo3-Core | `192.226.4.106` | 80 | `Welcome to Tokyo3-Core` |
| Tokyo3-Core | `192.226.4.106` | 8080 | `syifa imutz` |

Port yang tidak dilayani (misalnya 22) langsung dijawab **TCP RST** oleh kernel. Akibatnya `nc` langsung keluar dengan `Connection refused` (exit 1, durasi beberapa ms), bukan menunggu sampai timeout `-w 3`.

**nc dari Lilith ke port 80, 8080, dan 22**

![](./assets/8-1-lilith-nc.png)

---

## 9. Sabotase Jalur Belakang (break_routing.sh di Shigeru)

**Gejala:** Armisael masih bisa ping gateway-nya sendiri (Shigeru `eth1`), tetapi Lilith tidak mendapat balasan dari Armisael. Artinya LAN Monolith masih sehat, dan yang rusak adalah jalur **forwarding/routing** di Shigeru (arah pergi atau arah pulang).

`soal9/shigeru/soal_9_1.sh` menyimpan kondisi rusak ke `/root/soal9_before.txt`, memperbaiki, lalu menampilkan `diff` sebelum dan sesudah perbaikan.

**Penyebab yang ditemukan:**

| Penyebab | Kenapa gejalanya begitu | Perbaikan |
|---|---|---|
| _(isi dari diff)_ | | |

<details>
<summary>Kemungkinan penyebab yang diperiksa oleh script</summary>

- `ip_forward=0`: Shigeru masih menjawab ping ke dirinya sendiri, tetapi tidak meneruskan paket.
- Default route hilang atau next-hop salah: balasan Armisael ke Lilith tidak tahu jalan pulang.
- Rute blackhole/unreachable/prohibit, atau `ip rule` ke tabel lain.
- `rp_filter=1` dengan rute asimetris: balasan dianggap spoof lalu dibuang.
- Rule iptables `DROP` atau SNAT di `FORWARD`.
- Interface down, IP salah, MTU, atau `tc netem`.
</details>

**Lilith ping Armisael setelah perbaikan**

![](./assets/9-1-lilith-ping-armisael.png)

---

## 10. Pilot Terkunci di Dalam (break_nat.sh di Misato dan Gendou)

**Gejala:** Unit-01, Unit-02, dan Unit-00 tidak bisa ping 8.8.8.8, padahal ping ke Lilith normal dan Spy (Intel) juga baik-baik saja.
Artinya routing antar-LAN tidak rusak. Yang rusak adalah **penerjemahan alamat traffic Cage yang keluar ke internet**.

**Kenapa Cage terdampak tapi Intel tidak:** _(isi dari diff)_. Contoh: rule di Gendou dibuat agar tidak lagi meng-NAT source `192.226.4.64/29`, dan/atau Misato melakukan SNAT sehingga source Cage tidak lagi dikenali Gendou sebagai internal. Spy lewat Kaji yang tidak disabotase dan tidak cocok dengan rule yang rusak. Traffic antar-LAN tidak keluar `eth0`, sehingga tidak terkena NAT.

**Perbaikan:**
- Misato (`soal10/misato/soal_10_1.sh`): flush seluruh tabel iptables (Misato tidak boleh melakukan NAT), lalu pasang ulang IP dan rute.
- Gendou (`soal10/gendo/soal_10_1.sh`): flush, pasang ulang konfigurasi final soal 2 sampai 5, lalu `conntrack -F`.

**Alamat sumber hanya diterjemahkan di Gendou** (`MASQUERADE` keluar `eth0`).

**Unit-01 ping 8.8.8.8**

![](./assets/10-1-unit01-ping.png)

**Counter NAT dan conntrack di Gendou**

![](./assets/10-2-gendou-nat.png)

## 11. Casper Menolak Ping

Casper harus mengabaikan semua `ICMP echo-request` yang masuk, termasuk dari Balthasar yang berada pada switch yang sama. Paket keluar dari Casper tetap bebas, dan layanan TCP 5000 tetap berjalan. Rule ditempatkan di `INPUT` Casper, sehingga tidak menghalangi ping yang Casper kirim maupun koneksi TCP yang masuk.

- Konfigurasi firewall: [`soal11/magi-casper/soal_11_1.sh`](./soal11/magi-casper/soal_11_1.sh)
- Uji dari Balthasar dan Lilith: [`soal11/balthasar/soal_11_1.sh`](./soal11/balthasar/soal_11_1.sh), [`soal11/lilith/soal_11_1.sh`](./soal11/lilith/soal_11_1.sh)
- Uji ping keluar dari Casper ke Balthasar dan Lilith juga ada di script konfigurasi Casper.

Script uji di Balthasar dan Lilith mencetak judul dengan `echo` dan menjalankan ping. Script Casper memasang rule secara idempoten dengan `iptables -C` sebelum menambahkan rule.

**Rincian rule Casper:** `iptables -C INPUT -p icmp --icmp-type echo-request -j DROP` mengecek agar aturan tidak terduplikasi, lalu `iptables -I INPUT 1 ...` menempatkan DROP di posisi pertama. Ini membuang echo-request dari subnet lokal maupun jaringan lain sebelum rule INPUT lain memprosesnya. Tidak ada rule OUTPUT untuk ICMP, sehingga ping yang dikirim Casper tetap berjalan. Policy dan layanan TCP 5000 tidak diubah.

## 12. Perbaikan Hardening Casper

Hardening Casper menerapkan policy `INPUT DROP`, `FORWARD DROP`, dan `OUTPUT ACCEPT`. Loopback, koneksi `ESTABLISHED,RELATED`, dan TCP tujuan port 5000 diizinkan. Rule untuk membuang ping masuk berada sebelum rule koneksi established, sehingga ping yang tidak diizinkan tetap ditolak. Tujuan hardening tetap dipertahankan: lalu lintas masuk lain yang tidak cocok dengan allowlist jatuh ke policy DROP.

- Script hardening: [`soal12/magi-casper/soal_12_1.sh`](./soal12/magi-casper/soal_12_1.sh)
- Script pemulihan resolver, default route, lalu hardening ulang: [`soal12/magi-casper/soal_12_2.sh`](./soal12/magi-casper/soal_12_2.sh)
- Uji koneksi dari Unit-00: [`soal12/unit-00/soal_12_1.sh`](./soal12/unit-00/soal_12_1.sh)

**Rincian rule hardening:** script mengosongkan rules lama, mengizinkan loopback, membuang ICMP echo-request masuk, mengizinkan `ESTABLISHED,RELATED`, lalu mengizinkan TCP tujuan port 5000. Pada akhirnya policy `INPUT DROP`, `FORWARD DROP`, dan `OUTPUT ACCEPT` diterapkan. Urutan ICMP DROP sebelum rule established memastikan ping tetap ditolak; koneksi yang Casper mulai (termasuk akses repository dan DNS) dapat menerima balasan, sementara koneksi baru ke port 5000 diizinkan.

Script pemulihan mengatur DNS ke `8.8.8.8` dan memasang default route melalui `192.226.4.57` bila belum ada, lalu menjalankan hardening. Verifikasi yang diminta adalah `nc` dari Unit-00 ke `192.226.4.58:5000` berhasil dan `apt-get update` di Casper berhasil; hasil uji belum disertakan di repository.

## 13. Brankas Balthasar

Balthasar hanya menerima koneksi TCP ke port 5000 dan 5001 dari Casper serta Pilot (Unit-01, Unit-02, Unit-00, dan Sachiel). Koneksi lain ke kedua port mendapat TCP RST melalui `REJECT --reject-with tcp-reset`, sehingga penolakan langsung terlihat oleh klien. Koneksi established tetap diizinkan dan rule tidak membatasi trafik lain. Balthasar juga menguji ping ke `8.8.8.8`.

- Firewall Balthasar: [`soal13/magi-balthasar/soal_13_1.sh`](./soal13/magi-balthasar/soal_13_1.sh)
- Uji sukses dari Unit-01: [`soal13/unit-01/soal_13_1.sh`](./soal13/unit-01/soal_13_1.sh)
- Uji penolakan dari Lilith dan Melchior: [`soal13/lilith/soal_13_1.sh`](./soal13/lilith/soal_13_1.sh), [`soal13/magi-melchior/soal_13_1.sh`](./soal13/magi-melchior/soal_13_1.sh)

**Rincian rule Balthasar:** INPUT dibersihkan, lalu `ESTABLISHED,RELATED` diizinkan agar balasan koneksi tetap lewat. Loop allowlist menambahkan ACCEPT untuk TCP port 5000/5001 dari Casper `.58`, Unit-01 `.66`, Unit-02 `.67`, Unit-00 `.68`, serta Sachiel `.130`. Setelah semua allowlist, TCP ke kedua port di-REJECT dengan TCP RST; sumber lain seperti Lilith dan Melchior langsung mendapat penolakan. Tidak ada catch-all baru, sehingga trafik lain tetap mengikuti konfigurasi sebelumnya. Allowlist mencakup `192.226.3.130` sebagai Sachiel. Uji perlu mencakup kedua port.

## 14. Jadwal Kunjungan Pen-Pen

Firewall Pen-Pen menyimpan jadwal di awal script sebagai `PILOT_START`, `PILOT_STOP`, `PILOT_DAYS`, `STAF_START`, dan `STAF_STOP`. Waktu yang ditulis dalam WIB dikonversi ke UTC (WIB dikurangi tujuh jam); hari juga digeser ke hari sebelumnya jika waktu mulai melewati tengah malam UTC. Aturan berlaku pada ping masuk dan TCP port 80. Daftar alamat dummy selalu ditolak; daftar Pilot dan staf diproses menurut jadwalnya.

- Firewall dan variabel jadwal: [`soal14/penpen/soal_14_1.sh`](./soal14/penpen/soal_14_1.sh)
- Uji ping Pen-Pen: [`soal14/unit-01/soal_14_1.sh`](./soal14/unit-01/soal_14_1.sh), [`soal14/lilith/soal_14_1.sh`](./soal14/lilith/soal_14_1.sh), [`soal14/spy/soal_14_1.sh`](./soal14/spy/soal_14_1.sh)

**Rincian rule jadwal:** `wib2utc` mengurangi tujuh jam dari WIB; bila awal jadwal Pilot sebelum 07:00 WIB, `prevday` menyesuaikan weekdays UTC. IP dummy selalu terkena ICMP DROP dan TCP/80 REJECT. Untuk tiap IP Pilot, rule menerima ICMP echo-request dan TCP/80 hanya pada jendela waktu; rule setelahnya membuang ICMP atau me-REJECT TCP di luar jadwal. Staf mendapat aturan serupa berdasarkan jam tanpa weekdays. Established/related ditempatkan setelah aturan jadwal supaya koneksi web baru tetap tunduk pada jadwal. Sumber lain yang tidak terdaftar jatuh ke policy ACCEPT, sesuai script saat ini.

Untuk demonstrasi, ubah variabel jadwal agar mencakup waktu sekarang, jalankan uji dari ketiga node, lalu ubah jadwal agar waktu sekarang berada di luar rentang dan ulangi. Jam sistem tidak perlu diubah. **Catatan:** tiga file uji saat ini berisi baris `===TEST PING PENPEN===` sebagai perintah shell tanpa `echo`; baris tersebut perlu diperbaiki sebelum script dapat dijalankan (`echo "===TEST PING PENPEN==="`).

## 15. Pembatasan Ping Tokyo3-Core

Rule pada Tokyo3-Core membatasi `ICMP echo-request` yang masuk melalui chain `INPUT` hingga 5 paket per detik dengan burst 5. Paket yang melampaui batas dibuang. Karena rule hanya cocok pada echo-request masuk, ping yang dikirim Tokyo3-Core tidak ikut dibatasi.

- Penerapan rule: [`soal15/tokyo3-core/soal_15_1.sh`](./soal15/tokyo3-core/soal_15_1.sh)
- Pemeriksaan counter: [`soal15/tokyo3-core/soal_15_2.sh`](./soal15/tokyo3-core/soal_15_2.sh)
- Uji ping rapat dan ping biasa dari Lilith: [`soal15/lilith/soal_15_1.sh`](./soal15/lilith/soal_15_1.sh)

**Rincian rule rate limit:** rule INPUT pertama mencocokkan hanya ICMP echo-request. `limit` menerima rata-rata 5 paket/detik dengan burst 5 dan ACCEPT paket yang lolos. Rule berikutnya membuang echo-request sisanya. Chain OUTPUT dan echo-reply tidak dicocokkan, sehingga ping yang dimulai Tokyo3-Core tidak dibatasi. Script uji menjalankan `ping -i 0.1 -c50`, lalu sepuluh ping biasa dengan jeda 3 detik. Counter dapat diperiksa dengan `iptables -L INPUT -v -n -x`; pastikan counter DROP bertambah setelah uji rapat.

## 16. Pencatatan Scan Port Tokyo3-Core

Tokyo3-Core mencatat percobaan koneksi TCP SYN dari Dummy-Plug ke port 22, 23, dan 3306 dengan prefix `SCAN-NERV: `, lalu mengirim TCP RST agar klien segera mengetahui port ditolak. Rule hanya mencocokkan sumber Dummy-Plug dan tiga port tersebut. Port 80 dan 8080 tidak dicocokkan oleh rule ini.

- Rule log dan reject: [`soal16/tokyo3-core/soal_16_1.sh`](./soal16/tokyo3-core/soal_16_1.sh)
- Uji lima port dari Dummy-Plug: [`soal16/dummy-plug/soal_16_1.sh`](./soal16/dummy-plug/soal_16_1.sh)
- Pemeriksaan counter rule log: [`soal16/tokyo3-core/soal_16_2.sh`](./soal16/tokyo3-core/soal_16_2.sh)

Rule LOG mencocokkan sumber Dummy-Plug `.51`, TCP SYN, dan port tujuan 22/23/3306. Target LOG mencatat prefix `SCAN-NERV: ` lalu melanjutkan evaluasi; rule berikutnya menolak TCP ke port itu dengan TCP RST. Keduanya berada sebelum rate limit ICMP. Port 80 dan 8080 tidak cocok dengan rule ini. Script mencoba mengaktifkan `net.netfilter.nf_log_all_netns`; jika log kernel tidak terlihat di container, counter rule LOG tetap dapat menjadi bukti bahwa paket cocok.

## 17. Pengalihan TCP Tersembunyi ke Pen-Pen

Fuyutsuki memasang DNAT pada tabel `nat` chain `PREROUTING`: koneksi TCP dari Casper (`192.226.4.58`) ke alamat Zeruel (`192.226.4.82`) dialihkan ke Pen-Pen (`192.226.3.195`). Paket ping tidak dicocokkan karena rule hanya berlaku untuk TCP. Conntrack membalikkan translasi pada balasan agar sisi Casper melihat koneksi seolah-olah datang dari Zeruel.

- DNAT dan petunjuk conntrack di Fuyutsuki: [`soal17/fuyutsuki/soal_17_1.sh`](./soal17/fuyutsuki/soal_17_1.sh), [`soal17/fuyutsuki/soal_17_2.sh`](./soal17/fuyutsuki/soal_17_2.sh)
- Listener port 9000: [`soal17/listen.sh`](./soal17/listen.sh), dengan pemanggil di [`soal17/penpen/soal_17_1.sh`](./soal17/penpen/soal_17_1.sh) dan [`soal17/zeruel/soal_17_1.sh`](./soal17/zeruel/soal_17_1.sh)
- Pengiriman dari Casper: [`soal17/magi-casper/soal_17_1.sh`](./soal17/magi-casper/soal_17_1.sh)
- Pembacaan log listener: `soal17/penpen/soal_17_2.sh` dan `soal17/zeruel/soal_17_2.sh`

Rule nat PREROUTING mencocokkan source Casper, destination Zeruel, dan protokol TCP, lalu mengganti destination menjadi Pen-Pen. Port tidak dibatasi, jadi semua koneksi TCP Casper→Zeruel terkena translasi; skenario menguji port 9000. Conntrack mempertahankan translasi untuk paket berikut dan membaliknya pada balasan agar koneksi tampak berasal dari Zeruel. ICMP tidak cocok. Fuyutsuki juga harus meneruskan trafik dan memiliki jalur balik yang berfungsi.

Listener perlu aktif di Pen-Pen dan Zeruel sebelum pengiriman. Script pengirim mengirim teks `pesan` ke IP Zeruel port 9000; bukti yang diharapkan adalah teks tercatat pada Pen-Pen dan tidak tercatat di Zeruel. Tabel conntrack dapat dilihat dengan `conntrack -L -p tcp` di Fuyutsuki setelah koneksi dibuat.

## 18. Gerbang Monolith dan Radar

Shigeru memfilter chain `FORWARD` berdasarkan antarmuka `eth0`, yaitu sisi yang menghadap Gendou. Echo-request dari subnet Terminal (`192.226.4.56/29`) mendapat pengecualian. Paket established/related yang datang dari arah luar juga diizinkan agar balasan koneksi yang dimulai zona dapat kembali. Trafik lain yang datang dari arah luar dijatuhkan. Koneksi baru yang dimulai dari dalam zona tetap dapat keluar.

- Aturan pada Shigeru: [`soal18/shigeru/soal_18_1.sh`](./soal18/shigeru/soal_18_1.sh)
- Uji ping dari Casper dan Lilith ke Zeruel: [`soal18/casper/soal_18_1.sh`](./soal18/casper/soal_18_1.sh), [`soal18/lilith/soal_18_1.sh`](./soal18/lilith/soal_18_1.sh)

Urutan rule Shigeru: echo-request dari subnet Terminal yang masuk `eth0` diterima lebih dulu; paket `ESTABLISHED,RELATED` dari `eth0` diterima sebagai balasan koneksi yang dimulai zona; semua paket lain yang datang melalui `eth0` dijatuhkan. Karena pencocokan memakai arah/interface, subnet luar tidak perlu ditulis satu per satu. Koneksi baru yang dimulai dari zona masuk dari sisi LAN, bukan `eth0`, sehingga tidak kena DROP uplink. Script mengosongkan FORWARD sebelum memasang rule; policy FORWARD yang berlaku tetap perlu mendukung trafik keluar dari zona.

## 19. Isolasi Armisael

Isolasi dilakukan dari router Shigeru, bukan di Armisael. Shigeru memblokir alamat Armisael (`192.226.4.83`) pada `INPUT`, `OUTPUT`, dan kedua arah `FORWARD`. Karena Armisael dan Zeruel berada pada switch yang sama, lalu lintas langsung antar-keduanya tidak melewati Shigeru; rule tambahan di Zeruel memblokir sumber/destinasi Armisael pada `INPUT` dan `OUTPUT`. Rule di kedua router dimasukkan pada urutan pertama dan dicek sebelum ditambahkan agar tidak berulang.

- Isolasi di Shigeru: [`soal19/shigeru/soal_19_1.sh`](./soal19/shigeru/soal_19_1.sh)
- Isolasi tetangga satu switch di Zeruel: [`soal19/zeruel/soal_19_1.sh`](./soal19/zeruel/soal_19_1.sh)
- Uji dari Armisael ke internet, Zeruel, dan Lilith: [`soal19/armisael/soal_19_1.sh`](./soal19/armisael/soal_19_1.sh)
- Uji pembanding dari Zeruel: [`soal19/zeruel/soal_19_2.sh`](./soal19/zeruel/soal_19_2.sh)

Di Shigeru, INPUT `-s Armisael` memblokir trafik Armisael ke router; OUTPUT `-d Armisael` memblokir trafik router ke Armisael; FORWARD dengan source/destination Armisael memblokir kedua arah trafik yang dirutekan. Rule disisipkan pada urutan pertama. Di Zeruel, INPUT/OUTPUT dengan source/destination Armisael menangani komunikasi langsung satu switch yang tidak melewati Shigeru.

Jalankan listener TCP 9000 pada Armisael, Zeruel, dan Lilith untuk uji TCP antarnode. Uji ke Seele menggunakan TCP 53. Script uji yang tersedia memakai TCP 53 ke `8.8.8.8`, bukan ke sebuah host bernama Seele; sesuaikan tujuan dengan alamat Seele di lingkungan praktikum sebelum mengambil bukti yang diminta. Rule Zeruel hanya menutup pasangan Armisael–Zeruel; host satu-switch lain yang berkomunikasi langsung belum tercakup oleh rule router Shigeru.

## 20. Uji Pemulihan Geofront

Tiga node yang dipilih adalah Gendou, Shigeru, dan Fuyutsuki (minimal satu router terpenuhi). Di tiap node, script uji menyimpan snapshot firewall ke `/root/<nama>.rules`, menghapus rules pada tabel filter, nat, mangle, dan raw, mengembalikan policy filter ke ACCEPT, serta menghapus rute yang memiliki next-hop `192.226.*`. Kemudian script memanggil `iptables-restore` dan `/root/<nama>.sh` dua kali untuk memeriksa pemulihan berulang.

- Orkestrasi uji pada Fuyutsuki: [`soal20/fuyutsuki/soal_20_1.sh`](./soal20/fuyutsuki/soal_20_1.sh)
- Orkestrasi uji pada Gendou: [`soal20/gendo/soal_20_1.sh`](./soal20/gendo/soal_20_1.sh)
- Orkestrasi uji pada Shigeru: [`soal20/shigeru/soal_20_1.sh`](./soal20/shigeru/soal_20_1.sh)

Cara menjalankan di tiap node: `./soal_20_1.sh <nama>`, dengan nama `gendo`, `shigeru`, atau `fuyutsuki`. Sebelum menjalankan, pastikan `/root/<nama>.sh` tersedia dan membangun ulang rule serta rute secara idempoten. Jumlah baris `iptables -S` dan `iptables -t nat -S` dicetak sebelum penghapusan dan setelah setiap pemulihan; nilai pemulihan pertama dan kedua seharusnya sama. Verifikasi juga fungsi node setelah pemulihan, misalnya konektivitas routing yang relevan.

Siklus pemulihan menyimpan firewall melalui `iptables-save`, membersihkan rules/chain pada filter, nat, mangle, dan raw, lalu mengatur policy filter sementara ke ACCEPT. Rute dengan next-hop berawalan `192.226.` dihapus. Fungsi `restore` memuat snapshot menggunakan `iptables-restore` dan menjalankan `/root/<nama>.sh` untuk membangun ulang rute; pemanggilan dua kali menguji agar hasil tidak terduplikasi. Bandingkan jumlah baris `iptables -S` dan `iptables -t nat -S` setelah pemulihan pertama dan kedua, lalu uji konektivitas.

Script rekonstruksi `/root/gendo.sh`, `/root/shigeru.sh`, dan `/root/fuyutsuki.sh` sudah dibuat langsung pada node. Pastikan pemilihan rute yang dihapus (`via 192.226.*`) sesuai dengan rute konfigurasi node tersebut.
