# 👻 GhostedArch Linux Package Repository

Welcome to the official custom pacman package repository for **GhostedArch**, a customized, high-end, cyberpunk-themed Arch Linux distribution. 

This repository contains custom system configurations, themes, brand assets, and custom helper utilities. It is automatically built via GitHub Actions and hosted globally on GitHub Pages!

🔗 **Live Dashboard & Packages Webpage**: [https://ghostedsage.github.io/ghostedarch/](https://ghostedsage.github.io/ghostedarch/)

---

## 🚀 How to Add This Repository to Your Arch Linux System

Adding **GhostedArch** packages to any standard Arch Linux installation takes only a few quick commands:

### 1. Edit pacman.conf
Open `/etc/pacman.conf` in your favorite terminal text editor (with `sudo` privileges) and append the repository configuration to the end of the file:

```ini
[ghostedarch]
SigLevel = Optional TrustAll
Server = https://ghostedsage.github.io/ghostedarch/repo/x86_64
```

### 2. Update and Install
Refresh the databases together with a full system upgrade (Arch does not support partial upgrades), then install the desktop:

```bash
sudo pacman -Syu
sudo pacman -S ghostedland
```

### 3. Package Signing
Packages and the database in this repository are **not signed yet**, so keep `SigLevel = Optional TrustAll`.

Do not switch to `SigLevel = Required` (or `Required DatabaseOptional`): until signing is set up, pacman would refuse every package from this repository. The `ghostedarch-keyring` package is already published, ready for when signing is turned on.

---

## 📦 Available Packages

| Package Name | Description | Key Assets Included |
| :--- | :--- | :--- |
| `ghostedarch-keyring` | The official distro GPG keyring | Trusted GPG developers keys |
| `ghostedarch-mirrorlist` | Config file defining repo download nodes | `/etc/pacman.d/ghostedarch-mirrorlist` |
| `ghostedarch-neofetch` | Sleek customized terminal hardware display wrapper | GhostedArch Glowing ASCII Logo |
| `ghostedarch-wallpaper` | Official distro wallpapers and branding assets | `/usr/share/backgrounds/ghostedarch/` |
| `ghostedland` | The complete GhostedLand desktop (installs everything below) | Session launcher, default configs, wallpapers |
| `ghosted-compositor` | Native Wayland compositor for GhostedLand | `/usr/bin/ghosted-compositor` |
| `ghosted-settings` | Settings app: displays, sound, Wi-Fi, Bluetooth, notifications, shortcuts, updates, troubleshooting | `/usr/bin/ghosted-settings` |
| `ghosted-control-center` | Quick settings overlay and volume/brightness key handler | `/usr/bin/ghosted-control-center` |
| `ghosted-bar` | Status bar | `/usr/bin/ghosted-bar` |
| `ghosted-wallpaper` | Wallpaper daemon | `/usr/bin/ghosted-wallpaper` |
| `ghosted-greeter` | Graphical login screen for greetd | `/usr/bin/ghosted-greeter` |
| `ghostedctl` | Command-line control and diagnostics | `/usr/bin/ghostedctl` |
| `ghostednotes` | Visual note-taking app built with Tauri | `/usr/bin/ghostednotes` |
| `ghostedsetting` | Hyprland control center (Python) | `/usr/bin/ghostedsetting` |
| `tux-warden` | Security center: virus scanning, rootkit detection, UFW firewall, log auditing | `/usr/bin/tux-warden` |

Install the whole desktop with `sudo pacman -S ghostedland`, or update an existing install with `sudo pacman -Syu`.

---

## 🛠️ Repository Development & Build System

This repository utilizes an **automated clean-room Arch compilation container** to build packages and rebuild the pacman index database dynamically.

### Adding or Modifying a Package

1. **Create the Package Folder**: Create a new folder under `/packages/` named after your package (e.g. `packages/my-custom-package`).
2. **Add PKGBUILD**: Place your `PKGBUILD` and any local source files (like `.install` scripts or config files) inside that folder.
3. **Commit and Push**: Push your changes to the `main` branch.
   ```bash
   git add packages/my-custom-package
   git commit -m "feat: add my-custom-package"
   git push origin main
   ```
4. **CI/CD Automation**: GitHub Actions will automatically launch a clean `archlinux:latest` Docker environment, invoke `./scripts/build-packages.sh` to compile your PKGBUILD, regenerate the pacman database, and publish everything back to the `gh-pages` branch.

When **updating** an existing package:

- Bump `pkgrel` (or `pkgver`) in its `PKGBUILD`. pacman only offers an update when the version goes up.
- If an older `.pkg.tar.zst` of that package is committed in `web/repo/x86_64/`, `git rm` it in the same commit, or it is published next to the new one.

The full release flow for the Ghosted desktop packages (building the binaries, copying them here, checking the live repository) is in [`package_manager.md`](https://github.com/BishalPoudel-1/ghostedarch-tools/blob/main/package_manager.md) in `ghostedarch-tools`.

### Local Mock Building / Assembly

If you are on an Arch Linux machine and wish to build/assemble the repository locally:

```bash
# Execute the build engine
./scripts/build-packages.sh
```

---

## 🎨 Creative Commons & Licenses

- Custom packages PKGBUILDs and code wrappers are licensed under the **MIT License**.
- Wallpapers, artwork, and visual styling are licensed under **Creative Commons BY-NC-SA 4.0**.
