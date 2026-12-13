#!/bin/bash
# init.sh's for a blachos system (s6: blach's os/s6/s6.sh)
cd "$(dirname "$0")"
. ../../userconfig-lib.sh
. /usr/lib/blach/os/s6/s6.sh
version 0
is_sysconfig=true
install_begin

# the server as tripscope (sync-start: the host's certificate, else its own),
# its directory and own certificate on the data disk made first; started anew
# when the host's certificate changes
s6_oneshot tripscope-sync-prepare "$PWD/prepare-data.sh"
s6_longrun -a "net tripscope-sync-prepare" -d 5 tripscope-sync "exec $PWD/sync-start"
s6_longrun -a tripscope-sync -d 60 tripscope-sync-tls "exec $PWD/../tls-watch tripscope-sync"

install_ok
