#!/usr/bin/env bash
# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  202410090953-git
# @@Author           :  CasjaysDev
# @@Contact          :  CasjaysDev <docker-admin@casjaysdev.pro>
# @@License          :  MIT
# @@ReadME           :
# @@Copyright        :  Copyright 2023 CasjaysDev
# @@Created          :  Mon Aug 28 06:48:42 PM EDT 2023
# @@File             :  05-custom.sh
# @@Description      :  Install PHP extensions for the upstream PHP runtime
# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
# shellcheck shell=bash
# shellcheck disable=SC2016
set -o pipefail

BIN_DIR="/usr/local/bin"
DOWNLOAD_LINK="https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions"
EXTENSIONS=(
  bcmath bz2 calendar dba enchant exif ffi ftp gd gettext gmp imap intl ldap
  mbstring memcached mcrypt mongodb mysqli odbc opcache pcntl pdo_dblib
  pdo_mysql pdo_odbc pdo_pgsql pdo_sqlite pgsql shmop snmp soap sockets
  sysvmsg sysvsem sysvshm tidy xdebug zip redis
)
EXT_ADDITIONAL=(@composer @fix_letsencrypt)
MISSING_EXTENSIONS=()

__php_extension_loaded() {
  local extension="${1:?Usage: __php_extension_loaded <extension>}"
  local php_name="$extension"
  [[ "$extension" == "opcache" ]] && php_name="Zend OPcache"
  php -r 'exit(extension_loaded($argv[1]) ? 0 : 1);' "$php_name"
}

if ! command -v php >/dev/null 2>&1; then
  echo "Cannot install PHP extensions: php is not installed" >&2
  exit 2
fi

if ! curl -q -sSLf "$DOWNLOAD_LINK" -o "$BIN_DIR/install-php-extensions"; then
  echo "Failed to download $BIN_DIR/install-php-extensions" >&2
  exit 1
fi
chmod +x "$BIN_DIR/install-php-extensions"

PHP_VERSION="$(php -r 'echo PHP_VERSION;')"
PHP_VERSION_ID="$(php -r 'echo PHP_VERSION_ID;')"
for ext in "${EXTENSIONS[@]}"; do
  if [[ "$ext" == "ffi" ]] && (( PHP_VERSION_ID < 80000 )); then
    continue
  fi
  if (( PHP_VERSION_ID >= 80600 )) && [[ "$ext" =~ ^(imap|memcached|mcrypt|redis|xdebug)$ ]]; then
    echo "Skipping $ext: the installer does not support it on PHP ${PHP_VERSION}" >&2
    continue
  fi
  if ! __php_extension_loaded "$ext"; then
    MISSING_EXTENSIONS+=("$ext")
  fi
done

if ((${#MISSING_EXTENSIONS[@]})); then
  echo "Installing PHP extensions: ${MISSING_EXTENSIONS[*]}"
  install-php-extensions "${MISSING_EXTENSIONS[@]}" || {
    echo "Failed to install required PHP extensions: ${MISSING_EXTENSIONS[*]}" >&2
    exit 1
  }
fi

install-php-extensions "${EXT_ADDITIONAL[@]}" || {
  echo "Failed to install additional PHP tools: ${EXT_ADDITIONAL[*]}" >&2
  exit 1
}

FAILED_EXTENSIONS=()
for ext in "${EXTENSIONS[@]}"; do
  if [[ "$ext" == "ffi" ]] && (( PHP_VERSION_ID < 80000 )); then
    continue
  fi
  if (( PHP_VERSION_ID >= 80600 )) && [[ "$ext" =~ ^(imap|memcached|mcrypt|redis|xdebug)$ ]]; then
    continue
  fi
  if ! __php_extension_loaded "$ext"; then
    FAILED_EXTENSIONS+=("$ext")
  fi
done

if ((${#FAILED_EXTENSIONS[@]})); then
  echo "PHP extensions are not loaded: ${FAILED_EXTENSIONS[*]}" >&2
  exit 1
fi

php -m
