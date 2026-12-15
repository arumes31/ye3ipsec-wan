# Security Policy

## Reporting a vulnerability

Report suspected vulnerabilities privately through GitHub Security Advisories.
Do not include VPN credentials, private keys, packet captures, or production
configuration in a public issue.

## Credential handling

Credentials are not written to the container logs unless `Y_SHOW_CRED=yes` is
set explicitly (not recommended, logs are often shipped to other systems).
Generated credentials are stored, readable by root only, under
`/etc/swanctl/ye3ipsec-wan/credential`, `/etc/swanctl/conf.d`,
`/etc/swanctl/private` and `/etc/swanctl/pkcs12`. With `Y_IGNORE_CONFIG=yes` the
entrypoint does not tighten permissions of an existing volume, so restrict
existing secret files and directories yourself (`chmod -R go-rwx`).

Anyone with access to the container runtime socket or the persistent swanctl
volume can read these secrets and must be treated as a privileged administrator.
Retrieve only the required file through an interactive exec session and never
copy credential output into CI or centralized logs.

Older images printed credentials by default (`Y_SHOW_CRED=yes`). Review retained
runtime logs and rotate every value that may have been captured.

## Supply chain

Published images include SBOM and provenance attestations.
