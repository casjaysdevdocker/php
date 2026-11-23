## Project description

This project provides containerized PHP-FPM images for running PHP applications with a configurable set of PHP extensions.

## Project variables

- project_name: php
- project_org: casjaysdevdocker
- internal_name: php
- internal_org: casjaysdevdocker

## Business logic

- Provide a latest PHP image and version-specific images so users can select a compatible PHP release.
- Provide PHP-FPM and support installing and enabling the configured PHP extensions for the selected PHP runtime.
- The compatible upstream base image tag family is `php:*‑fpm‑alpine` (for example, `php:8-fpm-alpine`).
