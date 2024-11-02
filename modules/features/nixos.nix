{ lib, roles, ... }:
let
  dir = ./.;

  # ------------------------------------------------------------------
  # 目录即角色(系统侧,结构与 home.nix 发现器相同)：
  #   _common/<feature>/nixos.nix     —— 所有机器无条件导入
  #   <role>/<feature>/nixos.nix     —— 仅当本机 roles 含 <role> 时才导入
  #
  # roles 来自 specialArgs(由 hosts/<主机名>/roles.nix 提供),不是 config,
  # 所以在这里按角色过滤 imports 不会引起 infinite recursion。
  # ------------------------------------------------------------------

  # 同时兼容两种布局：
  #   <category>/<feature>/nixos.nix  (标准两层结构)
  #   <category>/nixos.nix            (扁平结构)
  collect = category:
    let
      categoryDir = dir + "/${category}";
      flat = lib.optional (builtins.pathExists (categoryDir + "/nixos.nix"))
        (categoryDir + "/nixos.nix");
      nested = lib.mapAttrsToList
        (n: _: categoryDir + "/${n}/nixos.nix")
        (lib.filterAttrs
          (n: t: t == "directory" && builtins.pathExists (categoryDir + "/${n}/nixos.nix"))
          (builtins.readDir categoryDir));
    in flat ++ nested;

  topDirs = lib.filterAttrs (n: t: t == "directory") (builtins.readDir dir);

  rolePaths = lib.concatLists (lib.mapAttrsToList
    (role: _: if builtins.elem role roles then collect role else [ ])
    (lib.removeAttrs topDirs [ "_common" ]));
in
{
  imports = collect "_common" ++ rolePaths;
}
