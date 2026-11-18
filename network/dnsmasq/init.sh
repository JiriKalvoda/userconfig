#!/bin/bash
cd "$(dirname "$0")"
. ../../userconfig-lib.sh
version 1
is_sysconfig=true
install_begin


confln resolv.conf /etc/
confln resolvconf.conf /etc/
confln dns.conf /etc/dnsmasq/
confln dns-in-2direct.conf /etc/dnsmasq/
confln dns-dnssec-in-2direct.conf /etc/dnsmasq/

gen_dns_in_namespace()
{
	netns="$1"
	upstream="$2"
	(
		echo "# DO NOT EDIT"
		echo "# generated from userconfig $(pwd)"
		echo no-hosts
		echo no-resolv
		echo server=$upstream
	) > /etc/dnsmasq/dns-in-$netns.conf
}

r gen_dns_in_namespace 2bl-mn 10.12.202.10
r gen_dns_in_namespace 2bl-mul 10.12.204.10
r gen_dns_in_namespace 2bl-kam 10.12.205.10
r gen_dns_in_namespace 2mp 192.168.11.1

init-service dnsmasq-dns root dnsmasq "--keep-in-foreground --conf-file=/etc/dnsmasq/dns.conf" ""
init-service -d dnsmasq-dns-in@ root ip "netns exec %i dnsmasq --keep-in-foreground --conf-file=/etc/dnsmasq/dns-in-%i.conf" ""
init-service -d dnsmasq-dns-dnssec-in@ root ip "netns exec %i dnsmasq --keep-in-foreground --conf-file=/etc/dnsmasq/dns-dnssec-in-%i.conf" ""

install_ok
