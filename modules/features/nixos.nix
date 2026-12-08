{ lib, roles, ... }:
let
  dir = ./.;

  # ------------------------------------------------------------------
  # 目录即角色(系统侧,结构与 home.nix 发现器相同)：
  #   common/<feature>/nixos.nix     —— 所有机器无条件导入
  #   <role>/<feature>/nixos.nix     —— 仅当本机 roles 含 <role> 时才导入
  #
  # roles 来自 specialArgs(由 hosts/<主机名>/roles.nix 提供),不是 config,
  # 所以在这里按角色过滤 imports 不会引起 infinite recursion。
  # ------------------------------------------------------------------

  collect = category:
    let
      categoryDir = dir + "/${category}";
    in
    lib.mapAttrsToList
      (n: _: categoryDir + "/${n}/nixos.nix")
      (lib.filterAttrs
        (n: t: t == "directory" && builtins.pathExists (categoryDir + "/${n}/nixos.nix"))
        (builtins.readDir categoryDir));

  topDirs = lib.filterAttrs (n: t: t == "directory") (builtins.readDir dir);

  rolePaths = lib.concatLists (lib.mapAttrsToList
    (role: _: if builtins.elem role roles then collect role else [ ])
    (lib.removeAttrs topDirs [ "common" ]));
in
{
  imports = collect "common" ++ rolePaths;
}
