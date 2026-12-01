#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
key='.well-known/appspecific/com.tesla.3p.public-key.pem'

fail() {
  printf 'ERROR: %s\n' "$1" >&2
  exit 1
}

[[ -f .nojekyll && ! -L .nojekyll ]] || fail 'Missing regular .nojekyll file.'
[[ -f "$key" && ! -L "$key" ]] || fail 'Missing regular public key at the required Tesla path.'

# Check tracked files without printing matching key material.
scan_status=0
git grep --quiet --text --extended-regexp -- '-----BEGIN ([A-Z0-9]+ )*PRIVATE KEY-----' || scan_status=$?
case "$scan_status" in
  0) fail 'A tracked file contains a PEM private-key header.' ;;
  1) ;;
  *) fail 'Unable to check tracked files for private-key headers.' ;;
esac

[[ "$(head -n 1 "$key")" == '-----BEGIN PUBLIC KEY-----' ]] || fail 'Expected a PEM PUBLIC KEY header.'
[[ "$(tail -n 1 "$key")" == '-----END PUBLIC KEY-----' ]] || fail 'Expected a PEM PUBLIC KEY footer.'
[[ "$(grep -c -x -- '-----BEGIN PUBLIC KEY-----' "$key")" == 1 ]] || fail 'Expected exactly one public-key block.'
[[ "$(grep -c -x -- '-----END PUBLIC KEY-----' "$key")" == 1 ]] || fail 'Expected exactly one public-key block.'

openssl pkey -pubin -in "$key" -pubcheck -noout >/dev/null 2>&1 || fail 'OpenSSL rejected the public key.'
details=$(openssl pkey -pubin -in "$key" -text -noout)
grep -Fq 'ASN1 OID: prime256v1' <<< "$details" || fail 'Tesla requires an EC prime256v1 public key.'

printf 'Public-key publication checks passed.\n'
