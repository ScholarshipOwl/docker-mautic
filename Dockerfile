# Rebuild PHP 7.4.33 inside Mautic 4 with remicollet EOL security backports.
# Covers CVE-2026-109618 / CVE-2026-109619 and the 19 Nov 2026 advisories
# backported from 8.2.36 (see remicollet/php-src-security NEWS).
# Mautic itself stays on v4.
# php -v remains 7.4.33; the patches do not change the version string.
# session.upload_progress.enabled stays off by default.

FROM mautic/mautic:v4 AS php-build

# Tip of PHP-7.4-security-backports as of 2026-11-20 (includes 8.2.36 backports).
ARG PHP_SECURITY_COMMIT=9a0a020ff74083b9d30666c041b515f0ff8f4d3c

RUN set -eux; \
    { \
        echo 'deb http://archive.debian.org/debian bullseye main'; \
        echo 'deb http://archive.debian.org/debian bullseye-updates main'; \
        echo 'deb http://archive.debian.org/debian-security bullseye-security main'; \
    } > /etc/apt/sources.list; \
    echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        $PHPIZE_DEPS git autoconf bison \
        libargon2-dev libcurl4-openssl-dev libonig-dev libreadline-dev libsodium-dev \
        libsqlite3-dev libssl-dev libxml2-dev zlib1g-dev \
    ; \
    case "$(php-config --configure-options)" in \
        *--with-apxs2*) apt-get install -y --no-install-recommends apache2-dev ;; \
    esac; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    git init -q /usr/src/php; \
    cd /usr/src/php; \
    git remote add origin https://github.com/remicollet/php-src-security.git; \
    git fetch -q --depth 1 origin "$PHP_SECURITY_COMMIT"; \
    git checkout -q FETCH_HEAD; \
    rm -rf .git

RUN set -eux; \
    export CFLAGS="$PHP_CFLAGS" CPPFLAGS="$PHP_CPPFLAGS" LDFLAGS="$PHP_LDFLAGS"; \
    configureOptions="$(php-config --configure-options)"; \
    cd /usr/src/php; \
    ./buildconf --force; \
    mkdir -p /out/usr/src; \
    tar -cJf /out/usr/src/php.tar.xz -C /usr/src --exclude=.docker-delete-me \
        --transform 's,^php,php-7.4.33,' php; \
    debMultiarch="$(dpkg-architecture --query DEB_BUILD_MULTIARCH)"; \
    [ -e /usr/include/curl ] || [ -e /usr/local/include/curl ] \
        || ln -sT "/usr/include/$debMultiarch/curl" /usr/local/include/curl; \
    ./configure $configureOptions; \
    make -j "$(nproc)"; \
    mkdir -p /out/etc/apache2/mods-available; \
    make INSTALL_ROOT=/out install-sapi install-binaries install-build \
        install-headers install-programs install-modules; \
    rm -rf /out/etc; \
    find /out -type f -perm '/0111' -exec strip --strip-all '{}' + || :

FROM mautic/mautic:v4

COPY --from=php-build /out/ /

RUN set -eux; \
    { \
        echo 'deb http://archive.debian.org/debian bullseye main'; \
        echo 'deb http://archive.debian.org/debian bullseye-updates main'; \
        echo 'deb http://archive.debian.org/debian-security bullseye-security main'; \
    } > /etc/apt/sources.list; \
    echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until; \
    apt-get update; \
    apt-get install -y xtail; \
    rm -rf /var/lib/apt/lists/*; \
    pecl install --force redis; \
    rm -rf /tmp/pear; \
    docker-php-ext-enable redis; \
    php -v; \
    php -m; \
    php -i | grep -E 'session.upload_progress.enabled'

# Copy application files into the web root.
RUN tar cf - --one-file-system --exclude="./media" --exclude="./var/spool" --exclude="./var/tmp/imports" -C /usr/src/mautic . | tar xf -

CMD ["apache2-foreground"]
