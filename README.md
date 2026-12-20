# BSR 杂项仓库（BS2改版）

给群里用的公共仓库：**BS2改版（BSR）** 的模组加载器、模组、补丁、静态包和说明都在这里。

## 目录

| 目录 | 内容 |
|---|---|
| `modloader/` | Conapro ModLoader（ruby18 / ruby19 / ruby31 三版 + 安装脚本 + bootstrap + 配套模组菜单） |
| `mods/small_mods/` | 小模组（每个文件夹一个，纯 `.rb`，动态加载） |
| `mods/big_mods/` | 大模组（`Data/*.rvdata2` 动态合并 + 脚本包） |
| `patches/` | 单独补丁（恐怖手术原味、格林全敌人技能、模组菜单） |
| `packages/` | 打好的 zip，下载即用 |
| `docs/` | 安装与模组说明 |

## 快速开始

**MTool 手机**
1. 下载 `packages/bs2改版_手机一键包.zip`
2. 解压到 BS2改版 游戏根目录覆盖，重启游戏

**PC / Wine**
1. 下载 `packages/conapro-modloader-安装包.zip`
2. 按 `modloader/install/安装说明.txt` 安装（改 mkxp.json 的 preloadScript）

装好加载器后，把 `mods/` 里的内容合并进游戏根目录的 `Mods/`，或直接下载 `packages/bs2改版_模组包.zip` 解压合并。

## 模组列表（mods/small_mods）

| 模组 | 作用 |
|---|---|
| 先手20动 | 战斗先手 20 次行动 |
| 全回想 | 解锁回想室开关 |
| 冷狐F8菜单 | F8 作弊菜单（等级/金币/道具/武器/防具） |
| 冷狐作弊道具 | 冷狐作弊道具自动发放 + 强化 |
| 创意模式 | F2 风格创意菜单（含插件） |
| 周回水晶常显 | 周回水晶始终显示 |
| 小红帽常在 | 小红帽始终在场 |
| 狂鸟不唱歌 | 阻止开关 484 世界变化 |
| 誓约不断 | 誓约不中断 |
| 上限解放 | 等级/属性/道具上限（道具 99999） |
| 战力缩放 | 等级战力缩放 |
| 数字格式 | 经验值 万/亿 显示 |
| 技能解锁 | 解除职业技能等级限制 |
| 公共事件防护 | 缺失公共事件不崩溃 |
| 恐怖手术原味 | 恢复 恐怖的手术 完整 8 段连锁 |
| 格林全敌人技能 | 格林可用所有敌人技能 |
| 联机模组同步 | 联机时房主把模组发给客户端 |
| ～UI适配 | 模组菜单窗口用改版 MenuUI 皮肤 |

`mods/big_mods/02_冷狐作弊`：冷狐道具数据 + 冷狐作弊菜单（CE999 修改版：全回想 → BS1/BS2 回想室）。

## 补丁（patches）

- `恐怖手术原味/aaa_cap.rb` — 解除追加行动总次数封顶（V51AAA::MAX_TOTAL）
- `格林全敌人技能/green_enemy_skills.rb` — 格林 added_skills 并入全部敌人技能
- `模组菜单/mod_menu.rb` — 标题界面 Mods 菜单（开关模组、热重启、导入 rb/zip）

## 相关仓库

- 模组加载器：<https://github.com/setbook/BS2-ModLoader>
- 模组与补丁：<https://github.com/setbook/BS2-Mods>
- 私有工作仓：Anythings（不公开）

## License

PolyForm Noncommercial License 1.0.0 — 见 [LICENSE.md](LICENSE.md)。
