#!/bin/bash
# Moves this repository to /var/www/lostlabyrinth and serves the game as http://lostlabyrinth.test/
# with Apache (vhost web/deploy/lostlabyrinth.conf, mod_php).
#
# Run once from the repository:  sudo bash web/deploy/move-to-var-www.sh
# Afterwards open /var/www/lostlabyrinth in the editor instead of the old folder.
set -euo pipefail

SRC="$(cd "$(dirname "$0")/../.." && pwd)"
DST=/var/www/lostlabyrinth
HOST=lostlabyrinth.test

if [ "$(id -u)" -ne 0 ]; then echo "Bitte mit sudo ausführen." >&2; exit 1; fi
if [ "$SRC" != "$DST" ]; then
    if [ -e "$DST" ]; then echo "$DST gibt es schon - nichts verschoben." >&2; exit 1; fi
    echo "Verschiebe $SRC -> $DST"
    mv "$SRC" "$DST"
fi

# Apache (www-data) muss die Datenbank-Zugangsdaten lesen dürfen, sonst niemand
if [ -f "$DST/web/server/config.php" ]; then
    chgrp www-data "$DST/web/server/config.php"
    chmod 640 "$DST/web/server/config.php"
fi

echo "Richte den vHost $HOST ein"
install -m 644 "$DST/web/deploy/lostlabyrinth.conf" /etc/apache2/sites-available/lostlabyrinth.conf
a2ensite -q lostlabyrinth
a2enmod -q headers          # Cache-Control für den Client
grep -qw "$HOST" /etc/hosts || echo "127.0.0.1  $HOST" >> /etc/hosts

apache2ctl configtest
systemctl reload apache2
echo "Fertig: http://$HOST/"
