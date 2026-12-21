{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # davinci-resolve
  ];

  # OBS 用 home-manager module 管理，通过 wrapOBS 加载多平台推流插件。
  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      obs-multi-rtmp   # 同时推流到多个 RTMP 平台（B站/抖音/Twitch 等）
    ];
  };
}
