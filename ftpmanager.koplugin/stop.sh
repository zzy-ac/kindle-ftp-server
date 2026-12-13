#!/bin/sh
# Kindle FTP stop script (silent, for KOReader plugin)

fuser -k 2121/tcp 2>/dev/null
iptables -D INPUT -p tcp --dport 2121 -j ACCEPT 2>/dev/null

exit 0
