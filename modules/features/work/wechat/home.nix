{ pkgs, ... }:
{
  # 企业微信(unfree 包,base.nix 已开 allowUnfree)
  home.packages = with pkgs; [
    wecom
  ];
}
