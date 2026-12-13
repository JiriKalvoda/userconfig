#!/bin/bash
# init.sh's for a blachos system (s6: blach's os/s6/s6.sh)
cd "$(dirname "$0")"
. ../../userconfig-lib.sh
. /usr/lib/blach/os/s6/s6.sh
version 0
is_sysconfig=true
install_begin

confln sshd.conf /etc/ssh/sshd_config.d/tripscope-data.conf
confln tripscope-data /usr/bin/
confln auth-keys-man.conf /etc/auth-keys-man.d/data.conf   # the clients' keys: auth-keys-man data

# the server (by the wrapper: as tripscope, on the machine's last CPU), its directories on
# the data disk made first
s6_oneshot tripscope-data-prepare "$PWD/prepare-data.sh"
s6_longrun -a "net tripscope-data-prepare" -d 30 tripscope-data \
	'cd /data/tripscope/state && exec /usr/bin/tripscope-data run'

install_ok
