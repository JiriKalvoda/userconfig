#!/bin/bash
# The public data server's directories on the data disk, made (and their
# owners and modes set again) before it starts, as root: the oneshot
# tripscope-data-prepare.
set -eu
d=/data/tripscope

install -d -m 755 -o root -g root "$d"
# the service's own: the archive and the published tree (read by nginx), its state
install -d -m 755 -o tripscope -g tripscope "$d/archive" "$d/pub"
install -d -m 750 -o tripscope -g tripscope "$d/state"
