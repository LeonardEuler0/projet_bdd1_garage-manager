#!/bin/bash
# Démarre MariaDB, crée la base « garage » si elle n'existe pas, puis lance Apache.
# Avec --initialiser-seulement (utilisé à la construction de l'image) : crée la base puis arrête MariaDB.
set -e

SQL="${SQL_GARAGE:-/var/www/html/sql/garage_complet.sql}"

# 1. Démarrer MariaDB en arrière-plan
mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld
mariadbd-safe --user=mysql >/dev/null 2>&1 &
for i in $(seq 1 30); do
    mariadb-admin ping --silent >/dev/null 2>&1 && break
    sleep 1
done

# 2. Créer la base si elle n'existe pas encore
if ! mariadb -e "USE garage" 2>/dev/null; then
    echo "Import de la base garage (tables, vues, déclencheurs, données)..."
    mariadb < "$SQL"
fi
# Compte utilisé par l'application (connexion locale uniquement)
mariadb -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
            CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
            GRANT ALL PRIVILEGES ON garage.* TO '${DB_USER}'@'127.0.0.1';
            GRANT ALL PRIVILEGES ON garage.* TO '${DB_USER}'@'localhost';
            FLUSH PRIVILEGES;"

if [ "$1" = "--initialiser-seulement" ]; then
    mariadb-admin shutdown
    exit 0
fi

# 3. Apache écoute sur le port donné par Render (10000 par défaut)
PORT="${PORT:-10000}"
sed -ri "s/^Listen .*/Listen ${PORT}/" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:[0-9]+>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

echo "Garage Manager démarré sur le port ${PORT}"
exec apache2-foreground
