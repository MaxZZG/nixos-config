{ lib, roles, ... }:
let
  dir = ./.;

  # ------------------------------------------------------------------
  # 目录即角色(结构：<分类>/<feature>/home.nix)
  #   common/<feature>/home.nix     —— 所有机器无条件导入(基础组件)
  #   <role>/<feature>/home.nix     —— 仅当本机 roles 含 <role> 时才导入
  #
  # roles 来自 specialArgs(由 hosts/<主机名>/roles.nix 提供),不是 config,
  # 所以在这里按角色过滤 imports 不会引起 infinite recursion。
  # 各 feature 模块因此无需写门控,只管配置本身。
  # ------------------------------------------------------------------

  # 给定一个分类目录,返回其下所有 feature 的 home.nix 路径
  collect = category:
    let
      categoryDir = dir + "/${category}";
    in
    lib.mapAttrsToList
      (n: _: categoryDir + "/${n}/home.nix")
      (lib.filterAttrs
        (n: t: t == "directory" && builtins.pathExists (categoryDir + "/${n}/home.nix"))
        (builtins.readDir categoryDir));

  topDirs = lib.filterAttrs (n: t: t == "directory") (builtins.readDir dir);

  # 除 common 外的顶层目录即角色目录,目录名 = 角色名
  rolePaths = lib.concatLists (lib.mapAttrsToList
    (role: _: if builtins.elem role roles then collect role else [ ])
    (lib.removeAttrs topDirs [ "common" ]));
in
{
  imports = collect "common" ++ rolePaths;
}
