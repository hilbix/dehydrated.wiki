# Public Domain

.PHONY: love
love:	all

.PHONY: all
all:	hook.sh config run.sh

hook.sh:	../domain/hook.sh
	rm -f '$@'
	cp -p '$<' '$@'

run.sh:		../domain/run.sh
	rm -f '$@'
	cp -p '$<' '$@'

config:	../domain/config Makefile
	grep -v '^#' '$<' | uniq | sed 's/^CONTACT_EMAIL=.*$$/CONTACT_EMAIL=webmaster@example.com/' > '$@'

