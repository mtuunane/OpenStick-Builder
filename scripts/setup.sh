#!/bin/sh -e

DEBIAN_FRONTEND=noninteractive
DEBCONF_NONINTERACTIVE_SEEN=true

echo 'tzdata tzdata/Areas select Etc' | debconf-set-selections
echo 'tzdata tzdata/Zones/Etc select UTC' | debconf-set-selections
echo "locales locales/default_environment_locale select en_US.UTF-8" | debconf-set-selections
echo "locales locales/locales_to_be_generated multiselect en_US.UTF-8 UTF-8" | debconf-set-selections
rm -f "/etc/locale.gen"

apt update -qqy
# trixie: libconfig11, bookworm: libconfig9
if apt-cache show libconfig11 >/dev/null 2>&1; then LIBCONFIG=libconfig11; else LIBCONFIG=libconfig9; fi
apt upgrade -qqy
apt autoremove -qqy
apt install -qqy --no-install-recommends \
    bridge-utils \
    dnsmasq-base \
    ca-certificates \
    curl \
    hostapd \
    iptables \
    $LIBCONFIG \
    locales \
    modemmanager \
    netcat-traditional \
    net-tools \
    network-manager \
    openssh-server \
    qrtr-tools \
    rmtfs \
    sudo \
    systemd-timesyncd \
    tzdata \
    nano \
    wireguard-tools \
    wpasupplicant
apt clean
rm -rf /var/lib/apt/lists/*

passwd -d root

echo user:1::::/home/user:/bin/bash | newusers
echo 'user ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/user

# --- Mokkikayton luotettavuus ---
# Laitteistovahtikoira: jos ydin tai systemd jumittuu, laite kaynnistyy uudelleen
mkdir -p /etc/systemd/system.conf.d
printf '[Manager]\nRuntimeWatchdogSec=30s\nRebootWatchdogSec=2min\n' \
    > /etc/systemd/system.conf.d/watchdog.conf

# Lokit vain RAM:iin: vahemman eMMC-kirjoituksia ja korruptioriskia sahkokatkossa
mkdir -p /etc/systemd/journald.conf.d
printf '[Journal]\nStorage=volatile\nRuntimeMaxUse=16M\n' \
    > /etc/systemd/journald.conf.d/volatile.conf
