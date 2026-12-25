{ ... }:

{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # NixOS uses this option to select the NVIDIA driver; it does not enable X11.
  services.xserver.videoDrivers = [ "nvidia" ];
  boot.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_drm" ];
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
  };

  security.rtkit.enable = true;
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    extraConfig.pipewire."10-speaker-to-mic" = {
      "context.modules" = [
        {
          name = "libpipewire-module-loopback";
          args = {
            "node.description" = "Speaker to Mic";
            "audio.position" = [ "FL" "FR" ];
            "capture.props" = {
              "node.name" = "speaker_to_mic.capture";
              "stream.capture.sink" = true;
              "node.passive" = true;
            };
            "playback.props" = {
              "node.name" = "speaker_to_mic";
              "node.description" = "Speaker to Mic";
              "media.class" = "Audio/Source";
            };
          };
        }
      ];
    };
  };

  hardware.graphics.enable = true;
  hardware.enableRedistributableFirmware = true;
}
