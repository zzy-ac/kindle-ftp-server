#!/bin/sh
# Kindle FTP start script (silent, for KOReader plugin)


# 1. Clean old process by port
fuser -k 2121/tcp 2>/dev/null
sleep 1

# 4. Allow port 2121 in firewall
if ! iptables -C INPUT -p tcp --dport 2121 -j ACCEPT 2>/dev/null; then
    iptables -I INPUT -p tcp --dport 2121 -j ACCEPT 2>/dev/null
fi

# 5. Start FTP service
/mnt/us/ftpd/bftpd -D -c /mnt/us/ftpd/bftpd.conf >/mnt/us/ftpd/bftpd.out 2>&1 &

exit 0
