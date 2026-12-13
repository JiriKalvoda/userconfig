#!/bin/bash
# The data server's directories on the data disk, made (and their owners
# and modes set again) before it starts, as root: its ExecStartPre (systemd),
# the oneshot tripscope-data-prepare (blachos).
set -eu
d=/data/tripscope

# the chroot of the account data (sshd.conf): export/ and above root's,
# writable by none else — sshd refuses it otherwise
install -d -m 755 -o root -g root "$d" "$d/export"
# the service's own: the archive and the published tree, its state
install -d -m 755 -o tripscope -g tripscope "$d/export/archive" "$d/export/pub"
install -d -m 750 -o tripscope -g tripscope "$d/state"
# the devices' tokens of the web server (nginx.conf; tripscope-data token):
# root's, read by nginx's master
[[ -e $d/tokens ]] || { : >"$d/tokens"; chmod 600 "$d/tokens"; }
