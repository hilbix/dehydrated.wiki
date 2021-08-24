#!/bin/bash

cd "$(dirname "$(readlink -e "$0")")" || exit

export LC_ALL=C.UTF-8

exec dehydrated --config "$(readlink -e config)" "${@--c}"
