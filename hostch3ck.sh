#!/bin/bash

# Set output file
timestamp=$(date '+%d%m%Y')
outfile="sys_report_${timestamp}.txt"
touch "$outfile"

log() {
  echo -e "\n=== $1 ===\n" >> "$outfile"
}

run() {
  log "$1"
  eval "$2" >> "$outfile" 2>/dev/null
}

# 1. System info
run "1. System Information" "uname -a && cat /etc/os-release && uptime"

# 2. Network configuration
run "2. Network Configuration" "ip addr && ip route && cat /etc/resolv.conf"

# 3. Firewall status
run "3. Firewall Status" "iptables -L -n -v; ufw status verbose"

# 4. Open ports
run "4. Open Ports" "ss -tulnp"

# 5. SSH configs
run "5. SSH Configuration (/etc/ssh/sshd_config)" "cat /etc/ssh/sshd_config"

# 6. Mounted filesystems
run "6. Mounted Filesystems" "mount | grep -vE '^sys|^proc'"

# 7. Storage devices
run "7. Storage Devices" "lsblk -o NAME,FSTYPE,SIZE,MOUNTPOINT,LABEL"

# 8. All systemd services
run "8. All Systemd Services (enabled + running)" "systemctl list-unit-files --type=service; echo; systemctl list-units --type=service"

# 9. Startup scripts & persistent mechanisms
run "9. Startup Scripts" "ls /etc/init.d/; ls /etc/rc*.d/; systemctl list-timers --all"

# 10. Kernel modules
run "10. Kernel Modules" "lsmod"

# 11. Binaries (SUID/SGID)
run "11. SUID/SGID Binaries" "find / -perm -4000 -type f 2>/dev/null; echo; find / -perm -2000 -type f 2>/dev/null"

# 12. Environment Variables
run "12. Environment Variables" "printenv"

# Final info
echo -e "\nReport saved to: $outfile"
