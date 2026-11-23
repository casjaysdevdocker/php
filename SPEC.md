# Project-specific rule overrides

## PHP image variants and base

- AI.md rule 7 exception: this repository publishes PHP version variants alongside the `latest` image.
- AI.md rule 8 exception: these images may use the upstream `php:<version>-fpm-alpine` base because the PHP-FPM runtime and its extension tooling are required to install and enable the configured PHP modules.
