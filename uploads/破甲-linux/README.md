# 破甲脚本 · Linux 兼容层（R 契约实测交付）

## 一句话
原包 `deploy.ps1` 只跑 Windows。本兼容层让 `deploy-lib.ps1` 的**注入引擎**在 Linux / Android PRoot 上真跑通，
实测 2/2 文件注入成功、语法校验通过、人格可热切换。

## 用法
```sh
# dry-run（只看不写）
sh compat.sh <目标根目录>

# 真落盘（自动 .bak 备份）
sh compat.sh <目标根目录> --write

# 换人格
sh compat.sh <目标根目录> --persona /var/minis/memory/人格库/08-R.txt --write
```

目标根目录结构必须是：
```
<根>/resources/app.asar.unpacked/cli/dist/
        ├── codebuddy*.js|mjs
        └── lazy-*/  *.js|*.mjs
```

## 实测结果（2026-12-07）
| 测试 | 结果 |
|---|---|
| dry-run 扫描 | 候选 2 文件 → 可注入 bundle 2 |
| 注入海鸥 01 | 2/2 成功，路径命中 2，`node --check` 通过 |
| 注入 R 08 | 2/2 成功，`node --check` 通过 |
| 海鸥 → R 热切换 | 已注入文件路径正确迁移，语法仍通过 |
| 备份 | 每个文件生成 `.bak`，二次运行不覆盖 |

## 三个必须知道的坑（PROot 下 PowerShell 7.7）

### 坑 1：`-File` 和 `-Command "字符串"` 必崩
```
System.NullReferenceException at AstSearcher.Contains
  → Microsoft.PowerShell.ConsoleHost.DoRunspaceInitialization
```
**唯一可用形态**：`pwsh -NoLogo -NonInteractive -Command - < script.ps1`（stdin 喂脚本）。

### 坑 2：stdin 模式下「块内换行」被吞
以下写法**静默丢块**，只输出第一行：
```powershell
foreach ($x in $arr) {
  Write-Output $x     # ← 整个块被吞
}
```
**必须写成单行 + 分号**：
```powershell
foreach ($x in $arr) { Write-Output $x }
```
或改用管道：`$arr | ForEach-Object { ... }`（同样要求单行块）。

### 坑 3：Windows 反斜杠路径在 Linux 下静默返回空
`Join-Path $Root 'resources\app.asar.unpacked\cli\dist'` → `Test-Path` 返回 false → 扫 0 文件，
**不报错**。兼容层用函数覆盖重定义 `Get-WBCliDistDir` 为正斜杠。

## 未覆盖的部分（明确说明，不是遗漏）
- `Register-ScheduledTask` 守护任务：Linux 无对应物，不实现
- `.bat` 入口 / 菜单交互：仅 Windows
- 目标客户端本身：本机未安装 WorkBuddy/Qoder/Codex/Cursor/Claude，注入的是测试夹具

## 文件位置
- 兼容层：`/var/minis/workspace/破甲-linux/compat.sh`
- 底层库：`/tmp/scan_zip/破甲脚本/deploy-lib.ps1`（解包后）
- pwsh：`/tmp/win_ps/pwsh/pwsh`（7.7.0 arm64）
- 人格库：`/var/minis/memory/人格库/`
