#!/bin/bash

sftpdeploy()
{
all="${3%.pem}full.pem"
cat "$3" "$5" > "$all"

for a in "$3" "$4" "$5" "$6" "$all"
do
	echo "put '$a' 'certs/$2/'"
done
for a in "$3" "$all"
do
	echo "chmod 640 'certs/$2/${a##*/}'"
done
for a in "$4" "$5" "$6"
do
	echo "chmod 644 'certs/$2/${a##*/}'"
done
}

HERE="$(dirname "$0")" &&
case "$1" in
deploy_challenge)	sftp -b- -o StrictHostKeyChecking=no "letsencrypt@$2" <<<"put '.acme-challenges/$3' 'web/.well-known/acme-challenge/'";;
clean_challenge)	sftp -b- "letsencrypt@$2" <<<"rm 'web/.well-known/acme-challenge/$3'";;
deploy_cert)		sftp -b- "letsencrypt@$2" <<<"mkdir 'certs/$2'"
			sftp -b- "letsencrypt@$2" < <(sftpdeploy "$@")
			;;
unchanged_cert)		true;;	# just ignore
*)			false;;
esac && exit

{
echo
echo "error code $?, call was:"
printf ' %q' "$0" "$@"
echo "Press Return to continue"
} >&2
read
