#!/bin/bash
set -e
umask 077
B=$(pg_config --bindir)
D=$(mktemp -d)
export QA_LOCAL_PASSWORD_FILE="$D/pw"
python -c 'import secrets; print(secrets.token_urlsafe(32))' >"$D/pw"
"$B/initdb" -D "$D/iso" --no-locale -E UTF8 -A scram-sha-256 --pwfile="$D/pw" -U postgres >/dev/null
"$B/pg_ctl" -D "$D/iso" -l "$D/log" -o "-c unix_socket_directories='' -c listen_addresses=127.0.0.1 -p 55479" start
trap '"$B/pg_ctl" -D "$D/iso" stop;rm -rf "$D"' EXIT
"$@"
