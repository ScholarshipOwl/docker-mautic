# docker-mautic

Mautic 4 image based on `mautic/mautic:v4`, with PHP 7.4.33 rebuilt from
[remicollet/php-src-security](https://github.com/remicollet/php-src-security)
`PHP-7.4-security-backports` (EOL security fixes, including 19 Nov 2026).

`php -v` still reports `7.4.33` — the patches do not bump the version string.
Pin is `PHP_SECURITY_COMMIT` in the Dockerfile.

## Development

Build locally (PHP rebuild takes a while):

```bash
docker build -t scholarshipowl/mautic:v4.4.9-php74-20261119 .
```

Run a shell in the container:

```bash
docker run -it --entrypoint="" scholarshipowl/mautic:v4.4.9-php74-20261119 bash
```

## Publish

```bash
docker push scholarshipowl/mautic:v4.4.9-php74-20261119
```
