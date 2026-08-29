#!/bin/bash
set -e

BASE="${SIPLEOS_BUILD:-$HOME/sipleos-build}"
ROOTFS="$BASE/rootfs"

# Create skeleton directories
mkdir -p "$ROOTFS"/{bin,sbin,lib,etc,proc,sys,dev,tmp,home,root,var/{log,run,lib},usr/{bin,sbin,lib,share},mnt,opt,run}

# /etc — базовые конфиги
install -d "$ROOTFS/etc/init.d" "$ROOTFS/etc/default"

# profile
cat > "$ROOTFS/etc/profile" << 'EOF'
export PATH=/bin:/sbin:/usr/bin:/usr/sbin
export HOME=/root
export TERM=linux
alias ls='ls --color=auto'
EOF

# hostname
echo "sipleos" > "$ROOTFS/etc/hostname"

# hosts
cat > "$ROOTFS/etc/hosts" << 'EOF'
127.0.0.1   localhost localhost.localdomain
127.0.1.1   sipleos
::1         localhost
EOF

# resolv.conf
cat > "$ROOTFS/etc/resolv.conf" << 'EOF'
nameserver 1.1.1.1
nameserver 8.8.8.8
EOF

# passwd / shadow / group
cat > "$ROOTFS/etc/passwd" << 'EOF'
root:x:0:0:root:/root:/bin/sh
nobody:x:65534:65534:nobody:/nonexistent:/bin/false
EOF

echo "root::12000:0:99999:7:::" > "$ROOTFS/etc/shadow"

cat > "$ROOTFS/etc/group" << 'EOF'
root:x:0:
bin:x:1:
daemon:x:2:
tty:x:5:
disk:x:6:
lp:x:7:
users:x:1000:
nogroup:x:65534:
EOF

# fstab
cat > "$ROOTFS/etc/fstab" << 'EOF'
/dev/sda1  /        ext4   defaults  0  0
proc       /proc    proc   defaults  0  0
sysfs      /sys     sysfs  defaults  0  0
devtmpfs   /dev     devtmpfs defaults 0  0
tmpfs      /tmp     tmpfs  defaults  0  0
tmpfs      /run     tmpfs  defaults  0  0
EOF

# rcS
cat > "$ROOTFS/etc/init.d/rcS" << 'EOFS'
#!/bin/sh
echo "Mounting filesystems..."
mount -a

echo "Starting udev..."
mount -t devtmpfs none /dev 2>/dev/null || true
mount -t tmpfs none /run 2>/dev/null || true

echo "Configuring loopback..."
ip link set lo up 2>/dev/null || true

echo "SipleOS Linux — готов к работе"
sh
EOFS
chmod +x "$ROOTFS/etc/init.d/rcS"

echo "RootFS skeleton created at $ROOTFS"