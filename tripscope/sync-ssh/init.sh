#!/bin/bash
cd "$(dirname "$0")"
. ../../userconfig-lib.sh
version 0
is_sysconfig=true
install_begin

confln sshd.conf /etc/ssh/sshd_config.d/tripscope-sync.conf
confln auth-keys-man.conf /etc/auth-keys-man.d/sync.conf   # its keys: auth-keys-man sync

install_ok
