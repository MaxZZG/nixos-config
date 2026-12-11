{
  # NixOS 官方 module：会自动安装 clash-verge + mihomo 内核，
  # 并做系统级集成（service / TUN 所需权限等）。
  programs.clash-verge.enable = true;
}
