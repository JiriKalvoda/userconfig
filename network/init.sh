#!/bin/bash
cd "$(dirname "$0")"
. ../userconfig-lib.sh
version 18
is_sysconfig=true
install_begin
clean_userinstall

confln net-config@.service /lib/systemd/system/ cr
confln set-wifi@.service /lib/systemd/system/ cr
confln send-broadcast@.service /lib/systemd/system/ cr
confln dhcpcd-custom@.service /lib/systemd/system/ cr

confln jk-net.rules /etc/udev/rules.d/ r

confln iwd.conf /etc/iwd/main.conf
confln iwd.service.developer.conf /etc/systemd/system/iwd.service.d/developer.conf
r systemctl daemon-reload
confln iwd-autoconnect /usr/bin/
init-service iwd-autoconnect root /usr/bin/iwd-autoconnect "" ""

confln ip-man /usr/bin/
init-service ip-man root "/usr/bin/ip-man server" "" ""

confln wifi-restart /usr/bin/

h=$(hostname)
for i in $h/scripts/*;
do
	if [ -f "$i" ]
	then
		confln "$i" /etc/net/ r
	fi
done

if [ -f $h/dhcpcd.conf ]
then
	confln $h/dhcpcd.conf /etc/
else
	confln dhcpcd.conf /etc/
fi

confln dhcpcd.enter-hook-defaults /etc/ r
confln dhcpcd.enter-hook-defs /etc/ r
if [ -f $h/dhcpcd.enter-hook ]
then
	confln $h/dhcpcd.enter-hook /etc/ r
else
	confln dhcpcd.enter-hook /etc/ r
fi

r udevadm control --reload-rules
r udevadm trigger

r -c git_clupdate https://codeberg.org/regnarg/cdwifi-autologin.git build_git_cdwifi-autologin
confln build_git_cdwifi-autologin/cdwifi-autologin.sh /usr/bin/ E
confln cdwifi-autologin.service /lib/systemd/system/ r

confln blatto-daemon.py /usr/bin/net-blatto-daemon
init-service net-blatto-daemon root /usr/bin/net-blatto-daemon "" "ExecReload=/bin/kill -HUP \$MAINPID"

confln namespaces /etc/net/ r


add_permitions()
{
	#r setcap 'cap_sys_admin,cap_net_raw+ep' $1
	r setcap 'cap_sys_admin+ep' $1
	#r setcap 'cap_net_raw+ep' $1
	true
}

change_ns_script()
{
	script_name="$1"
	shift
	namespace="$1"
	shift
	if [[ "$script_name" == "-" ]]
	then
		script_name=$"net_$namespace"
	fi
	r gcc change_ns.c -o /usr/bin/$script_name -lcap -DTARGET_NAMESPACE=$namespace "$@"
	add_permitions /usr/bin/$script_name
}
change_ns_script net_direct 2direct -DTMPCH_COLOR=255,204,128 -DTMPCH_THEME_NAME="Direct routing" # Orange

change_ns_script - 2mp -DTMPCH_COLOR=0,98,255 -DTMPCH_THEME_NAME="Routing via Meteopress" # Blue

change_ns_script - 2bl -DTMPCH_COLOR=165,214,167 -DTMPCH_THEME_NAME="Routing via blatto" # Green
change_ns_script - 2bl-mn -DTMPCH_COLOR=165,214,167 -DTMPCH_THEME_NAME="Routing via blatto -> Metronet/JON" # Also green
change_ns_script - 2bl-mul -DTMPCH_COLOR=80,80,80 -DTMPCH_THEME_NAME="Routing via blatto -> mul VPN" # Black
change_ns_script - 2bl-kam -DTMPCH_COLOR=239,154,154 -DTMPCH_THEME_NAME="Routing via blatto -> KAM" #Red
change_ns_script - itr_install -DTMPCH_COLOR=239,154,154 -DTMPCH_THEME_NAME="ITR install" #Red
#for x in 2{,untr-}bl{,-mul,-awn,-mn} 2untr
#do
	#gcc change_ns.c -o /usr/bin/net_$x -DTARGET_NAMESPACE=\"$x\" -lcap
	#add_permitions /usr/bin/net_$x
#done



install_ok
