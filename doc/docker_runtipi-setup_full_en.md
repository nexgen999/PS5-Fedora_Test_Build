# Docker and Runtipi on PS5 Fedora — full setup

A to Z guide, tested on a PS5 that boots with the **`7.3.3-custom`** kernel: Docker
install, Runtipi install, local domain and certificate, then the everyday commands and
troubleshooting.

- Required kernel and options: `kernel-custom/netfilter.config` and the `kernel-custom.yml` workflow on the **`kernel`** branch (see [`branches_en.md`](branches_en.md))
- PS5 troubleshooting: [`troubleshooting_en.md`](troubleshooting_en.md)
- Build catalogue: [`editions_en.md`](editions_en.md)
- Documentation index: [`README.md`](README.md)
- French version: [`docker_runtipi-setup_full.md`](docker_runtipi-setup_full.md)

## Why a special kernel

The normal images keep the original kernel. This kernel is only for containers: it adds
the old `iptables` tables (`filter`, `nat`, `mangle`, `raw`), `ipset`, `macvlan`/`macvtap`
and 802.1Q VLAN. Without them, Docker starts but cannot create its network rules, and
Runtipi fails on the first `docker compose up`.

The custom kernel installs **next to** the normal kernel: its own module folder
`/usr/lib/modules/7.3.3-custom`, its own initramfs, its own boot entry.

## Step 0 — install the custom kernel

Download the package from the dedicated release:

```text
https://github.com/nexgen999/PS5-Fedora_Test_Build/releases/download/ps5-fedora-kernel-custom/ps5-fedora-kernel-custom.rpm
```

The repository's `kernel` branch publishes three custom kernels, one per distribution,
with the same options: `ps5-fedora-kernel-custom.rpm`, `ps5-ubuntu2604-kernel-custom.deb`
and `ps5-proxmox-kernel-custom.deb`. Take the one that matches your image. The `main`
branch only builds the standard images with the official kernel.

Then, on the PS5:

```bash
sudo dnf install -y ./ps5-fedora-kernel-custom.rpm
sudo reboot
```

At boot, pick the `7.3.3-custom` entry. The package `%post` saves the current EFI kernel
as `bzImage.base` / `initrd.img.base` before it deploys the new one, so rollback stays
possible (see the last section).

## Step 1 — check the kernel before anything else

```bash
uname -r
sudo zcat /proc/config.gz | grep -E "XTABLES_LEGACY|IP_NF_IPTABLES_LEGACY|IP_NF_FILTER|MACVLAN|VLAN_8021Q"
```

Expected:

| Command | Expected result |
|---|---|
| `uname -r` | `7.3.3-custom` (if you see plain `7.3.3`, you booted the old kernel) |
| `grep` | `CONFIG_NETFILTER_XTABLES_LEGACY=y`, `CONFIG_IP_NF_IPTABLES_LEGACY=m`, `CONFIG_IP_NF_FILTER=m`, `CONFIG_MACVLAN=m`, `CONFIG_VLAN_8021Q=m` |

If `uname -r` does not show `-custom`, stop here: Docker cannot work.

## Step 2 — install Docker

```bash
sudo dnf -y install dnf5-plugins
sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
newgrp docker
```

`newgrp docker` opens a shell with the new group. Otherwise log out and back in.

If `dnf` says it cannot find `docker-ce` (the Docker repo does not have your Fedora
release yet), pin the previous release:

```bash
sudo sed -i 's/\$releasever/44/g' /etc/yum.repos.d/docker-ce.repo
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-compose-plugin
```

### Prove Docker really works

```bash
sudo systemctl status docker --no-pager
docker run --rm hello-world
docker compose version
sudo iptables -t nat -S | grep DOCKER
```

| Command | What it proves |
|---|---|
| `systemctl status` | the service runs (`active (running)`) |
| `hello-world` | the engine pulls and starts a container |
| `docker compose version` | Compose v2 plugin is there (Runtipi needs it) |
| `iptables -t nat -S` | `DOCKER` / `DOCKER-ISOLATION` rules exist → NAT works on this kernel |

If the last command prints nothing while Docker runs:

```bash
sudo modprobe ip_tables iptable_nat iptable_filter
sudo journalctl -u docker -b --no-pager | tail -40
```

## Step 3 — install Runtipi

First check that ports 80 and 443 are free and that you have room:

