[← Back to the README](../README.md)

<a id="ref-ye3ipsec-wan"></a>
# ye3ipsec-wan

![Build Status](https://github.com/arumes31/ye3ipsec-wan/actions/workflows/docker-image.yml/badge.svg)
![Security Scan](https://github.com/arumes31/ye3ipsec-wan/actions/workflows/security.yml/badge.svg)
![License](https://img.shields.io/github/license/arumes31/ye3ipsec-wan)
![Container](https://img.shields.io/badge/ghcr.io-arumes31%2Fye3ipsec--wan-2496ED?logo=docker&logoColor=white)

**Modernized IPSec Site-to-Site & Remote Access gateway based on strongSwan 6.2.0 and Alpine 3.25.**

Support for multiple tunnels, nftables, and automatic WAN routing. Optimized for performance and security with high-security cipher suites by default.

---

> **Credits**: This project is a modernized fork of [palw3ey/ye3ipsec](https://github.com/palw3ey/ye3ipsec).

---

<a id="ref-simple-usage"></a>
# Simple usage

Load the needed kernel modules on the host first, so the container does not need `SYS_MODULE`, `SYS_ADMIN` or a `/lib/modules` mount (see Prerequisite (legacy document not in current main)) :
```bash
sudo modprobe -a af_key xfrm_user esp4 esp6 ah4 ah6 xfrm4_tunnel xfrm6_tunnel ip_tables ip6_tables iptable_nat iptable_mangle nf_tables
```

Create a remote access connection with EAP (mschapv2) authentication :

```bash
# Podman rootless command
podman run -dt \
  --runtime=/usr/bin/crun --network=pasta \
  --cap-add=NET_ADMIN,NET_RAW \
  --sysctl net.ipv4.ip_forward=1 --sysctl net.ipv6.conf.all.forwarding=1 \
  -p 500:500/udp -p 4500:4500/udp -e Y_FIREWALL_ENABLE=yes \
  -e Y_EAP_USERS="tux1:StrongPassword1 tux2:StrongPassword2" \
  --name myipsec ghcr.io/arumes31/ye3ipsec-wan
```
```bash
# Docker command
docker run -dt \
  --cap-add=NET_ADMIN --cap-add=NET_RAW \
  --sysctl net.ipv4.ip_forward=1 --sysctl net.ipv6.conf.all.forwarding=1 \
  -p 500:500/udp -p 4500:4500/udp -e Y_FIREWALL_ENABLE=yes \
  -e Y_EAP_USERS="tux1:StrongPassword1 tux2:StrongPassword2" \
  --name myipsec ghcr.io/arumes31/ye3ipsec-wan
```
```bash
# to auto-generate 10 random EAP users, add : -e Y_EAP_USERS_RANDOM=10
# to auto-generate 30 random RSA certificate users, add : -e Y_CERT_USERS_RANDOM=30
# to auto-generate 50 random PSK users, add : -e Y_PSK_USERS_RANDOM=50

# to see the logs : run this below command (replace docker by podman if you use podman)
docker logs myipsec

# credentials are not printed in the logs by default (Y_SHOW_CRED=no), read them inside the container :
docker exec myipsec sh -c 'ls /etc/swanctl/ye3ipsec-wan/credential ; cat /etc/swanctl/conf.d/eap*.conf'

# to see Strongswan logs (press these 2 keys to exit logs viewing : Ctrl C)
docker exec -it myipsec swanctl --log
```

---
<details><summary>[optional] You can customize the network to match your home or business ip address assignment. Click</summary>
&nbsp;

```bash
# Podman rootless command

# Using pasta
# adapt this line and include it to the container's option :
--network=pasta:--config-net,--map-gw,--address=10.3.192.254,--address=fd00::a03:c0fe -e Y_POOL_IPV4=10.2.193.0/24 -e Y_POOL_IPV6=fd00::a02:c100/120 -e Y_POOL_DNS4="1.1.1.1, 8.8.8.8" -e Y_POOL_DNS6="2606:4700:4700::1111, 2001:4860:4860::8888"

# If you don't want to use pasta then :
# adapt and run this to create a network
podman network create --ipv6 --subnet=10.2.192.0/23 --subnet=fd00::a02:c000/119 mynet46

# remove --network=pasta in the container's option, and add/adapt this line :
 -e Y_FIREWALL_NAT=no --network=mynet46 --ip 10.2.192.254 --ip6 fd00::a02:c0fe -e Y_POOL_IPV4=10.2.193.0/24 -e Y_POOL_IPV6=fd00::a02:c100/120 -e Y_POOL_DNS4="1.1.1.1, 8.8.8.8" -e Y_POOL_DNS6="2606:4700:4700::1111, 2001:4860:4860::8888"
```

For Docker, see how to enable ipv6 (legacy document not in current main)
```bash
# Docker command

# adapt and run this to create a network
docker network create --ipv6 --subnet=10.2.192.0/23 --subnet=fd00::a02:c000/119 mynet46

# adapt this line and include it to the container's option :
--network=mynet46 --ip 10.2.192.254 --ip6 fd00::a02:c0fe -e Y_POOL_IPV4=10.2.193.0/24 -e Y_POOL_IPV6=fd00::a02:c100/120 -e Y_POOL_DNS4="1.1.1.1, 8.8.8.8" -e Y_POOL_DNS6="2606:4700:4700::1111, 2001:4860:4860::8888"
```
</details>

---

<a id="ref-test"></a>
# Test

---

[tip] You can avoid step 1) and 2) if you have Let's Encrypt certificates. See HOWTOs (legacy document not in current main)

---

1) On the host, show the content of the ca certificate
```bash
# Podman command :
podman exec -it myipsec cat /etc/swanctl/x509ca/caCert.pem
```

```bash
# Docker command :
docker exec -it myipsec cat /etc/swanctl/x509ca/caCert.pem
```

2) On Windows, open Notepad and paste the content, save the file as `caCert.crt`. Double clic on the crt file (or use certlm.msc) to import the certificate to : Local Computer > Trusted Root Certificate<br>

3) On Windows start menu type "add VPN connection", fill in the fields :
   - connection name : EAP Test
   - server name or address : Type the VPN server external ip address (or domain if using Let's Encrypt certificates)
   - VPN type : select "IKEv2"
   - Type of sign-in info : select "User name and password"
   - User name : type "tux1"
   - Password : type "StrongPassword1"
   - Save
   - Select "EAP Test" and Connect

4) [optional] To enable Split-Tunneling on Windows

