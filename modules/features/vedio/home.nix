{ pkgs, ... }:
{
  home.packages = with pkgs; [
    obs-studio
    davinci-resolve
  ];
}
