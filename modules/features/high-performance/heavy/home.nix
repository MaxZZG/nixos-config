{ pkgs, ... }:
let
  # 显式启用 CUDA 后端:override 会让 nixpkgs 重新编译 ollama 内置的 llama.cpp CUDA runner,
  # 并把 CUDA runtime 加进 LD_LIBRARY_PATH。home.packages 与 systemd 服务必须共用这一个包。
  ollamaCuda = pkgs.ollama.override { acceleration = "cuda"; };
in
{
  # 重型软件(用户态):串流/录屏/虚拟机/本地大模型。
  # 需要系统级支持(服务/用户组)的放同目录 nixos.nix。
  home.packages = with pkgs; [
    moonlight-qt # 远程串流客户端(连 Windows 端的 Sunshine 进行远程工作)
    obs-studio   # 录屏/直播
    qemu         # 虚拟机(含 qemu-system-x86_64 等用户态二进制)
    ollamaCuda   # 本地大模型运行时(CUDA 加速版),模型存 ~/.ollama
  ];

  # Ollama 用户级守护进程:放 home 而非 services.ollama(系统级),模型存 ~/.ollama 无需 sudo。
  # 用上面 let 绑定的 ollamaCuda,确保服务与命令行是同一个 CUDA 版包。
  systemd.user.services.ollama = {
    Unit = {
      Description = "Ollama local LLM server (CUDA)";
    };
    Service = {
      ExecStart = "${ollamaCuda}/bin/ollama serve";
      Restart = "always";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
