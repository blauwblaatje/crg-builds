# CRG Scoreboard builds

Ready-to-run packages of the [CRG roller derby scoreboard](https://github.com/rollerderby/scoreboard),
made from its official release zips:

- a **Docker image** for any computer or server (amd64, arm64, armv7)
- a **Raspberry Pi image** that starts the scoreboard and shows it full screen on the Pi's display
- a **USB stick image** for PCs and laptops: plug it in, boot from it, and the scoreboard runs and
  shows full screen, with a drive for game files that Windows and macOS can read and write

The CRG version is in `crg-version`. These are unofficial builds; CRG itself is made by the
rollerderby/scoreboard project.

Games, uploaded logos and images, themes and the autosave live in a separate data folder, so a
new CRG version never touches them.

## Docker

```sh
docker run -d --name crg -p 8000:8000 -v crg-data:/data --restart unless-stopped \
    ghcr.io/blauwblaatje/crg-scoreboard:latest
```

Then open `http://<computer>:8000/`, or use `-p 80:8000` for plain `http://<computer>/`. Data is
in the volume `crg-data`. With a folder instead of a volume (`-v /some/folder:/data`), that
folder must be writable for user id 1000.

Docker Compose:

```yaml
services:
  crg:
    image: ghcr.io/blauwblaatje/crg-scoreboard:latest
    ports: ["8000:8000"]
    volumes: ["crg-data:/data"]
    restart: unless-stopped
volumes:
  crg-data:
```

`JAVA_OPTS` passes options to Java (e.g. `-Xmx512m`); arguments after the image name go to CRG
(`--help` lists them).

## Raspberry Pi

For Raspberry Pi 5, 4, 400, 500, 3B/3B+ and Zero 2 W (64-bit). A Pi 4 or 5 is recommended when
the Pi also shows the scoreboard; a Pi 3 or Zero 2 W is slow with the browser on top and better
used as a server only (`KIOSK=no`, below).

### Writing the card

With [Raspberry Pi Imager](https://www.raspberrypi.com/software/):

1. Download `crg-scoreboard-…img.xz` from the latest release, choose your Pi, then
   **Operating System → Use custom** and pick the file.
   Or add `https://github.com/blauwblaatje/crg-builds/releases/latest/download/os-list.json`
   as a custom repository in Imager's settings; CRG Scoreboard is then in the OS list.
2. In Imager's customisation set at least a **user name and password**, and the **Wi-Fi** if
   the Pi doesn't use a cable. Hostname (default `scoreboard`) and SSH are optional.
3. Write the card, put it in the Pi with a screen attached, and switch it on.

The first boot takes a few minutes. After that the screen shows the scoreboard's main display,
and other devices on the same network reach CRG at **`http://scoreboard.local/`** (or the
hostname you chose with `.local`, or the Pi's IP address). Port 80 is passed on to CRG's own port
8000, so addresses with `:8000` work as well.

`.local` names work without any network setup on Windows 10 and later, macOS, iOS, Linux and
Android 12 and later. On older Android devices, use the Pi's IP address (shown by your router, or
with `hostname -I` on the Pi).

The Pi's console with its login prompt is on Ctrl+Alt+F1; Ctrl+Alt+F7 goes back to the
scoreboard.

### Settings

`crg.txt` on the card's boot partition (readable on any computer) is read at every boot:

```
KIOSK=yes                                         # no = don't show anything, only run CRG
KIOSK_URL=http://localhost:8000/views/standard/   # page to show, also on another computer
```

### On the Pi

- CRG runs as the service `crg` (`sudo systemctl restart crg`, `journalctl -u crg`), the screen
  as `crg-kiosk`, the port 80 redirect as `crg-port80`.
- Program in `/opt/crg`, data in `/var/lib/crg`.

## USB stick for PCs and laptops

For 64-bit PCs and laptops that boot in UEFI mode (nearly everything from 2012 on), with Secure
Boot on or off. Old machines set to "Legacy"/"CSM" boot only won't start it. A stick of 4 GB or
more.

### Writing the stick

Download `crg-scoreboard-usb-…img.xz` from the latest release and write it with
[Raspberry Pi Imager](https://www.raspberrypi.com/software/) (**Use custom**, no customisation),
[balenaEtcher](https://etcher.balena.io/) or Rufus (DD mode). Everything on the stick is replaced.

### Using it

1. Optional, before the first start: open the **CRG-DATA** drive on any computer and fill in
   `WIFI_NAME` and `WIFI_PASSWORD` in `crg.txt` (not needed with a network cable).
2. Plug the stick into the laptop and start it from the stick: the boot menu key is often F12,
   F9, F8 or Esc right after switching on.
3. After about half a minute the screen shows the scoreboard. Other devices on the same network
   reach it at **`http://scoreboard.local/`**.

The first start makes CRG-DATA fill the rest of the stick. **Keep the stick in during a game**:
the scoreboard runs from it and saves to it all the time.

### The CRG-DATA drive

Everything CRG saves is on CRG-DATA, so you can take it to any computer afterwards:

| Folder | What |
|---|---|
| `crg.txt` | settings: Wi-Fi, `KIOSK`, `KIOSK_URL` (as on the Pi) |
| `html/game-data/json` | game files: copy files here to load them in CRG, or take finished games |
| `html/game-data/xlsx` | statsbooks |
| `html/images/…`, `html/videos/…` | logos, sponsor banners, full screen images and videos |
| `config/autosave` | CRG's autosave, restored at every start |

The system itself is read-only: changes outside CRG-DATA are gone after a restart, and switching
off without shutting down can't damage it.

## Building

Docker image:

```sh
docker build -f docker/Dockerfile --build-arg CRG_VERSION=$(cat crg-version) -t crg-scoreboard .
```

Raspberry Pi image (needs Docker; on a non-ARM computer also `qemu-user-binfmt`):

```sh
pi/build.sh          # result in pi/deploy/
```

USB stick image (needs Docker; mkosi runs in a privileged container):

```sh
usb/build.sh         # result in usb/deploy/
DEBUG=1 usb/build.sh # test image with root login "crg" and the journal on the serial port
```

The Pi image uses [pi-gen](https://github.com/RPi-Distro/pi-gen) (Raspberry Pi OS Lite, trixie)
with one extra stage, `pi/stage-crg`: `00-crg` installs Java and CRG, `01-kiosk` the screen (labwc and
Chromium). The USB image uses [mkosi](https://github.com/systemd/mkosi) (Debian trixie, signed
shim and GRUB for Secure Boot, read-only erofs system, FAT32 CRG-DATA partition); the kiosk and
CRG service files in `common/` are shared by both.

A tag `v*` builds everything on GitHub: the Docker image goes to ghcr.io, the Pi and USB images
and the Imager list to a release. For a new CRG version, change `crg-version` and tag, e.g. `v2027.2-1`.

## License

GPL 3.0 or later, or Apache 2.0, at your option, as CRG itself (see `LICENSE`).
