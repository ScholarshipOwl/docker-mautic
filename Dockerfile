# Mautic 5.2.12 with PHP 8.2.36 (19 Nov 2026 security release).
# Take PHP binaries from the official image; keep Mautic php.ini / conf.d.
# Sparkpost plugin is installed on top.

FROM php:8.2.36-apache-bookworm AS php-dist

FROM mautic/mautic:5.2.12-apache AS plugin-builder

COPY --from=php-dist /usr/local/bin/ /usr/local/bin/
COPY --from=php-dist /usr/local/lib/php/ /usr/local/lib/php/
COPY --from=php-dist /usr/lib/apache2/modules/libphp.so /usr/lib/apache2/modules/libphp.so

WORKDIR /var/www/html

RUN set -eux; \
    php -v; \
    curl -sS https://getcomposer.org/installer -o /tmp/composer-setup.php; \
    php /tmp/composer-setup.php --install-dir=/usr/local/bin --filename=composer; \
    composer require acquia/mc-cs-plugin-sparkpost

FROM mautic/mautic:5.2.12-apache

COPY --from=php-dist /usr/local/bin/ /usr/local/bin/
COPY --from=php-dist /usr/local/lib/php/ /usr/local/lib/php/
COPY --from=php-dist /usr/lib/apache2/modules/libphp.so /usr/lib/apache2/modules/libphp.so

COPY --chown=www-data:www-data --from=plugin-builder \
    /var/www/html/docroot/plugins/SparkpostBundle \
    /var/www/html/docroot/plugins/SparkpostBundle

RUN set -eux; \
    php -v; \
    php /var/www/html/bin/console cache:clear; \
    chown -R www-data:www-data /var/www/html/var/cache

CMD ["apache2-foreground"]
