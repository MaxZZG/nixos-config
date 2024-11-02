# 本机角色(纯数据,不是模块)。由 flake.nix 读取并传给 modules/features 的发现器,
# 决定导入 modules/features/ 下哪些角色目录;可用角色 = 那里除 _common 外的目录名。
#   "high-performance" → 重型软件(串流/录屏/虚拟机/ollama/steam)
#   "development"      → 编译器工具链/neovim
# 需要企业微信时加 "work"。
[
  "LLM_server"
  "development"
  "social"
  "vedio"
  "game"
  "embedded"
]