```bash
ss -tlnp | grep -E ':(80|443)\s'   # must be empty
df -h /                            # ~10 GB free
ip -br addr                        # note the IP, e.g. 192.168.1.24
```

Then:

```bash
cd ~
curl -L https://setup.runtipi.io | bash
```

Watch what the script does:

- it sees Docker is already installed and does not reinstall it;
- it downloads `runtipi-cli` into `~/runtipi/`;
- it starts the containers and prints `Visit http://<IP>:80 to access the dashboard`.

Open that address in a browser, create your administrator account, then install one app
(for example **Homepage**) from the store.

## Step 4 — local domain and certificate

Runtipi already ships its reverse proxy (Traefik): it listens on 80 and 443 and routes
`<app>.<local domain>`. **Nothing to enable.** Two things are missing: name resolution
and trust in the self-signed certificate.

### 4.1 Check that the proxy routes the app

```bash
curl -k -I -H "Host: homepage.tipi.local" https://192.168.1.24/
```

- `HTTP/2 200` → routing is fine, the problem is the name.
- `404` → the app is not exposed locally. App page → **Settings** → "Local" part
  (name `homepage`), then **Stop** then **Start**.

Change `homepage` and the IP to match your setup.

### 4.2 Make the name resolve

In `/etc/hosts` of the machine that runs the browser:

```text
192.168.1.24  homepage.tipi.local tipi.local
```

On the PS5 itself, add the line with:

```bash
echo "192.168.1.24  homepage.tipi.local tipi.local" | sudo tee -a /etc/hosts
getent hosts homepage.tipi.local
```

On Windows: `C:\Windows\System32\drivers\etc\hosts`.

### 4.3 Install the certificate

In Runtipi: **Settings** → under *Local domain*, click **Download certificate**. The file
is named `cert.pem` and lands in `~/Downloads`.

```bash
# 1. Check it is a certificate, not a private key
head -1 ~/Downloads/cert.pem          # expected: -----BEGIN CERTIFICATE-----

# 2. Check which names it covers
openssl x509 -in ~/Downloads/cert.pem -noout -subject -dates -ext subjectAltName

# 3. Install it (rename to .pem/.crt: Fedora ignores other extensions)
sudo cp ~/Downloads/cert.pem /etc/pki/ca-trust/source/anchors/runtipi-local.pem

# 4. Reload the system store
sudo update-ca-trust

# 5. Test without -k: must answer HTTP/2 200
curl -sI https://homepage.tipi.local/ | head -1
```

`Subject Alternative Name` must contain `*.tipi.local` (or the exact app name). If it only
shows `tipi.local`, the browser will refuse the subdomain: change the local domain in
Runtipi, restart, download the certificate again.

**Firefox** does not use the Fedora store. Two options: Settings → Privacy → Certificates
→ View Certificates → Authorities → Import (tick "trust for websites"), or set
`security.enterprise_roots.enabled = true` in `about:config`.

### 4.4 The `.local` trap

`.local` is reserved for mDNS (Bonjour/Avahi discovery). Some devices never send that
query to your router. If one device does not resolve the name while `/etc/hosts` is
correct, change the local domain to `tipi.lan` (or `home.arpa`) in **Settings** → *Local
domain*, then:

```bash
cd ~/runtipi && sudo ./runtipi-cli restart
```

### 4.5 Other devices on the network

You cannot edit a `hosts` file on a phone. For the whole network you need a DNS:

- **Router**: look for "local DNS", "static host" or "Local DNS record" and add
  `homepage.tipi.local` → `192.168.1.24`.
- **Router without that feature**: install **AdGuard Home** or **Pi-hole** from Runtipi,
  add the rewrite `homepage.tipi.local` → `192.168.1.24`, then set the PS5 IP as DNS
  server in the router DHCP.

`/etc/hosts` has no wildcard: add one line per app.

## Everyday Docker commands

```bash
# Engine state
sudo systemctl status docker          # state
sudo systemctl restart docker         # restart the engine (stops containers)
sudo systemctl disable --now docker   # do not start at boot

# Containers
docker ps                             # running
docker ps -a                          # all, including stopped
docker logs -f <name>                 # follow logs
docker logs --tail 100 <name>         # last 100 lines
docker inspect <name>                 # full config (Traefik labels included)
docker exec -it <name> sh             # open a shell in a container
docker stats                          # live CPU / RAM

# Images and disk space
docker images                         # local images
docker system df                      # what Docker uses
docker system prune                   # clean unused data (careful with -a --volumes)

# Network
ip -br addr                           # interfaces, including docker0 and bridges
sudo iptables -t nat -S | grep DOCKER # Docker NAT rules
docker network ls                     # Docker networks
```

