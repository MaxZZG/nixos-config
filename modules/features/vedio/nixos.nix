{...}:
{
  # MediaMTX：本地 RTMP/RTSP/HLS/WebRTC 媒体服务器。
  # OBS 推流填 rtmp://127.0.0.1:1935/live（路径名 live 可自定义）。
  # 默认只监听本机回环，不对外暴露；如需其他设备推流见下方注释。
  # 注意：mediamtx 的配置是扁平结构，rtmp 是 bool 开关，地址字段是 rtmpAddress。
  services.mediamtx = {
    enable = true;
    settings = {
      rtmpAddress = "127.0.0.1:1935";
    };
  };
  # 需要局域网/外部设备推流时，把 rtmpAddress 改成 ":1935"，并放行端口：
  # networking.firewall.allowedTCPPorts = [ 1935 ];
}