```powershell
# Run powershell as administrator, and type
Set-VPNConnection -Name "EAP Test" -SplitTunneling $True
```


---

<a id="ref-remote-site-configuration-examples"></a>
# Remote Site Configuration Examples

To connect a 3rd party device to **ye3ipsec-wan**, use the following configuration snippets. These match the default security proposals (CNSA compliant).

<a id="ref-fortigate-cli"></a>
## FortiGate (CLI)
```bash
config vpn ipsec phase1-interface
    edit "To-IPSec-WAN"
        set interface "wan1"
        set ike-version 2
        set peertype any
        set net-device disable
        set proposal aes256gcm-prfsha384
        set dhgrp 20
        set remote-gw <DOCKER_PUBLIC_IP>
        set psksecret <YOUR_SECRET>
    next
end

config vpn ipsec phase2-interface
    edit "To-IPSec-WAN-P2"
        set phase1name "To-IPSec-WAN"
        set proposal aes256gcm
        set dhgrp 20
        set src-subnet <LOCAL_LAN>
        set dst-subnet 0.0.0.0 0.0.0.0
    next
end
```

<a id="ref-cisco-ios-ikev2"></a>
## Cisco IOS (IKEv2)
```plaintext
crypto ikev2 proposal YE3-PROPOSAL
 encryption aes-gcm-256
 prf sha384
 group 20

crypto ikev2 policy YE3-POLICY
 match address local <REMOTE_SITE_WAN_IP>
 proposal YE3-PROPOSAL

crypto ikev2 profile YE3-PROFILE
 match identity remote address <DOCKER_PUBLIC_IP> 255.255.255.255
 identity local address <REMOTE_SITE_WAN_IP>
 authentication local pre-share password <YOUR_SECRET>
 authentication remote pre-share password <YOUR_SECRET>

crypto ipsec transform-set YE3-TS esp-gcm 256
 mode tunnel

crypto ipsec profile YE3-IPSEC-PROFILE
 set transform-set YE3-TS
 set ikev2-profile YE3-PROFILE

interface Tunnel1
 ip address <TUNNEL_IP> 255.255.255.252
 tunnel source <WAN_INTERFACE>
 tunnel destination <DOCKER_PUBLIC_IP>
 tunnel mode ipsec ipv4
 tunnel protection ipsec profile YE3-IPSEC-PROFILE
```

<a id="ref-features"></a>
## Features
- Road warrior IKEv2 client profile : RSA (pkcs12 file), PSK and EAP
- Road warrior IKEv2 server profile : RSA, PSK and EAP
- Road warrior IKEv1 server profile : XAUTH RSA and XAUTH PSK
- Site to site IKEv2 server profile : RSA and PSK
- IPv4 and IPv6
- Internal pool or external DHCP server
- Internal certificate authority, with certificate revocation option
- Possibility to use host Let's Encrypt certificate
- Possibility to authenticate with a radius server (AAA)
- Firewall option to Allow/Deny : interclient, lan, internet
- Support native VPN client : Windows, Mac, iPhone, Android

