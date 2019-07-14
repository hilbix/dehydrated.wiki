# Public Domain

.PHONY: love
love:	all

.PHONY: all
all:	hook.sh config

hook.sh:	../domain/hook.sh
	rm -f "$@"
	cp -p "$<" "$@"

config:	../domain/config
	grep -v '^#' '$<' | uniq | sed 's/^CONTACT_EMAIL=.*$$/CONTACT_EMAIL=webmaster@scylla-charybdis.com/' > '$@'

