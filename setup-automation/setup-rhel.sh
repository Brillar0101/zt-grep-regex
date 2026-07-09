#!/bin/bash
# Unregister and register the VM
dnf -y remove katello-ca-consumer-*
subscription-manager clean
subscription-manager register --activationkey=$ACTIVATION_KEY --org=$ORG_ID --force

USER=rhel

echo "Adding wheel" > /root/post-run.log
usermod -aG wheel rhel

echo "Setup vm control01" > /tmp/progress.log

chmod 666 /tmp/progress.log

# Create lab working directory
mkdir -p /home/rhel/grep-lab
chown rhel:rhel /home/rhel/grep-lab

# Create sample server access log
cat > /home/rhel/grep-lab/access.log << 'LOGEOF'
192.168.1.10 - admin [15/Mar/2026:08:23:11 +0000] "GET /index.html HTTP/1.1" 200 1024
192.168.1.15 - jsmith [15/Mar/2026:08:24:05 +0000] "POST /login HTTP/1.1" 200 512
10.0.0.5 - admin [15/Mar/2026:08:25:30 +0000] "GET /dashboard HTTP/1.1" 200 2048
192.168.1.10 - admin [15/Mar/2026:08:26:44 +0000] "GET /reports HTTP/1.1" 200 4096
172.16.0.20 - manager_scott [15/Mar/2026:08:30:12 +0000] "DELETE /etc/httpd/conf HTTP/1.1" 403 128
192.168.1.15 - jsmith [15/Mar/2026:08:31:00 +0000] "GET /api/users HTTP/1.1" 200 768
10.0.0.5 - admin [15/Mar/2026:09:01:22 +0000] "GET /index.html HTTP/1.1" 200 1024
172.16.0.20 - manager_scott [15/Mar/2026:09:05:45 +0000] "POST /admin/reset-all HTTP/1.1" 403 128
192.168.1.50 - dbrown [15/Mar/2026:09:10:33 +0000] "GET /reports HTTP/1.1" 200 4096
10.0.0.5 - admin [15/Mar/2026:09:15:00 +0000] "PUT /config/update HTTP/1.1" 200 256
192.168.1.10 - admin [15/Mar/2026:09:20:11 +0000] "GET /api/status HTTP/1.1" 200 128
172.16.0.20 - manager_scott [15/Mar/2026:09:25:18 +0000] "DELETE /var/log/secure HTTP/1.1" 403 128
192.168.1.15 - jsmith [15/Mar/2026:09:30:44 +0000] "GET /dashboard HTTP/1.1" 200 2048
10.0.0.100 - guest [15/Mar/2026:09:35:02 +0000] "GET /index.html HTTP/1.1" 200 1024
192.168.1.50 - dbrown [15/Mar/2026:09:40:15 +0000] "POST /api/upload HTTP/1.1" 201 8192
172.16.0.20 - manager_scott [15/Mar/2026:09:45:30 +0000] "GET /admin/panel HTTP/1.1" 200 512
10.0.0.5 - admin [15/Mar/2026:10:00:00 +0000] "GET /reports HTTP/1.1" 200 4096
192.168.1.10 - admin [15/Mar/2026:10:05:22 +0000] "POST /api/backup HTTP/1.1" 200 16384
192.168.1.15 - jsmith [15/Mar/2026:10:10:11 +0000] "GET /api/users HTTP/1.1" 200 768
10.0.0.100 - guest [15/Mar/2026:10:15:33 +0000] "GET /login HTTP/1.1" 200 512
192.168.1.50 - dbrown [15/Mar/2026:10:20:45 +0000] "GET /dashboard HTTP/1.1" 200 2048
172.16.0.20 - manager_scott [15/Mar/2026:10:25:00 +0000] "POST /admin/delete-users HTTP/1.1" 403 128
10.0.0.5 - admin [15/Mar/2026:10:30:18 +0000] "GET /api/status HTTP/1.1" 200 128
192.168.1.10 - admin [15/Mar/2026:10:35:44 +0000] "GET /index.html HTTP/1.1" 200 1024
ERROR: Connection timeout from 10.0.0.200 at 10:40:00
WARNING: High memory usage detected on web-server-01
ERROR: Database connection failed from 192.168.1.99 at 10:42:15
192.168.1.15 - jsmith [15/Mar/2026:10:45:00 +0000] "GET /reports HTTP/1.1" 200 4096
WARNING: Disk space low on /var partition
ERROR: Authentication failure for user root from 10.0.0.200 at 10:50:33
192.168.1.50 - dbrown [15/Mar/2026:10:55:22 +0000] "POST /api/upload HTTP/1.1" 201 8192
ERROR: Connection timeout from 10.0.0.200 at 11:00:00
LOGEOF

