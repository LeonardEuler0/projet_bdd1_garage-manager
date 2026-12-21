# Garage Manager : PHP 8.2 + Apache + MariaDB dans le même conteneur (Render, plan gratuit)
# Les hébergeurs MySQL gratuits refusent CREATE TRIGGER (erreur 1419) :
# la base tourne donc ici, à côté d'Apache.
FROM php:8.2-apache

# MariaDB (serveur, client inclus), extension mysqli, mod_rewrite + .htaccess (adresses sans .php)
RUN apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server \
 && rm -rf /var/lib/apt/lists/* \
 && docker-php-ext-install mysqli \
 && a2enmod rewrite \
 && sed -i '/<Directory \/var\/www\/>/,/<\/Directory>/ s/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf

# Paramètres lus par connexion.php (compte MariaDB local au conteneur, inaccessible de l'extérieur)
ENV DB_HOST=127.0.0.1 \
    DB_PORT=3306 \
    DB_NAME=garage \
    DB_USER=garage \
    DB_PASSWORD=garage_local

# MariaDB réglée pour peu de mémoire (512 Mo sur le plan gratuit), écoute en local seulement
COPY docker/mariadb-garage.cnf /etc/mysql/mariadb.conf.d/99-garage.cnf

# Code de l'application
COPY . /var/www/html/

# Script de démarrage et import de la base pendant la construction de l'image
# (les tables, vues, 24 déclencheurs et données sont donc prêts dès le démarrage)
RUN mv /var/www/html/docker/demarrage.sh /usr/local/bin/demarrage.sh \
 && sed -i "s/\r$//" /usr/local/bin/demarrage.sh /etc/mysql/mariadb.conf.d/99-garage.cnf \
 && chmod +x /usr/local/bin/demarrage.sh \
 && rm -rf /var/www/html/docker \
 && chown -R www-data:www-data /var/www/html \
 && /usr/local/bin/demarrage.sh --initialiser-seulement

EXPOSE 10000
CMD ["/usr/local/bin/demarrage.sh"]
