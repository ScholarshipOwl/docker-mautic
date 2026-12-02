# docker-mautic

Mautic 5.2.12 image with PHP **8.2.36** (19 Nov 2026 security release)
taken from `php:8.2.36-apache-bookworm`, plus the Sparkpost plugin.

Upstream `mautic/mautic:5.2.12-apache` still ships PHP 8.2.35.

## Development

Build locally:


```bash
docker build --pull -t scholarshipowl/mautic:5.2.12-20261119 .
```

Run a shell in the container:

```bash
docker run -it --entrypoint="" scholarshipowl/mautic:5.2.12-20261119 bash
```

Check PHP version:

```bash
docker run --rm --entrypoint="" scholarshipowl/mautic:5.2.12-20261119 php -v
```

## Publish

```bash
docker push scholarshipowl/mautic:5.2.12-20261119
```