Runtipi manages its own containers: use its CLI (below) instead of `docker stop`, or the
dashboard and the real state drift apart.

## Runtipi commands

Everything happens in `~/runtipi`, and most commands need `sudo`:

```bash
cd ~/runtipi
sudo ./runtipi-cli help        # list all available commands
sudo ./runtipi-cli start       # start Runtipi and its services
sudo ./runtipi-cli stop        # stop everything
sudo ./runtipi-cli restart     # restart (after a domain change, for example)
sudo ./runtipi-cli logs        # service logs
sudo ./runtipi-cli update      # update Runtipi and its containers
sudo ./runtipi-cli version     # installed version
```

Useful paths:

| Path | Content |
|---|---|
| `~/runtipi/runtipi-cli` | the CLI binary |
| `~/runtipi/app-data/` | data of the installed apps |
| `~/runtipi/state/settings.json` | settings (local domain, ports, paths) |
| `~/runtipi/apps/` | per-app configuration |
| `~/runtipi/.env` | generated environment variables |

After a system update that reboots the PS5, Docker comes back on its own
(`systemctl enable`) and so do the Runtipi containers (`restart` policy). If the dashboard
does not answer, run `sudo ./runtipi-cli start`.

## Backup and update

```bash
# Back up data and settings (copy the archive elsewhere)
sudo tar czf ~/runtipi-backup-$(date +%F).tar.gz -C ~ runtipi/app-data runtipi/state

# Update
cd ~/runtipi && sudo ./runtipi-cli update

# Clean old images after an update
docker image prune -f
```

Watch disk space: every app pulls its image and writes into `app-data`.

```bash
df -h /
docker system df
```

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Docker starts but `iptables` fails, or no `DOCKER` rule | the old `7.3.3` kernel is booted | reboot on the `7.3.3-custom` entry, check `uname -r` |
| `dnf` cannot find `docker-ce` | Docker repo without Fedora 45 | pin `$releasever` to `44` (see step 2) |
| `permission denied` on `docker` | user not in the `docker` group | `sudo usermod -aG docker $USER` then log in again |
| `docker compose` unknown | Compose plugin missing | `sudo dnf -y install docker-compose-plugin` |
| Runtipi script says "OS not supported" | distribution detection | install Docker by hand (step 2) then run it again |
| `404` on `https://<app>.tipi.local` | app not exposed locally | app → Settings → "Local" → Stop then Start |
| The name does not resolve | no DNS entry | `/etc/hosts` or router DNS (step 4.2 / 4.5) |
| "Not secure" warning | self-signed certificate not trusted | install `cert.pem` (step 4.3), or Firefox by hand |
| `curl` without `-k` fails but the site opens | only the browser has the certificate | normal: system store and browser store are separate |
| Name resolves on the PC but not on the phone | no `hosts` file on mobile | local DNS (Pi-hole / AdGuard / router) |
| Runtipi down after a reboot | services not started | `cd ~/runtipi && sudo ./runtipi-cli start` |
| `hostname: command not found` | package missing in the image | `sudo dnf -y install hostname`, or `ip -br addr` |

## Rollback

Back to the original kernel (Docker will stop working, this is normal):

```bash
sudo cp /boot/efi/bzImage.base /boot/efi/bzImage
sudo cp /boot/efi/initrd.img.base /boot/efi/initrd.img
sudo reboot
```

Or remove the package:

```bash
sudo dnf remove linux-ps5-custom
```

Remove Docker and Runtipi:

```bash
cd ~/runtipi && sudo ./runtipi-cli stop
cd ~ && sudo rm -rf ~/runtipi          # deletes app data
sudo dnf remove docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo rm -rf /var/lib/docker /var/lib/containerd
sudo rm /etc/pki/ca-trust/source/anchors/runtipi-local.pem
sudo update-ca-trust
```

## What was not tested

This guide describes the setup made on a real PS5, with Fedora 45 and the `7.3.3-custom`
kernel: Docker, Runtipi, one app, the local domain and the HTTPS certificate were seen
working. The parts that depend on the reader's network (router, DNS, phones) depend on
their hardware and cannot be checked here.
