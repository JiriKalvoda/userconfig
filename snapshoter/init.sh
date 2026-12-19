#!/bin/bash
cd "$(dirname "$0")"
. ../userconfig-lib.sh
install_begin

confln snapshoter ~/bin/
# $1: the devices' host (an image's build: not its hostname)
confln "snapshoter.devices-${1:-$(hostname)}" ~/snapshoter.devices

install_ok