# Create sample employee directory
cat > /home/rhel/grep-lab/employees.txt << 'EMPEOF'
ID      Name            Department      Email                   Phone           Salary
1001    John Smith      Engineering     john.smith@superbiz.com 555-0101        75000
1002    Jane Doe        Marketing       jane.doe@superbiz.com   555-0102        68000
1003    Bob Johnson     Engineering     bob.johnson@superbiz.com 555-0103       82000
1004    Alice Williams  HR              alice.williams@superbiz.com 555-0104    71000
1005    Scott Manager   Management      scott.manager@superbiz.com 555-0105     95000
1006    Charlie Brown   Engineering     charlie.brown@superbiz.com 555-0106     79000
1007    Diana Prince    Security        diana.prince@superbiz.com 555-0107      88000
1008    Eve Adams       Marketing       eve.adams@superbiz.com  555-0108        65000
1009    Frank Castle    Security        frank.castle@superbiz.com 555-0109      86000
1010    Grace Hopper    Engineering     grace.hopper@superbiz.com 555-0110      92000
1011    Hank Pym        Research        hank.pym@superbiz.com   555-0111        78000
1012    Ivy Chen        Engineering     ivy.chen@superbiz.com   555-0112        81000
1013    Jake Long       Marketing       jake.long@superbiz.com  555-0113        67000
1014    Kate Bell       HR              kate.bell@superbiz.com  555-0114        70000
1015    Nate Admin      Engineering     nate.admin@superbiz.com 555-0115        90000
EMPEOF

# Create sample network configuration file
cat > /home/rhel/grep-lab/network-hosts.txt << 'NETEOF'
# Super-Business Network Host Inventory
# Last updated: 2026-03-15
# Maintained by: Nate (Senior Sysadmin)

# Production Servers
192.168.1.1     web-server-01.superbiz.com      web-server-01
192.168.1.2     web-server-02.superbiz.com      web-server-02
192.168.1.10    app-server-01.superbiz.com      app-server-01
192.168.1.11    app-server-02.superbiz.com      app-server-02
192.168.1.20    db-server-01.superbiz.com       db-server-01
192.168.1.21    db-server-02.superbiz.com       db-server-02

# Development Servers
10.0.0.1        dev-web-01.superbiz.com         dev-web-01
10.0.0.2        dev-web-02.superbiz.com         dev-web-02
10.0.0.10       dev-app-01.superbiz.com         dev-app-01
10.0.0.20       dev-db-01.superbiz.com          dev-db-01

# Management Network
172.16.0.1      mgmt-switch-01.superbiz.com     mgmt-switch-01
172.16.0.2      mgmt-switch-02.superbiz.com     mgmt-switch-02
172.16.0.10     mgmt-firewall.superbiz.com      mgmt-firewall
172.16.0.20     mgmt-scott-pc.superbiz.com      mgmt-scott-pc
172.16.0.100    mgmt-monitor.superbiz.com       mgmt-monitor

# VPN Endpoints
203.0.113.1     vpn-gateway-01.superbiz.com     vpn-gateway-01
203.0.113.2     vpn-gateway-02.superbiz.com     vpn-gateway-02
NETEOF

