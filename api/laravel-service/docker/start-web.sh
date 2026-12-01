#!/bin/sh
set -eu

mkdir -p /run/php
php-fpm -D

exec nginx -g 'daemon off;'
