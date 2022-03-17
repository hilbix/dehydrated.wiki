#!/bin/bash
#
# How to use this hook:
#
# 1) create user 'letsencrypt' in group 'letsencrypt' on the destination.
#	Example: (change 1666 accordingly or remove these options to use the system specific IDs)
#
#	groupadd --gid 1666 letsencrypt
#	useradd -u 1666 -c '' -d /etc/letsencrypt -e '' -g letsencrypt -s /usr/sbin/nologin letsencrypt
#
#	This gives the example /etc/passwd:
#
#	letsencrypt:x:1666:1666::/etc/letsencrypt:/usr/sbin/nologin
#
# 2) Restrict the group 'letsencrypt' to SFTP-only in destination:
#	example entry for /etc/sshd/sshd.config:
#
#	Match Group letsencrypt
#	#  PrintMotd no
#	#  AuthorizedKeysFile auth_%u
#	  AllowTcpForwarding no
#	  X11Forwarding no
#	  ChrootDirectory %h
#	  ForceCommand internal-sftp -u 022
#
# 3) On the destination, as root, create directory /etc/letsencrypt
#	mkdir -m 755 /etc/letsencrypt
#	cd /etc/letsencrypt
#	mkdir -m 750 .ssh
#	chown letsencrypt:letsencrypt .ssh
#	mkdir -m 2755 certs
#	chown letsencrypt:wwwrun certs
#	mkdir -m 755 web
#	chown letsencrypt:letsencrypt web
#
# That's it.  Now all you need to do is, to read the certs from certs/
# and route requests to /.well-known/ to the web/.well-known/ directory.
#
# Notes:
#
# The routing of the requests are done on my loadbalancer using HAproxy and NginX.
# (As ssh-requests to my public web-services always terminate on the LB anyway.)
#
# If you do not want to open SSH on your Loadbalancers, you can use a jumphost,
# just use .ssh/config on your machine where this here runs on.
#
# Only chrooted SFTP access is required on the LB, so this is a very low security risk!


sftpdeploy()
{
  all="${3%.pem}full.pem"
  cat "$3" "$5" > "$all"
  dh=()
  for a in dhparam2048.pem dhparam4096.pem
  do
	[ -f "${3%/*}/$a" ] && dh+=("${3%/*}/$a")
  done

  for a in "$3" "$4" "$5" "$6" "$all" "${dh[@]}"
  do
	echo "put '$a' 'certs/$2/'"
  done
  for a in "$3" "$all" "${dh[@]}"
  do
	echo "chmod 640 'certs/$2/${a##*/}'"
  done
  for a in "$4" "$5" "$6"
  do
	echo "chmod 644 'certs/$2/${a##*/}'"
  done
}

HERE="$(dirname "$0")" &&
while

case "$1" in
(deploy_challenge)	sftp -b- -o StrictHostKeyChecking=no "letsencrypt@$2" <<<"put '.acme-challenges/$3' 'web/.well-known/acme-challenge/'";;
(clean_challenge)	sftp -b- "letsencrypt@$2" <<<"rm 'web/.well-known/acme-challenge/$3'";;
(deploy_cert)		sftp -b- "letsencrypt@$2" <<<"mkdir 'certs/$2'"
			sftp -b- "letsencrypt@$2" < <(sftpdeploy "$@") && touch "updates/$2"
			;;
(startup_hook)		true;;	# ignored for now
(unchanged_cert)	true;;	# ignored for now
(generate_csr)		true;;	# ignored for now
(exit_hook)		true;;	# ignored for now
(this_hookscript_is_broken__dehydrated_is_working_fine__please_ignore_unknown_hooks_in_your_script)	true;;
(sync_cert)		sync;;	# not much to do here
(*)			printf 'WARNING! Unknown hook ignored: %q\r\n' "$1" >&2;;
esac && exit

{
  printf '\r\nerror code %s, call was:\r\n' "$?"
  printf ' %q\r\n' "$0" "$@"
  printf 'Press Return to retry, EOF to exit: '
} >&2
read	# fails if no stdin/tty, this is intentional

do echo RETRYING >&2; done

