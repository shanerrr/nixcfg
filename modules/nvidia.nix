{ config, ... }:

{
  #### Nvidia (latest open drivers) #####
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Cap NVIDIA's free buffer pool so niri/Wayland doesn't leak VRAM.
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text = ''
    {
      "rules": [ { "pattern": [], "profile": "Limit Free Buffer Pool" } ],
      "profiles": [
        {
          "name": "Limit Free Buffer Pool",
          "settings": [ { "key": "GLVidHeapReuseRatio", "value": 0 } ]
        }
      ]
    }
  '';
}
