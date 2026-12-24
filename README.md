<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/banner-dark.svg">
  <img src=".github/assets/banner-light.svg" width="100%" alt="ye3ipsec-wan — Run a strongSwan VPN gateway in a container">
</picture>

**Run a strongSwan VPN gateway for remote users and sites.**

<a href="#quick-start">Quick start</a> · <a href="guide/README.md">Reference</a> · <a href="https://github.com/arumes31/ye3ipsec-wan/issues">Support</a>

</div>

[![CI][badge-ci]][ci-link] [![GHCR][badge-pkg]][pkg-link] [![GitHub stars][badge-stars]][stars-link] [![Issues][badge-issues]][issues-link] [![MIT license][badge-license]][license-link]

<details>
<summary>Contents</summary>

- [Features](#features)
- [How it works](#how-it-works)
- [Quick start](#quick-start)
- [Installation](#installation)
- [Configuration](#configuration)
- [Documentation](#documentation)
- [Contributing and support](#contributing-and-support)
- [License](#license)

</details>

## Features

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/features-dark.svg">
  <img src=".github/assets/features-light.svg" width="100%" alt="ye3ipsec-wan feature overview: Remote access, Site-to-site, Wire-speed routing, Multiple tunnels, Container logs, nftables firewall">
</picture>

- Accept remote-access and site-to-site IPsec connections using strongSwan.
- Configure authentication and firewall behavior per deployment.
- Keep host module loading separate from container permissions, and persist the strongSwan configuration and certificates.

## How it works

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/how-it-works-dark.svg">
  <img src=".github/assets/how-it-works-light.svg" width="100%" alt="ye3ipsec-wan illustrated workflow: Prepare Linux host, Start the gateway, Add VPN peers">
</picture>

Prepare the Linux host and its IPsec modules, then start the container with only the required network capabilities. Configure clients after you have copied the server's trust material over a private channel.

## Quick start

Use a **Linux** host with Docker and Compose v2. Confirm UDP 500/4500 are not used by an existing VPN, and review the [host prerequisite and security notes](#host-and-network-prerequisites) before exposing the gateway.

On a dedicated test host, load and verify the host modules first:

```sh
sudo modprobe -a af_key xfrm_user esp4 esp6 ah4 ah6 xfrm4_tunnel xfrm6_tunnel ip_tables ip6_tables iptable_nat iptable_mangle nf_tables
```

Clone this repository or copy the example below to a new `docker-compose.yml`. Create a private `.env` file with `Y_EAP_USERS` set to your own unique `username:password` entry (or space-separated entries). Then run:

```sh
docker compose config --quiet && docker compose up -d
docker compose logs --tail 50 ipsec
```

## Installation

<details open>
<summary>Docker Compose (GHCR)</summary>

[GHCR](https://github.com/arumes31/ye3ipsec-wan/pkgs/container/ye3ipsec-wan) publishes **linux/amd64 and linux/arm64**. Tags such as `1.1.7` and `latest` are rebuilt from `main`, so pin a digest. The digest below (`sha256:cb4e056a22a00b2c9784719153cac303fa84f33f8844a21c2c51d5c97fc5bc0e`, strongSwan 6.2.0, verified 2026-12-24) is an immutable pin.

```yaml
services:
  ipsec:
    image: ghcr.io/arumes31/ye3ipsec-wan@sha256:cb4e056a22a00b2c9784719153cac303fa84f33f8844a21c2c51d5c97fc5bc0e
    cap_add: [NET_ADMIN, NET_RAW]       # Do not use privileged mode or mount /lib/modules.
    sysctls:
      net.ipv4.ip_forward: "1"
      net.ipv6.conf.all.forwarding: "1"
    ports:
      - "500:500/udp"                   # IKE
      - "4500:4500/udp"                 # NAT traversal
    environment:
      Y_FIREWALL_ENABLE: "yes"
      Y_SHOW_CRED: "no"                 # Do not print credentials.
      Y_EAP_USERS: "${Y_EAP_USERS:?Set Y_EAP_USERS in .env}"
    volumes:
      - vpn_config:/etc/swanctl         # Persist certificates and connection state.
    restart: unless-stopped
volumes:
  vpn_config:
```

The same example is tracked as [docker-compose.yml](docker-compose.yml). Back up the volume and save the old image digest before switching versions. Run `docker compose pull && docker compose up -d` only after selecting the new image and confirming the host and client requirements.

</details>

<details>
<summary>Docker run / Podman alternatives</summary>

The [operator reference](guide/README.md#ref-simple-usage) contains the Docker and rootless Podman examples, optional IPv6 networking, and client configuration. Replace all illustrative credentials before use.

</details>

### Host and network prerequisites

- Host IPsec/XFRM and firewall modules must be available before starting the container. Diagnostic commands or privilege escalation inside the container are not substitutes.
- Grant only the documented network capabilities. Check the host firewall and any upstream NAT configuration. Avoid changing the routing or firewall of a live VPN while testing.
- Keep VPN credentials and certificates off public issue threads. Use DNS and certificate settings appropriate to the target clients before connecting them.

## Configuration

| Variable | Default | Required | Description |
| --- | --- | --- | --- |
| `Y_EAP_USERS` | Unset | EAP example | Space-separated `username:password` entries. |
| `Y_FIREWALL_ENABLE` | `no` in image | No | Enables container-managed firewall rules; sample sets `yes`. |
| `Y_SHOW_CRED` | `no` | No | Keep disabled outside a disposable test. |

Use the [repository environment template](src/templates/bypass_container_env.sh) and [entrypoint](src/entrypoint.sh) for actual variable names. This project is a fork of [palw3ey/ye3ipsec](https://github.com/palw3ey/ye3ipsec).

## Documentation

- [Operator reference: client setup and troubleshooting](guide/README.md#ref-test)
- [Site-to-site examples for FortiGate and Cisco](guide/README.md#ref-remote-site-configuration-examples)
- [Container build](Dockerfile) and [test fixture](tests/entrypoint_test.sh)

## Contributing and support

Open an [issue](https://github.com/arumes31/ye3ipsec-wan/issues) with the app version, platform, and reproducible steps. Remove credentials, tokens, private hosts, and personal data from logs. Report vulnerabilities through [SECURITY.md](SECURITY.md), not a public issue.

For implementation changes, use the test and development instructions in the [reference](guide/README.md).

## Star history

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=arumes31/ye3ipsec-wan&amp;type=Date&amp;theme=dark">
  <img src="https://api.star-history.com/svg?repos=arumes31/ye3ipsec-wan&amp;type=Date" alt="Star history for ye3ipsec-wan">
</picture>

## License

[MIT](LICENSE).

[badge-ci]: https://img.shields.io/github/actions/workflow/status/arumes31/ye3ipsec-wan/docker-image.yml?branch=main&style=flat-square&labelColor=black&logo=githubactions
[ci-link]: https://github.com/arumes31/ye3ipsec-wan/actions/workflows/docker-image.yml
[badge-pkg]: https://img.shields.io/badge/GHCR-ye3ipsec--wan-2486ed?style=flat-square&labelColor=black&logo=docker
[pkg-link]: https://github.com/arumes31/ye3ipsec-wan/pkgs/container/ye3ipsec-wan
[badge-stars]: https://img.shields.io/github/stars/arumes31/ye3ipsec-wan?style=flat-square&labelColor=black&logo=github
[stars-link]: https://github.com/arumes31/ye3ipsec-wan/stargazers
[badge-issues]: https://img.shields.io/github/issues/arumes31/ye3ipsec-wan?style=flat-square&labelColor=black&logo=github
[issues-link]: https://github.com/arumes31/ye3ipsec-wan/issues
[badge-license]: https://img.shields.io/github/license/arumes31/ye3ipsec-wan?style=flat-square&labelColor=black
[license-link]: LICENSE
