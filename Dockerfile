# Image officielle PHP avec Apache (pour Render)
FROM php:8.2-apache

# Extension mysqli, utilisée par l'application
RUN docker-php-ext-install mysqli && docker-php-ext-enable mysqli

# Copie du code dans le dossier web d'Apache
COPY . /var/www/html/

EXPOSE 80