The 3 Road warrior IKEv2 server profile (RSA, PSK, EAP) are activated by default.<br>
The credentials are randomly generated, if not set.

The container will generate self signed certificate using external (public) ip address as CN, if not set.<br>

The container configurations can be displayed using the command : docker logs containerName. Credentials are only printed there if `Y_SHOW_CRED=yes` (not recommended, logs are often shipped to other systems). Generated credentials are stored, readable by root only, in /etc/swanctl/ye3ipsec-wan/credential and in the /etc/swanctl/conf.d/*.conf files.<br>

The IKEv2 PSK profile is enabled by default for compatibility : a group PSK lets any PSK holder impersonate the gateway to the other PSK users, prefer certificates (or EAP with clients validating the server certificate) and set `Y_PSK_ENABLE=no` when you do not need it.<br>

The /etc/swanctl folder is persistent.<br>

The user lists are applied on every start : when `Y_EAP_USERS`, `Y_PSK_USERS`, `Y_CERT_USERS` or `Y_S2S_PSK_USERS` changes, the generated users are rebuilt from the list, and emptying a list removes its users. Generated parts of an entry (for example a missing password) are regenerated when its list changes, so set them explicitly if they must stay stable. Lowering a `*_USERS_RANDOM` count removes the last random users, raising it adds new ones. Certificates of users removed from `Y_CERT_USERS` or `Y_CERT_USERS_RANDOM` are revoked in `/etc/swanctl/x509crl/ye3ipsec-wan.crl` (CRL checking is enabled by default, `Y_REVOCATION_ENABLE_CRL=yes`) and their files are deleted. A users file created by an older version from a list with generated credentials is kept until you delete it.<br>

The scripts in /etc/swanctl/ye3ipsec-wan (firewall.sh, bypass_container_env.sh and the templates) are run as root : the container refuses to start if they, that folder or /etc/swanctl itself are not owned by root (`chown root:root /etc/swanctl ; chown -R root:root /etc/swanctl/ye3ipsec-wan` on a bind mount).<br>

Important, you need at least : `--cap-add NET_ADMIN` for strongswan to start, also add NET_RAW if you are using podman. Only add `SYS_MODULE` (with `-v /lib/modules:/lib/modules:ro`) if you cannot load the kernel modules on the host : a compromised container with this right can load kernel modules, which is a host compromise.<br>

<a id="ref-prerequisite-legacy-document-not-in-current-main"></a>
# Prerequisite (legacy document not in current main)

<a id="ref-howtos-legacy-document-not-in-current-main"></a>
# HOWTOs (legacy document not in current main)

<a id="ref-faq-legacy-document-not-in-current-main"></a>
# FAQ (legacy document not in current main)

<a id="ref-gns3-legacy-document-not-in-current-main"></a>
# GNS3 (legacy document not in current main)

<a id="ref-environment-variables-legacy-document-not-in-current-main"></a>
# Environment Variables (legacy document not in current main)

<a id="ref-compatibility-legacy-document-not-in-current-main"></a>
# Compatibility (legacy document not in current main)

<a id="ref-build-legacy-document-not-in-current-main"></a>
# Build (legacy document not in current main)

<a id="ref-strongswan-links"></a>
# strongSwan Links
[strongSwan documentation](https://docs.strongswan.org/)

[swanctl.conf configuration](https://docs.strongswan.org/docs/latest/swanctl/swanctlConf.html)

[configuration examples](https://wiki.strongswan.org/projects/strongswan/wiki/ConfigurationExamples)

<a id="ref-version"></a>
# Version

| name | version |
| :- |:- |
|ye3ipsec-wan | 1.1.8 |
|strongswan | 6.2.0 |
|alpine | 3.25.1 |

<a id="ref-changelog-legacy-document-not-in-current-main"></a>
# Changelog (legacy document not in current main)

<a id="ref-todo-legacy-document-not-in-current-main"></a>
# ToDo (legacy document not in current main)

Feel free to contribute or share your ideas for new features, you can contact me here on github or by email. I speak French, you can write to me in other languages ​​I will find ways to translate.

<a id="ref-license"></a>
# License

MIT<br>
author: arumes31<br>
maintainer: arumes31<br>
email: arumes31@users.noreply.github.com<br>
website: https://github.com/arumes31/ye3ipsec-wan

---
**Tags**: `ipsec`, `vpn`, `strongswan`, `docker`, `nftables`, `cnsa`, `site-to-site`, `remote-access`, `security-scanning`
