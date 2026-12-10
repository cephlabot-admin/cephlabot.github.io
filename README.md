# public verification keys

**Status: In development.**

This repository intentionally publishes public verification keys for household
integrations through GitHub Pages. Private keys and application credentials belong
in the integration operator's secure runtime storage, never in this repository.

## Tesla Fleet public key

- Source: [`.well-known/appspecific/com.tesla.3p.public-key.pem`](.well-known/appspecific/com.tesla.3p.public-key.pem)
- Published copy: [Tesla Fleet public key](https://cephlabot-admin.github.io/cephlabot.github.io/.well-known/appspecific/com.tesla.3p.public-key.pem)
- Tesla registration path: `/.well-known/appspecific/com.tesla.3p.public-key.pem`
  at the root of the app's registered domain.

The published copy is served under a GitHub Pages project path. The previously
listed `cephlabot.github.io` root URL returned HTTP 404 on 2026-12-09.

Tesla requires a PEM-encoded EC public key on the `prime256v1` (`secp256r1`)
curve to remain available at this path. Keep `.nojekyll` in place for the static
publication. The hosted public key, Tesla partner registration, the application's
signing key and the keys paired with vehicles are separate parts of the integration.

See Tesla's [virtual-key developer guide](https://developer.tesla.com/docs/fleet-api/virtual-keys/developer-guide)
and [partner endpoints](https://developer.tesla.com/docs/fleet-api/endpoints/partner-endpoints).

## Validation

The **Validate public key** CI check runs on pull requests and pushes to `main`.
Run the same check locally with Git, Bash and OpenSSL 3:

```sh
bash scripts/validate-public-key.sh
```

It requires the publication marker and exact key path, a single valid PEM public
key on the required curve, and no PEM private-key headers in tracked files. This
is a bounded source check: it does not contact Tesla, test the live URL, establish
key ownership or confirm vehicle pairing. CI uses no integration credentials and
does not publish or rotate keys.

## Operator-controlled rotation and rollback

The designated `cephlabot` integration operator owns key changes:

1. Record the previous source revision and public-key fingerprint, confirm secure
   custody of the matching private keys outside Git, and plan the signing-service,
   partner-registration and vehicle-pairing cutover using Tesla's current guidance.
2. Propose the replacement **public** key through a pull request. Review the key's
   provenance and passing validation before an operator-approved merge. Preserve
   the exact publication path and `.nojekyll`.
3. After Pages deployment, verify the HTTPS response and expected public-key
   fingerprint. Use Tesla's authenticated partner `public_key` endpoint from the
   authorized operational environment to check registration, and complete the
   applicable vehicle pairing and integration verification. Keep credentials and
   vehicle identifiers out of this repository and CI logs.

A Git revert can restore previously published bytes after deployment; it does
not reverse Tesla registration, change the application's signing key, or restore
or remove keys already paired with vehicles. Before declaring a rollback complete,
the operator must reconcile those states and verify the integration. Tesla's guide
documents vehicle-key removal and application-access revocation; do not assume a
repository revert performs either operation.
