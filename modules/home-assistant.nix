{ lib, pkgs, ... }:

let
  # Change this to the LAN IP you reserve for the HA VM on your router.
  haIp = "192.168.50.236";

  # Fixed MAC for the VM so it can be given a DHCP reservation.
  haMac = "52:54:00:6d:6f:67";

  # Latest Home Assistant OS x86-64/OVA qcow2 release (18.5 is Pi-only).
  haosVersion = "18.4";
  haosUrl =
    "https://github.com/home-assistant/operating-system/releases/download/${haosVersion}/haos_ova-${haosVersion}.qcow2.xz";
  haosSha256 = "756ec485b1b153099ca53e88a5eebd63a801d56b791afe5c6d63ef94a35dc02d";
  haosDiskSize = "64G";

  stateDir = "/var/lib/home-assistant";
  qemu = pkgs.qemu_kvm;
  ovmf = pkgs.OVMF.fd;

  # NetworkManager owns networking on moguro (GNOME desktop), so define the
  # bridge and its enp6s0 port as declarative NetworkManager profiles.
  nmProfiles = {
    br0 = {
      connection = {
        id = "br0";
        uuid = "a1b2c3d4-e5f6-4a7b-8c9d-0e1f2a3b4c5d";
        type = "bridge";
        interface-name = "br0";
        autoconnect = true;
        autoconnect-slaves = true;
      };
      bridge = {
        stp = false;
        # Keep the bridge MAC stable so DHCP keeps the host's trusted-proxy IP.
        mac-address = "1e:37:3d:f1:f1:7a";
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };

    br0-enp6s0 = {
      connection = {
        id = "br0-enp6s0";
        uuid = "b2c3d4e5-f6a7-4b8c-9d0e-1f2a3b4c5d6e";
        type = "ethernet";
        interface-name = "enp6s0";
        controller = "br0";
        port-type = "bridge";
        autoconnect = true;
        autoconnect-priority = 100;
      };
      ipv4.method = "disabled";
      ipv6.method = "disabled";
    };
  };
  nmIni = pkgs.formats.ini { };
  nmProfileFiles = lib.mapAttrs (
    name: profile: nmIni.generate "${name}.nmconnection" profile
  ) nmProfiles;

  imageScript = pkgs.writeShellScript "home-assistant-image" ''
    set -euo pipefail

    image="${stateDir}/haos.qcow2"
    vars="${stateDir}/OVMF_VARS.fd"

    if [ ! -e "$image" ]; then
      tmp="$(mktemp -d "${stateDir}/.haos.XXXXXX")"
      trap 'rm -rf "$tmp"' EXIT

      curl -fL --retry 3 --retry-delay 5 -o "$tmp/haos.qcow2.xz" "${haosUrl}"
      echo "${haosSha256}  $tmp/haos.qcow2.xz" | sha256sum -c -
      xz -dc "$tmp/haos.qcow2.xz" > "$tmp/haos.qcow2"
      qemu-img resize "$tmp/haos.qcow2" "${haosDiskSize}"
      mv "$tmp/haos.qcow2" "$image"
    fi

    if [ ! -e "$vars" ]; then
      install -m 0600 "${ovmf}/FV/OVMF_VARS.fd" "$vars"
    fi
  '';

  stopScript = pkgs.writeShellScript "home-assistant-vm-stop" ''
    set -eu

    sock=/run/home-assistant/qemu-monitor.sock
    pidfile=/run/home-assistant/qemu.pid

    if [ -S "$sock" ]; then
      printf 'system_powerdown\n' | ${pkgs.socat}/bin/socat - UNIX-CONNECT:"$sock" >/dev/null 2>&1 || true
    fi

    if [ -r "$pidfile" ]; then
      pid="$(cat "$pidfile")"
      i=0
      while [ "$i" -lt 90 ]; do
        if ! kill -0 "$pid" 2>/dev/null; then
          exit 0
        fi
        sleep 1
        i=$((i + 1))
      done
    fi
  '';
in
{
  networking.networkmanager.ensureProfiles.profiles = nmProfiles;

  # Pre-seed the same profiles before NetworkManager starts so it never has a
  # chance to activate the auto-generated "Wired connection 1" profile first.
  systemd.tmpfiles.rules = [
    "d /run/NetworkManager/system-connections 0700 root root -"
  ] ++ lib.mapAttrsToList (
    name: file:
    "C /run/NetworkManager/system-connections/${name}.nmconnection 0600 root root - ${file}"
  ) nmProfileFiles;

  boot.kernelModules = [ "tun" ];

  users.groups.home-assistant = { };
  users.users.home-assistant = {
    description = "Home Assistant OS VM";
    isSystemUser = true;
    group = "home-assistant";
    home = stateDir;
    createHome = false;
    extraGroups = [ "kvm" ];
  };

  systemd.services.home-assistant-image = {
    description = "Download Home Assistant OS qcow2 image";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = with pkgs; [
      curl
      xz
      coreutils
      qemu_kvm
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      User = "home-assistant";
      Group = "home-assistant";
      StateDirectory = "home-assistant";
      StateDirectoryMode = "0750";
      TimeoutStartSec = "30min";
      ExecStart = imageScript;
    };
  };

  systemd.services.home-assistant-tap = {
    description = "Create tap interface for Home Assistant VM";
    wantedBy = [ "multi-user.target" ];
    before = [ "home-assistant-vm.service" ];
    wants = [ "network-online.target" ];
    after = [
      "network.target"
      "network-online.target"
    ];
    path = [ pkgs.iproute2 ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "home-assistant-tap" ''
        set -euo pipefail

        if ! ip link show dev tap-ha >/dev/null 2>&1; then
          ip tuntap add dev tap-ha mode tap user home-assistant
        fi
        ip link set dev tap-ha master br0
        ip link set dev tap-ha up
      '';
    };
  };

  systemd.services.home-assistant-vm = {
    description = "Home Assistant OS KVM virtual machine";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [
      "network-online.target"
      "home-assistant-image.service"
      "home-assistant-tap.service"
    ];
    requires = [
      "home-assistant-image.service"
      "home-assistant-tap.service"
    ];
    path = [
      pkgs.coreutils
      pkgs.socat
    ];
    serviceConfig = {
      Type = "simple";
      User = "home-assistant";
      Group = "home-assistant";
      SupplementaryGroups = [ "kvm" ];
      StateDirectory = "home-assistant";
      StateDirectoryMode = "0750";
      RuntimeDirectory = "home-assistant";
      RuntimeDirectoryMode = "0750";
      ReadWritePaths = [ stateDir ];
      ExecStart = lib.concatStringsSep " " [
        "${qemu}/bin/qemu-system-x86_64"
        "-name home-assistant"
        "-machine q35,accel=kvm"
        "-cpu host"
        "-smp 4"
        "-m 4096"
        "-drive if=pflash,format=raw,unit=0,readonly=on,file=${ovmf}/FV/OVMF_CODE.fd"
        "-drive if=pflash,format=raw,unit=1,file=${stateDir}/OVMF_VARS.fd"
        "-drive file=${stateDir}/haos.qcow2,if=virtio,format=qcow2,discard=unmap"
        "-netdev tap,id=net0,ifname=tap-ha,script=no,downscript=no"
        "-device virtio-net-pci,netdev=net0,mac=${haMac}"
        "-object rng-random,filename=/dev/urandom,id=rng0"
        "-device virtio-rng-pci,rng=rng0"
        "-display none"
        "-serial stdio"
        "-monitor unix:/run/home-assistant/qemu-monitor.sock,server=on,wait=off"
        "-pidfile /run/home-assistant/qemu.pid"
      ];
      ExecStop = stopScript;
      TimeoutStopSec = "120";
      Restart = "on-failure";
      RestartSec = "10";
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      NoNewPrivileges = true;
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
        "AF_NETLINK"
      ];
    };
  };

  # Reuse the existing cloudflared tunnel (defined in vaultwarden.nix).
  # Fresh HAOS installs listen on port 80 since Home Assistant 2026.8.
  services.cloudflared.tunnels.vaultwarden.ingress."homeassistant.guruprasadah.me" =
    "http://${haIp}:80";
}