# Create a sample system messages file
cat > /home/rhel/grep-lab/syslog-extract.txt << 'SYSEOF'
Mar 15 08:00:01 web-server-01 systemd[1]: Starting Daily Cleanup of Temporary Directories...
Mar 15 08:00:01 web-server-01 systemd[1]: Started Daily Cleanup of Temporary Directories.
Mar 15 08:01:15 web-server-01 sshd[2341]: Accepted publickey for admin from 192.168.1.10 port 52341
Mar 15 08:05:22 web-server-01 sshd[2455]: Failed password for root from 10.0.0.200 port 41232
Mar 15 08:05:25 web-server-01 sshd[2455]: Failed password for root from 10.0.0.200 port 41232
Mar 15 08:05:28 web-server-01 sshd[2455]: Failed password for root from 10.0.0.200 port 41232
Mar 15 08:10:00 db-server-01 mysqld[1892]: InnoDB: Buffer pool(s) load completed
Mar 15 08:15:33 web-server-01 httpd[2100]: Server configured -- resuming normal operations
Mar 15 08:20:44 app-server-01 java[3201]: Application started on port 8080
Mar 15 08:25:00 web-server-01 sshd[2560]: Accepted password for jsmith from 192.168.1.15 port 53221
Mar 15 08:30:12 web-server-01 sshd[2601]: Accepted password for manager_scott from 172.16.0.20 port 49100
Mar 15 08:30:45 web-server-01 sudo[2610]: manager_scott : command not allowed ; TTY=pts/1 ; PWD=/etc ; USER=root ; COMMAND=/bin/rm -rf /etc/httpd
Mar 15 08:31:00 web-server-01 sudo[2615]: manager_scott : command not allowed ; TTY=pts/1 ; PWD=/ ; USER=root ; COMMAND=/bin/chmod 000 /etc
Mar 15 08:35:22 db-server-01 mysqld[1892]: Warning: Connection limit reached (max_connections=100)
Mar 15 08:40:00 app-server-01 java[3201]: ERROR: OutOfMemoryError in module UserService
Mar 15 08:45:15 web-server-01 httpd[2100]: Warning: DocumentRoot /var/www/html does not exist
Mar 15 09:00:00 web-server-01 systemd[1]: Starting System Logging Service...
Mar 15 09:00:01 web-server-01 rsyslogd[2700]: rsyslogd started
Mar 15 09:05:33 web-server-01 sshd[2800]: Failed password for invalid user test from 10.0.0.200 port 42001
Mar 15 09:05:36 web-server-01 sshd[2800]: Failed password for invalid user admin from 10.0.0.200 port 42002
Mar 15 09:05:39 web-server-01 sshd[2800]: Failed password for invalid user guest from 10.0.0.200 port 42003
Mar 15 09:10:00 db-server-01 mysqld[1892]: ERROR: Table 'production.orders' is marked as crashed
Mar 15 09:15:00 app-server-01 java[3201]: Warning: Deprecated API call in PaymentService
Mar 15 09:20:11 web-server-01 sshd[2900]: Accepted publickey for nate from 192.168.1.100 port 55432
Mar 15 09:25:00 mgmt-monitor systemd[1]: Memory usage alert: web-server-01 at 92%
Mar 15 09:30:00 mgmt-monitor systemd[1]: Disk usage alert: /var on db-server-01 at 88%
SYSEOF

# Create a directory with multiple config-like files for recursive grep exercises
mkdir -p /home/rhel/grep-lab/configs
cat > /home/rhel/grep-lab/configs/httpd.conf << 'HTTPEOF'
ServerRoot "/etc/httpd"
Listen 80
Listen 443
ServerAdmin admin@superbiz.com
ServerName web-server-01.superbiz.com:80
DocumentRoot "/var/www/html"
ErrorLog "logs/error_log"
LogLevel warn
MaxClients 150
Timeout 300
KeepAlive On
MaxKeepAliveRequests 100
HTTPEOF

cat > /home/rhel/grep-lab/configs/sshd_config << 'SSHEOF'
Port 22
ListenAddress 0.0.0.0
PermitRootLogin no
MaxAuthTries 3
PubkeyAuthentication yes
PasswordAuthentication yes
PermitEmptyPasswords no
ChallengeResponseAuthentication no
UsePAM yes
X11Forwarding no
AllowUsers admin jsmith nate dbrown
DenyUsers manager_scott guest
SSHEOF

cat > /home/rhel/grep-lab/configs/firewall-rules.conf << 'FWEOF'
# Firewall Rules - Super-Business Production
# Rule format: ACTION PROTOCOL SOURCE DESTINATION PORT

ACCEPT TCP 192.168.1.0/24 ANY 80
ACCEPT TCP 192.168.1.0/24 ANY 443
ACCEPT TCP 10.0.0.0/8 ANY 22
ACCEPT TCP 192.168.1.0/24 ANY 3306
DROP TCP 172.16.0.20 ANY 22
DROP TCP ANY ANY 23
DROP UDP ANY ANY 53
ACCEPT TCP 203.0.113.0/24 ANY 1194
ACCEPT TCP 192.168.1.0/24 ANY 8080
DROP TCP 10.0.0.200 ANY ANY
FWEOF

# Set ownership
chown -R rhel:rhel /home/rhel/grep-lab

echo "Lab setup complete" >> /tmp/progress.log
