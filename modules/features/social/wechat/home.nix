{ inputs, pkgs, ... }:
{
  # 个人微信：来自 Redskaber/wechat flake，内部已用 buildFHSEnv 包好官方 deb。
  # 只有本机 roles 含 "social" 时，发现器才会导入本模块。
  home.packages = [
    inputs.wechat.packages.${pkgs.system}.wechat
  ];
}
