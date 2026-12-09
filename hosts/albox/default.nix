# =============================================================
# 本机 host：<ALBOX 服务器, 13490F + 5060Ti 16G>
# 目录名 = 主机名(构建：sudo nixos-rebuild switch --flake .#albox)
# =============================================================
{ pkgs, ... }:
{
  imports = [
    # 1) 本机硬件(在该机器上生成后覆盖本文件,见同目录模板/注释)
    ./hardware-configuration.nix
    # 2) 系统 + home-manager + 所有功能(共享)
    ../../modules/system
    # 3) 机型共享配置：从 laptop / desktop / minipc / convertible 里选一个
    ../../modules/host-types/desktop.nix
  ];

  # 本机专属 niri 配置：追加到 ~/.config/niri/config.kdl 末尾(output / cursor 等因机而异的设置)
  my.niri.extraConfig = ''
    output "DP-1" {
        scale 2.0
        hot-corners {
            off
        }
    }
    output "DP-2" {
        scale 2.0
        hot-corners {
            off
        }
    }
    output "DP-3" {
        scale 2.0
        hot-corners {
            off
        }
    }
  '';

  # 本机角色(高性能机型)声明在同目录 roles.nix。

  # ===================== Nvidia RTX5060Ti(单卡直连,无 PRIME) =====================
  # 本机只有一张 5060 Ti、没有核显,不需要 PRIME offload / nvidiaBusId / nvidia-offload 命令。
  # RTX 50 系(Blackwell)需要 open kernel modules,open 必须为 true。
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;      # Wayland(niri) 需要
    powerManagement.enable = true;  # 单卡直连,保持省电;finegrained 是 offload 场景专用,去掉
    nvidiaSettings = true;          # 带 nvidia-settings 工具
    # package = config.boot.kernelPackages.nvidiaPackages.unstable; # 驱动版本不够时打开
  };

  # Xorg 配置(如果你用X11;Wayland 不需要这行,但写上无害)
  services.xserver.videoDrivers = [ "nvidia" ];
  
  # 可选：nouveau自动黑名单,nvidia模块会自动处理,这里兜底
  boot.blacklistedKernelModules = [ "nouveau" ];

  # 可选：添加配套工具包
  environment.systemPackages = with pkgs; [
    nvidia-vaapi-driver # Nvidia硬解视频
    # CUDA 工具链:版本随 nixpkgs 渠道,与 hardware.nvidia 驱动自动匹配
    cudaPackages.cudatoolkit # nvcc + libcudart/cublas 等运行时
    cudaPackages.cudnn # 深度学习常用(可选)
  ];

  # 让非 nix 构建的 CUDA 程序(如 pip 装的 torch)也能找到 libcuda
  programs.nix-ld.enable = true;
}
