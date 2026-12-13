#!/bin/bash
# The sync server's own on the data disk, made before it starts (as root: its
# ExecStartPre, systemd; the oneshot tripscope-sync-prepare, blachos): its
# directory and, at the first start, its own certificate — self-signed, used
# while the host provides none (sync-start): the clients pin it then (the pin
# in the log, or `tripscope-sync-server --pin /data/tripscope-sync/cert.pem`).
set -eu
d=/data/tripscope-sync
install -d -m 700 -o tripscope -g tripscope "$d"
if [[ ! -f $d/key.pem ]]; then
	openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 36500 \
		-subj /CN=tripscope-sync -keyout "$d/key.pem" -out "$d/cert.pem"
	chown tripscope:tripscope "$d/key.pem" "$d/cert.pem"
	chmod 600 "$d/key.pem"
	echo "nový certifikát, pin=\"$(tripscope-sync-server --pin "$d/cert.pem")\""
fi
