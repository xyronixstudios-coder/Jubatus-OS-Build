<div align="center">

<img src="jubatus-assets/icons/logo.png" alt="Jubatus OS logo" width="160">

# Jubatus OS 3.0 “Cheetah”

**A Debian-based Linux distribution with its own Wayland desktop, its own applications and a fully scripted ISO build system.**

Developed by **Xyronix Studios**

`Debian 13 (Trixie)` · `amd64` · `GUI and TUI editions` · `BIOS and UEFI`

</div>

---

## Table of contents

- [What is Jubatus OS?](#what-is-jubatus-os)
- [Editions](#editions)
- [Technical base](#technical-base)
- [Nisora Desktop Environment](#nisora-desktop-environment)
- [Jubatus and Xyronix applications](#jubatus-and-xyronix-applications)
- [Included third-party software](#included-third-party-software)
- [Features](#features)
- [System requirements](#system-requirements)
- [Installing Jubatus OS](#installing-jubatus-os)
- [Building the ISO](#building-the-iso)
- [Repository layout](#repository-layout)
- [Customisation](#customisation)
- [Troubleshooting](#troubleshooting)
- [Known issues](#known-issues)
- [Contributing](#contributing)
- [Licensing and credits](#licensing-and-credits)

---

## What is Jubatus OS?

Jubatus OS is a Linux distribution built on Debian 13 “Trixie”. It takes its name from *Acinonyx jubatus*, the cheetah.

The project aims to provide:

- **A coherent desktop.** Nisora, a Wayfire-based desktop environment developed by Xyronix Studios, is the primary desktop.
- **A guided first experience.** A graphical installer and a first-boot wizard cover language, theme, panel layout, network and applications.
- **Choice.** Additional desktop environments can be selected during installation, and a text-only edition is available.
- **Sensible security defaults.** A firewall, AppArmor, kernel hardening and automatic security updates are configured out of the box.
- **Reproducible builds.** The whole system is produced by the scripts in this repository, inside a Docker container.

## Editions

| Edition | Build target | Description |
|---|---|---|
| **GUI** | `gui` | Live session with the Nisora desktop, the Calamares graphical installer and the full application set. |
| **TUI** | `tui` | Text-mode live system with a terminal installer (Turkish and English). Includes Jubatus Forge. |
| **Root filesystem** | `rootfs` | A `.tar.zst` archive of the base system without a kernel, intended for containers and advanced use. |

## Technical base

| Component | Choice |
|---|---|
| Base distribution | Debian 13 “Trixie” (`main`, `contrib`, `non-free`, `non-free-firmware`) |
| Architecture | amd64 (x86-64) |
| Kernel | Debian `linux-image-amd64` |
| Init system | systemd |
| Image tooling | Debian `live-build` and `live-boot`, built in Docker |
| Image format | Hybrid ISO, zstd-compressed SquashFS |
| Boot | GRUB for BIOS and UEFI, signed shim for Secure Boot |
| Boot splash | Custom Jubatus Plymouth theme |
| Display manager | SDDM with the Breeze theme and the Jubatus wallpaper |
| Desktop | Nisora (Wayfire and Quickshell) |
| Graphical installer | Calamares with Jubatus branding |
| Package management | APT and dpkg; Jubatus Forge (`jps`) as an additional, independent manager |
| Audio | PipeWire and WirePlumber |
| Networking | NetworkManager |

## Nisora Desktop Environment

[**Nisora**](https://github.com/xyronixstudios-coder/Nisora-Desktop-Environment) is a modern, themeable Wayland desktop environment. The upstream project currently describes itself as **beta**.

| Part | Role |
|---|---|
| Wayfire | Compositor: animations, blur, rounded windows, workspaces |
| Quickshell (QML) | Panel, start menu, launcher, quick settings, notifications, widgets, lock screen |
| X Settings | Central settings application |
| X Console | Tabbed terminal |
| X Shot | Screenshot tool |

Highlights include five panel styles, a Dynamic Island, desktop widgets, ten built-in themes with six accent colours, KDE Plasma theme import and a user interface in eight languages: Turkish, English, German, French, Spanish, Russian, Italian and Portuguese.

| Shortcut | Action |
|---|---|
| `Super` | Start menu |
| `Super` + `Space` | Launcher |
| `Super` + `Enter` | Terminal |
| `Super` + `L` | Lock the screen |
| `Super` + `N` | Do Not Disturb |
| `Print Screen` | Screenshot tool |
| `Alt` + `Tab` | Next window |

## Jubatus and Xyronix applications

In the GUI edition, the `jubatus-*`, `strata-*` and `xyronix-*` packages found in `packages/` at build time are offered in the first-boot wizard.

| Application | Purpose |
|---|---|
| **Jubatus Welcome** | Greets the user and introduces the system. |
| **Jubatus About** | Shows system specifications. |
| **Jubatus Control Center** | Displays system status and lets the user adjust it. |
| **Jubatus Forge** (`jps`) | Distribution-independent package manager for signed `.jps` packages. |
| **Jubatus Media Writer** | Graphical tool that writes ISO images to USB drives. |
| **Jubatus Security** | Shows and repairs the state of the protection protocol, security tools and kernel. |
| **Jubatus Recovery Interop Protocol** | Protection and hardening protocol that works together with Jubatus Security. |
| **Jubatus Remote** | Connects an Android phone to a Linux computer. |
| **Jubatus Update** | Graphical tool that checks for and installs system updates. |
| **Strata Browser** | Web browser built on GNOME browser technology. |
| **Xyronix AI** | Lightweight local LLM application for modest hardware. |

### Jubatus Forge

[Jubatus Forge](https://github.com/xyronixstudios-coder/Jubatus-Packages) installs signed packages containing static binaries or plain data under `/usr/local`. It does not depend on `dpkg`, `rpm`, `apt` or the distribution’s C library, so the same packages work on Debian, Ubuntu, Fedora, Arch, Alpine, openSUSE and others. Messages are available in Turkish and English.

```sh
sudo jps update                  # refresh the signed package index
jps search editor
sudo jps install ripgrep tmux    # dependencies are resolved automatically
sudo jps upgrade
sudo jps remove tmux && sudo jps autoremove
jps check                        # verify installed files
jps hold tmux                    # keep the current version
sudo jps self-update
```

On other distributions:

```sh
curl -fsSL https://raw.githubusercontent.com/xyronixstudios-coder/Jubatus-Packages/repo/install.sh | sh
```

### Jubatus Security and the Recovery Interop Protocol

The protocol is distributed as `.deb` and `.tar.gz`; Jubatus Security as `.deb` and AppImage. The protocol’s design target is a Lynis hardening score of 85–90.

```sh
sudo jubatus-protocol apply          # preview the changes
sudo jubatus-protocol apply --yes    # apply them
jubatus-protocol rollback [ID]       # revert
sudo jubatus-protocol lynis          # run a Lynis audit
jubatus-security                     # open the application (runs as your user, uses pkexec)
```

### Jubatus Remote

[Jubatus Remote](https://github.com/xyronixstudios-coder/Jubatus-Remote) is an open-source application written entirely in Kotlin, similar in purpose to KDE Connect. It offers file transfer, phone screen mirroring, remote mouse and volume control, notification sync, clipboard sharing, media control, battery and location information and “find my phone”. It connects over Wi-Fi, USB tethering or Bluetooth, using mutual TLS with a six-digit pairing confirmation.

### Xyronix AI

[Xyronix AI](https://github.com/xyronixstudios-coder/Xyronix-AI) runs language models locally with a `llama.cpp` engine and an Electron interface. It is unchecked by default in the first-boot wizard.

## Included third-party software

The GUI edition ships with:

| Category | Applications |
|---|---|
| Web | Firefox (from the Mozilla repository, with language packs) |
| Files and documents | Dolphin, Ark, Okular, Kate |
| Media | Gwenview, VLC |
| Utilities | KCalc, KDE Partition Manager, GNOME System Monitor, btop, PulseAudio Volume Control |
| Security and audit | UFW, AppArmor, Fail2ban, Lynis, auditd, rkhunter, debsums, needrestart |

The first-boot wizard can additionally install VLC, GIMP, LibreOffice, OBS Studio, Inkscape, Kdenlive and Telegram Desktop (internet required).

## Features

### Installation and first boot

- Calamares installer: language, keyboard, partitioning (erase, alongside, replace, manual), user account and desktop selection.
- Optional desktops installed next to Nisora: KDE Plasma, GNOME, XFCE, LXQt, LXDE, MATE and Cinnamon. **An internet connection is required** during installation.
- First-boot wizard: language, theme, panel layout, Wi-Fi, applications, Jubatus applications and updates, followed by a restart.

### Desktop integration

- Light and dark mode synchronisation for GTK, Qt/KDE applications, Firefox and the cursor theme.
- Minimise, maximise and close buttons on GTK application windows.
- Screen brightness, keyboard backlight, volume and media keys.

### Performance

- Compressed swap in RAM (zram, zstd).
- Tuned virtual memory settings and BBR congestion control.
- System journal limited to 200 MB.
- Documentation and manual pages are excluded to reduce image size.

### Security

- UFW firewall enabled, incoming connections denied by default.
- AppArmor enabled.
- Hardened kernel parameters and disabled rarely used network protocols (DCCP, SCTP, RDS, TIPC).
- Core dumps disabled, restrictive default `umask` (027).
- Automatic security updates.
- Snap packages are blocked by APT pinning.
- Additional hardening runs from the first-boot wizard when Jubatus Security or the Recovery Interop Protocol is selected.

## System requirements

The figures below are recommendations.

| | Minimum | Recommended |
|---|---|---|
| Processor | 64-bit x86, 2 cores | 4 cores |
| Memory | 2 GB (TUI), 4 GB (GUI) | 8 GB |
| Storage | 10 GB (TUI), 25 GB (GUI) | 50 GB SSD |
| Graphics | OpenGL ES 2 or Vulkan capable (GUI) | Recent Mesa-supported GPU |
| USB drive | 2 GB (TUI), 4 GB (GUI) | 8 GB |

Virtual machines are supported.

## Installing Jubatus OS

> [!WARNING]
> Back up your data first. Partitioning can permanently destroy files.

1. Obtain the ISO and verify it:
   ```sh
   sha256sum -c jubatus-os-3.0-cheetah-gui-amd64-YYYYMMDD.iso.sha256
   ```
2. Write it to a USB drive with Jubatus Media Writer, or with `dd` (replace `/dev/sdX` with your **USB drive**):
   ```sh
   sudo dd if=jubatus-os-3.0-cheetah-gui-amd64-YYYYMMDD.iso of=/dev/sdX bs=4M status=progress conv=fsync
   ```
3. Boot from the drive and choose an entry:

   | Boot menu entry | Use |
   |---|---|
   | Live Session | Normal start |
   | Safe Graphics | If the screen stays black or the graphics driver fails |
   | Memtest86+ | Memory test |
   | Check Disc / Integrity Check | Verifies the installation medium |
   | Boot from Local Drive | Starts the installed system |

4. **GUI:** double-click *Install Jubatus OS* on the desktop.
   **TUI:** the installer starts automatically. It **erases the entire selected disk**.

The live user is `jubatus` and is logged in automatically. If a password is requested, the Debian Live default is `live`.

## Building the ISO

### Prerequisites

- A Linux host with **Docker** and root privileges (the build container runs in privileged mode).
- A stable internet connection.
- At least 30 GB of free disk space is recommended.

### Required input files

| Path | Contents |
|---|---|
| `packages/` | Jubatus, Nisora and Xyronix `.deb` packages, plus `PACKAGES-SHA256SUMS` |
| `jubatus-assets/etc/` | `issue`, `lsb-release`, `motd`, `os-release` |
| `jubatus-assets/icons/` | `logo.png`, `Nisora-Logo.png` |
| `jubatus-assets/backgrounds/` | `Jubatus-Default-Wallpaper.png`, `Jubatus-Dark-Wallpaper.png`, `Jubatus-Bright-Horizon.png`, `Jubatus-Glass.png` |
| `jubatus-assets/grub-theme/` | `spacegrotesk_21.pf2`, `hackb_16.pf2` |
| `jubatus-assets/jubatus-os-fastfetch-logo-and-config/` | `JubatusOS.txt` |
| A hardening directory | Must contain `install.sh` |

The build stops if any package does not match `PACKAGES-SHA256SUMS`. To regenerate it after changing packages:

```sh
cd packages && sha256sum *.deb > PACKAGES-SHA256SUMS
```

Three large packages (`jubatus-remote`, `xyronix-ai`, `Jubatus-Media-Writer`) are not stored in Git. Download them from the Releases page of this repository into `packages/` before building.

Three large packages (`jubatus-remote`, `xyronix-ai`, `Jubatus-Media-Writer`) are not stored in Git. Download them from the Releases page of this repository into `packages/` before building.

### Build commands

```sh
cd Jubatus-OS-Build/jubatus-iso-builder

# Syntax: sudo bash build.sh PROJECT_DIR HARDENING_DIR [gui|tui|rootfs|all]
sudo bash build.sh .. /path/to/hardening gui
sudo bash build.sh .. /path/to/hardening tui
sudo bash build.sh .. /path/to/hardening all
```

Results are written to `jubatus-iso-builder/out/`:

```text
jubatus-os-3.0-cheetah-<edition>-amd64-<date>.iso
jubatus-os-3.0-cheetah-<edition>-amd64-<date>.iso.sha256
build-<edition>.log
```

The `rootfs` target produces a `.tar.zst` archive instead of an ISO.

### Build options

| Variable | Default | Effect |
|---|---|---|
| `MODE=purge` | off | Deletes the build volume and starts completely clean |
| `QUICK=1` | `0` | Reuses installed packages and reapplies only files and hooks |
| `FAST=1` | `0` | Faster, lighter compression (larger ISO) |
| `GREETER=x11` | `wayland` | Runs the SDDM login screen on X11 |
| `DESKTOPS=0` | `1` | Removes the desktop selection page from the installer |
| `XYRONIX_URL=…` | empty | Downloads Xyronix AI after installation instead of bundling it |

Example:

```sh
sudo FAST=1 bash build.sh .. /path/to/hardening gui
```

### How the build works

1. `build.sh` verifies package checksums and starts the builder container.
2. `inside.sh` configures `live-build`, defines the package lists and prepares the files copied into the system.
3. `hook.sh` runs inside the new system: installs the `.deb` packages, configures services, Plymouth, SDDM and Firefox, and checks the result.
4. `grub.hook` writes the boot menu.
5. The ISO and its SHA-256 file are copied to `out/`.

## Repository layout

```text
Jubatus-OS-Build/
├── jubatus-assets/          Branding: logos, wallpapers, GRUB fonts, system identity files
├── jubatus_custom_apps/     Jubatus applications
├── jubatus-iso-builder/     ISO build system
│   ├── build.sh             Entry point
│   ├── inside.sh            live-build configuration (runs in Docker)
│   ├── hook.sh              System configuration (runs in the target system)
│   ├── grub.hook            Boot menu
│   ├── builder-image/       Dockerfile of the build container
│   ├── calamares/           Installer configuration, branding and modules
│   ├── src/                 Wizard, TUI installer, Plymouth theme and helper tools
│   └── out/                 Build output (not committed)
└── packages/                .deb packages and their checksums
```

## Customisation

| To change | Edit |
|---|---|
| Preinstalled packages | `BASE`, `BOOT` and the GUI list in `jubatus-iso-builder/inside.sh` |
| Wallpapers and logos | `jubatus-assets/` |
| Boot splash | `jubatus-iso-builder/src/plymouth/` |
| Installer pages | `jubatus-iso-builder/calamares/settings.conf` |
| Optional desktops | `calamares/modules/packagechooser_jubatus_desktops.conf` and `jubatus_desktops_install/main.py` |
| First-boot wizard | `jubatus-iso-builder/src/wizard.py` |
| TUI installer | `jubatus-iso-builder/src/tui-install.sh` |

## Troubleshooting

Run the built-in diagnostic tool and attach its output to your bug report:

```sh
jubatus-diag
```

| Problem | What to try |
|---|---|
| Black screen at boot | Choose *Safe Graphics*. Brightness control may be unavailable in this mode. |
| `Unable to locate package` | Connect to the internet (`nmtui`), then run `sudo jubatus-apt-refresh -f`. |
| Boot splash missing | Switch to a console and run `sudo jubatus-plymouth-test`. |
| Desktop does not start correctly | Run `nisora-manage doctor`. |
| Build fails | Read `out/build-<edition>.log`; retry with `MODE=purge`. |

## Known issues

### “Check Disc” reports a failure on freshly built images

The boot image `boot/grub/grub_eltorito` is modified while the ISO is written, after its checksum was recorded. The medium is not damaged, but the check fails. After building, remove that single entry from the checksum list (requires `xorriso`):

```sh
sudo ISO=out/YOUR-IMAGE.iso bash <<'FIX'
set -e
export LC_ALL=C
ISO=$(realpath "$ISO")
T=$(mktemp -d "$(dirname "$ISO")/.fix.XXXXXX")
trap 'chmod -R u+w "$T"; rm -rf "$T"' EXIT
xorriso -osirrox on -indev "$ISO" -extract /sha256sum.txt "$T/sha256sum.txt"
chmod u+w "$T/sha256sum.txt"
sed -i '\#boot/grub/grub_eltorito$#d' "$T/sha256sum.txt"
xorriso -indev "$ISO" -outdev "$T/new.iso" -boot_image any replay -map "$T/sha256sum.txt" /sha256sum.txt
xorriso -osirrox on -indev "$T/new.iso" -extract / "$T/x"
(cd "$T/x" && sha256sum -c --quiet sha256sum.txt)
mv "$T/new.iso" "$ISO"
cd "$(dirname "$ISO")" && sha256sum "$(basename "$ISO")" > "$(basename "$ISO").sha256"
echo "Fixed: $ISO"
FIX
```

### Other limitations

- Optional desktop environments are only installed when the computer is online during installation. Without a connection they must be installed manually later, despite the installer text mentioning first boot.
- The Breeze login theme depends on Plasma libraries, so some KDE components are present even when KDE Plasma is not selected. The Plasma session stays hidden unless chosen.
- The TUI installer supports whole-disk installation only.

## Contributing

Bug reports, translations and pull requests are welcome. Please include the edition, your hardware, the steps to reproduce the problem and the output of `jubatus-diag`. Review the output before posting, as it contains system details.

## Licensing and credits

Each component is distributed under its own licence. For example, Nisora is licensed under GPL-3.0, Jubatus Remote under GPL-3.0-or-later and Jubatus Forge under MIT. Refer to each project’s repository for authoritative terms.

Jubatus OS is made possible by [Debian](https://www.debian.org), [Wayfire](https://github.com/WayfireWM/wayfire), [Quickshell](https://quickshell.org), [Calamares](https://calamares.io), [SDDM](https://github.com/sddm/sddm), KDE, GNOME, Mozilla and many other free software projects. All trademarks belong to their respective owners.

---

<div align="center">

**Jubatus OS** · © 2026 Xyronix Studios

</div>
