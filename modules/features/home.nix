{ lib, roles, ... }:
let
  dir = ./.;

  # ------------------------------------------------------------------
  # 目录即角色(结构：<分类>/<feature>/home.nix)
  #   _common/<feature>/home.nix    —— 所有机器无条件导入(基础组件)
  #   <role>/<feature>/home.nix     —— 仅当本机 roles 含 <role> 时才导入
  #
  # roles 来自 specialArgs(由 hosts/<主机名>/roles.nix 提供),不是 config,
  # 所以在这里按角色过滤 imports 不会引起 infinite recursion。
  # 各 feature 模块因此无需写门控,只管配置本身。
  # ------------------------------------------------------------------

  # 给定一个分类目录,返回其下所有 feature 的 home.nix 路径。
  # 同时兼容两种布局：
  #   <category>/<feature>/home.nix  (标准两层结构)
  #   <category>/home.nix            (扁平结构,如 vedio)
  collect = category:
    let
      categoryDir = dir + "/${category}";
      # 扁平结构：目录自身就是模块
      flat = lib.optional (builtins.pathExists (categoryDir + "/home.nix"))
        (categoryDir + "/home.nix");
      # 两层结构：每个子目录里的 home.nix
      nested = lib.mapAttrsToList
        (n: _: categoryDir + "/${n}/home.nix")
        (lib.filterAttrs
          (n: t: t == "directory" && builtins.pathExists (categoryDir + "/${n}/home.nix"))
          (builtins.readDir categoryDir));
    in flat ++ nested;

  topDirs = lib.filterAttrs (n: t: t == "directory") (builtins.readDir dir);

  # 除 _common 外的顶层目录即角色目录,目录名 = 角色名
  rolePaths = lib.concatLists (lib.mapAttrsToList
    (role: _: if builtins.elem role roles then collect role else [ ])
    (lib.removeAttrs topDirs [ "_common" ]));
in
{
  imports = collect "_common" ++ rolePaths;
}
