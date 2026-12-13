#!/bin/bash
# init.sh's for a blachos system (s6: blach's os/s6/s6.sh)
cd "$(dirname "$0")"
. ../../userconfig-lib.sh
. /usr/lib/blach/os/s6/s6.sh
version 0
is_sysconfig=true
install_begin

# the server as tripscope, its directory and certificate on the data disk made first
s6_oneshot tripscope-sync-prepare "$PWD/prepare-data.sh"
s6_longrun -a "net tripscope-sync-prepare" -d 5 tripscope-sync \
	'exec s6-setuidgid tripscope /usr/bin/tripscope-sync-server --cert /data/tripscope-sync/cert.pem --key /data/tripscope-sync/key.pem --listen [::]:7443 --data /data/tripscope-sync/data'

install_ok
