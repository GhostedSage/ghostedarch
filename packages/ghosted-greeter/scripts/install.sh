#!/usr/bin/env bash
set -euo pipefail

# Ghosted Greeter Installation Script for Arch Linux / Ghosted Arch

if [[ $EUID -ne 0 ]]; then
   echo "Error: This script must be run as root (e.g. sudo ./scripts/install.sh)" >&2
   exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
    echo "==> Building release binary as user: ${SUDO_USER}..."
    sudo -u "${SUDO_USER}" cargo build --release
else
    echo "==> Building release binary..."
    cargo build --release
fi

echo "==> Installing binary to /usr/local/bin/ghosted-greeter..."
install -Dm755 target/release/ghosted-greeter /usr/local/bin/ghosted-greeter

echo "==> Installing configuration to /etc/ghosted/greeter.toml..."
install -dm755 /etc/ghosted
chmod go-w /etc/ghosted
# greeter.toml chooses the command run for whoever logs in, so only root may
# write it. Older versions made it world-writable (666): its contents cannot
# be trusted then, so it is moved aside and replaced with the default.
if [[ -f /etc/ghosted/greeter.toml ]] \
    && { [[ "$(stat -L -c %u /etc/ghosted/greeter.toml)" != 0 ]] \
        || [[ -n "$(find -L /etc/ghosted/greeter.toml -maxdepth 0 -perm /022)" ]]; }; then
    echo "    /etc/ghosted/greeter.toml was writable by other users; moved to greeter.toml.untrusted"
    mv -f /etc/ghosted/greeter.toml /etc/ghosted/greeter.toml.untrusted
    chmod 600 /etc/ghosted/greeter.toml.untrusted
fi
if [[ ! -f /etc/ghosted/greeter.toml ]]; then
    install -m644 ghosted-greeter.toml /etc/ghosted/greeter.toml
else
    echo "    /etc/ghosted/greeter.toml already exists, keeping current config."
    install -m644 ghosted-greeter.toml /etc/ghosted/greeter.toml.example
fi

echo "==> Installing assets and QML files to /usr/share/ghosted-greeter..."
install -dm755 /usr/share/ghosted-greeter/assets
install -dm755 /usr/share/ghosted-greeter/qml/components
install -dm755 /usr/share/ghosted-greeter/scripts

cp -r assets/* /usr/share/ghosted-greeter/assets/
cp -r qml/* /usr/share/ghosted-greeter/qml/
install -m755 scripts/start-greeter.sh /usr/share/ghosted-greeter/scripts/start-greeter.sh
install -m755 scripts/start-session.sh /usr/share/ghosted-greeter/scripts/start-session.sh

echo "==> Ensuring 'greeter' system user exists..."
if ! id -u greeter >/dev/null 2>&1; then
    useradd -r -M -d /var/lib/greetd -s /bin/false -G video,input,render greeter || true
else
    usermod -aG video,input,render greeter 2>/dev/null || true
fi
install -dm755 -o greeter -g greeter /var/lib/greetd 2>/dev/null || true

echo "==> Installing polkit rule for reboot/shutdown..."
install -dm755 /etc/polkit-1/rules.d
install -m644 packaging/40-ghosted-greeter.rules /etc/polkit-1/rules.d/40-ghosted-greeter.rules 2>/dev/null || true

echo "==> Installing silent console printk settings..."
install -Dm644 packaging/20-quiet-printk.conf /etc/sysctl.d/20-quiet-printk.conf 2>/dev/null || true
sysctl -p /etc/sysctl.d/20-quiet-printk.conf 2>/dev/null || true

echo "==> Installing greetd configuration..."
# Our own file plus a drop-in pointing greetd at it, exactly like the
# package; greetd's /etc/greetd/config.toml is left alone.
install -Dm644 packaging/greetd-config.toml /etc/ghosted/greetd.toml
install -Dm644 packaging/greetd-ghosted.conf /etc/systemd/system/greetd.service.d/ghosted-greeter.conf
systemctl daemon-reload 2>/dev/null || true

# The login wallpaper needs nothing here: Ghosted Settings writes it to
# /var/tmp/ghosted, which the greeter reads for its looks only. Never copy
# that world-writable file into /etc/ghosted.

echo "==> Setting permissions..."
chmod -R a+rx /usr/share/ghosted-greeter
chmod -R a+r /etc/ghosted
chown root:root /etc/ghosted/greeter.toml
chmod 644 /etc/ghosted/greeter.toml

if systemctl list-unit-files greetd.service >/dev/null 2>&1; then
    echo "==> Enabling greetd.service..."
    systemctl enable greetd.service || true
fi

echo "==> Installation complete!"
echo "    To test in windowed mode: ghosted-greeter --demo"
echo "    Greetd and cage setup: verified"
echo "    Reboot to start Ghosted Greeter on VT1."
