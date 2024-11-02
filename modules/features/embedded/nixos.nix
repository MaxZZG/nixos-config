{ pkgs, username, ... }:
{
  # 重型软件的系统侧支持(需要 root/服务/用户组的部分;纯用户态软件在 ./home.nix)。
  # qemu/KVM 虚拟机系统侧:libvirtd 守护进程
  virtualisation.libvirtd.enable = true;

  # 让本机用户能直接用 /dev/kvm 与 libvirt,无需每条命令 sudo。
  # extraGroups 为 list 类型,会与 user.nix 里的 [ wheel networkmanager ] 自动合并。
  users.users.${username}.extraGroups = [ "kvm" "libvirtd" ];
}
