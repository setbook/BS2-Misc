# Conapro ModLoader v0.4

通用 RGSS 模组加载器，按 Ruby 版本分成三份自包含脚本。适用于任何 RPG Maker
VX Ace（RGSS3）游戏，也兼容 mkxp-z / MTool 的 Ruby 3.1 环境；Ruby 1.8 版额外
兼容 RPG Maker XP / VX（RGSS1/RGSS2）的 Ruby 1.8.1。

## 版本选择

| 目录 | 目标 Ruby | 适用环境 | 安装方式 |
|---|---|---|---|
| `ruby31/mod_script.rb` | 3.1.x | mkxp-z / MTool（rgss313） | 放进游戏根目录，在 `mkxp.json` 的 `preloadScript` 末尾加 `"mod_script.rb"` |
| `ruby19/mod_script.rb` | 1.9.2 | RPG Maker VX Ace 原版 RGSS3 | 作为 `Scripts.rvdata2` 的第一个脚本（或用你的注入方式） |
| `ruby18/mod_script.rb` | 1.8.1 | RPG Maker XP / VX 原版 RGSS1/RGSS2 | 作为 `Scripts.rvdata2` 的第一个脚本 |

不确定用哪个时：在游戏里打印 `RUBY_VERSION`，前两位对号入座。

## 功能

- **VFS 重定向**：`Mods/big_mods/*/` 里的资源（Graphics/Audio 等）优先于游戏原文件。
- **数据合并**：多个大 Mod 的 `Data/*.rvdata2` 按原版 → 模组顺序做三方合并
  （数组逐项、Table/Color/Tone 逐分量、对象按实例变量），而不是整表覆盖。
- **自动覆盖安装**：`Mods/big_mods/<名字>/` 带 `Data/Scripts.rvdata2` 且无
  `overlay.txt` 的整包模组，会备份原版到 `Data_原版备份/` 后覆盖安装。
- **小 Mod**：`Mods/small_mods/<名字>/*.rb` 逐个 `eval` 加载。
- **平面格式 Mod**：`Mods/<名字>/main.rb`（dazashu 格式）。
- **大 Mod 脚本包**：`Mods/big_mods/<名字>/Data/Scripts.rvdata2` 按顺序解压加载，
  支持同名脚本叠加、`overlay.txt` 模式、重复定义检测。
- **资源搜索**：图片、音频在 Mods 目录里按同名文件查找并优先使用。

## 目录约定

```
游戏根目录/
  mod_script.rb              ← 本加载器（选一个版本）
  Mods/
    load_order.txt           可选：每行一个模组名，指定 big_mods 加载顺序
    merge_overrides.txt      可选：每行 "路径 = 1|2|max|min|sum"
    big_mods/
      <名字>/Data/*.rvdata2
      <名字>/Graphics/...
      <名字>/Audio/...
      <名字>/required_files.txt   可选：缺少这些文件时报错
      <名字>/required_dirs.txt    可选：自动建空目录
      <名字>/overlay.txt          可选：overlay 模式
    small_mods/
      <名字>/*.rb
    <名字>/main.rb           平面格式模组
```

## 日志

- `conapro_merge.log` — 模组合并/冲突记录
- `conapro_vfs_error.log` — VFS 必需文件缺失
- `small_mod_load.log` / `small_mod_error.log` — 小 Mod 加载
- `big_mod_load.log` / `big_mod_error.log` — 大 Mod 脚本加载
- `mods_vfs_error.log` — 图片加载错误
- `Mods/mod_loader.log` — ModLoader 统一日志（含加载器版本与 Ruby 版本）

## v0.4 改动

1. 修复大 Mod 脚本循环里 `scripts` 在赋值前被引用的 bug（首次迭代会抛
   `NameError`，导致整包替换型警告失效）。
2. 小 Mod 的 `eval` 带上文件名和行号，报错可定位。
3. 所有 hook 的 `alias` 改为幂等（重复加载不会递归）。
4. `Marshal.load` 改用 `File.binread`，避免文件句柄泄漏。
5. `Scene_Title` 钩子改用 `class_eval` + 幂等 alias，避免重复定义时
   `superclass mismatch`。
6. 新增 `CONAPRO_LOADER_VERSION` / `CONAPRO_RUBY_TARGET` 常量，日志里打印
   加载器版本与 `RUBY_VERSION`。
7. Ruby 1.8 版内置兼容层：`String#start_with?/end_with?`、`Enumerable#count`、
   `Hash#key?`、`Dir.exist?`、`File.binread/binwrite`、`force_encoding` 兜底，
   并用 `rb` 模式读文件。

## 注意事项

- 三个版本功能一致，区别只在 Ruby 语法/API 兼容层与文件头标识。
- 需要 `Zlib`（RGSS 自带）。
- 加载器在后台线程里等 `Graphics`/`Scene_Base`/`Scene_Title` 定义好后才挂钩
  `Scene_Title#start`，所以原版 RGSS 下也建议在 `Scripts.rvdata2` 里最先加载它。
- 模组请自行备份；自动覆盖安装会写 `Data_原版备份/`。
- 许可证沿用仓库根目录的 PolyForm Noncommercial 1.0.0。

## Ruby 兼容层（ruby_compat.rb）

嵌入在 `ORIGINAL_MOD_CODE` 最前面，preload 阶段最先执行（早于所有游戏脚本）：

- Ruby 3.x：模拟 1.9 语义 —— `String#split` 带块忽略块返回数组（修「王耀誓约」这类旧写法）、
  补回 `Fixnum/Bignum`、`File.exists?`、`Object#=~`、`taint` 等 3.2 移除的 API；
- Ruby 1.9：补 1.8 语义 —— `String#each`、`String#to_a`、`start_with?/end_with?`、
  `Enumerable#count`、`Hash#key?`、`Dir.exist?`；
- Ruby 1.8：原样；
- 某一层失败自动回退到更旧一层（3.1 → 1.9 → 1.8），日志写在 `conapro_compat.log`。

## 动态加载大模组（v0.4.1）

不再把大模组的数据复制进游戏 `Data/`（游戏更新频繁时静态覆盖会失效）。
大模组放到 `Mods/big_mods/<名字>/` 即可，全部动态生效：

- `Data/*.rvdata2` — 由 `load_data` 覆写做内存合并（ConaproMerge），不写原文件
- `Data/Scripts.rvdata2` — 脚本包在 LATE 阶段动态加载（不复制到 Data）
- `Graphics/`、`Audio/` — 资源重定向（VFS / 图片 / 音频搜索）
- `overlay.txt` — overlay 模式（整包替换型脚本）

小模组仍是 `Mods/small_mods/<名字>/*.rb`，平面格式 `Mods/<名字>/main.rb`。
`ConaproAutoInstall.run` 已停用（`installed = 0`）。
