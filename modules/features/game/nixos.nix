{ pkgs, ... }:
{
  # Steam:用系统模块而非 home.packages,自动启用 32-bit 图形栈 + 手柄 udev 规则。
  # allowUnfree 已在 base.nix 开启。
  programs.steam = {
    enable = true;
    # 声明式安装 GE-Proton:Steam 游戏兼容性设置里直接可选,无需手动设环境变量。
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };
}
