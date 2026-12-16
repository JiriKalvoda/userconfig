#!/bin/bash
# The public data server's VM (blach's vm_tripscope_data_pub), blachos (s6):
# the data server, the web server (the application for a browser, the tree,
# the licences; behind blattes) — their configurations tripscope's
# public-server/ (/usr/share/tripscope-pub, in the image by blach's build)
cd "$(dirname "$0")"
. ../../userconfig-lib.sh
. /usr/lib/blach/os/s6/s6.sh
version 0
is_sysconfig=true
install_begin

confln tripscope-data /usr/bin/

# the server (by the wrapper: as tripscope, on the machine's last CPU), its directories on
# the data disk made first
s6_oneshot tripscope-data-prepare "$PWD/prepare-data.sh"
s6_longrun -a "net tripscope-data-prepare" -d 30 tripscope-data \
	'cd /data/tripscope/state && exec /usr/bin/tripscope-data run'
# the application, the published tree in /pub/, the licences over HTTPS (http-start),
# started anew when the host's certificate changes
s6_longrun -a "net tripscope-data-prepare" tripscope-data-http "exec $PWD/http-start"
s6_longrun -a tripscope-data-http -d 60 tripscope-data-tls "exec $PWD/../tls-watch tripscope-data-http"

install_ok
