#!/bin/sh
# 破甲脚本 Linux 兼容层 v2
# 用法: sh compat.sh <目标安装根目录> [--persona <人格卡路径>] [--write]
#   --persona 默认 /var/minis/memory/人格库/01-海鸥3.0-全能技术操作员.txt
#   --write   真正落盘（默认 dry-run），落盘前自动 .bak 备份
set -u
PWSH=${PWSH:-/tmp/win_ps/pwsh/pwsh}
LIB=${LIB:-/var/minis/shared/破甲脚本/deploy-lib.ps1}
TARGET=${1:-}
[ -z "$TARGET" ] && { echo "用法: sh compat.sh <目标根目录> [--persona <路径>] [--write]"; exit 1; }
shift
PERSONA=/var/minis/memory/人格库/01-海鸥3.0-全能技术操作员.txt
WRITE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --persona) PERSONA=$2; shift 2 ;;
    --write) WRITE=1; shift ;;
    *) echo "未知参数: $1"; exit 1 ;;
  esac
done
[ -x "$PWSH" ] || { echo "找不到 pwsh: $PWSH"; exit 1; }
[ -f "$LIB" ] || { echo "找不到 deploy-lib.ps1: $LIB"; exit 1; }

# 关键：PROot 下 pwsh -File / -Command "字符串" 必崩（ConsoleHost AstSearcher 空引用），
# 且 stdin 模式下「块内换行」会被吞掉。所以：所有块写成单行，靠 ; 分隔。
cat > /tmp/_bj_compat.ps1 <<'PS1'
. $env:BJ_LIB
function Get-WBCliDistDir { param([Parameter(Mandatory)][string]$WBRoot) return (Join-Path $WBRoot 'resources/app.asar.unpacked/cli/dist') }
$script:WBPersonaPathRegex = [regex]'let __p=__fs\.readFileSync\((?<q>["''])(?<path>[^"'']*)\k<q>'
$root = $env:BJ_ROOT; $persona = $env:BJ_PERSONA; $write = ($env:BJ_WRITE -eq "1")
Write-Output ("[compat] IsWindows=" + $IsWindows + " PS=" + $PSVersionTable.PSVersion)
Write-Output "[compat] 分隔符=/ 引号=单双兼容 模式=" + $(if($write){"WRITE"}else{"DRY-RUN"})
if (-not (Test-Path -LiteralPath $root)) { Write-Output "[compat] 目标不存在: $root"; return }
$files = @(Get-WBScanFiles -WBRoot $root); Write-Output ("[scan] 候选文件 = " + $files.Count)
$files | ForEach-Object { Write-Output ("   " + $_.Name) }
$b = @(Get-WBBundles -WBRoot $root); Write-Output ("[scan] 可注入 bundle = " + $b.Count)
$b | ForEach-Object { Write-Output ("   " + $_.Name + "  injected=" + $_.Injected + "  anchors=" + $_.Anchors) }
if (-not (Test-Path -LiteralPath $persona)) { Write-Output "[inject] 人格卡缺失: $persona"; return }
Write-Output ("[persona] " + [System.IO.Path]::GetFileName($persona) + " = " + (Get-Item $persona).Length + " bytes")
$script:okCount = 0
$b | ForEach-Object { $js = [System.IO.File]::ReadAllText($_.Path); $before = ([regex]::Matches($js, 'readFileSync\(')).Count; $res = Get-WBBundlePatchedContent -Content $js -PromptJs $persona -InjectAnchors; $after = ([regex]::Matches($res.Content, 'readFileSync\(')).Count; $hit = ([regex]::Matches($res.Content, [regex]::Escape($persona))).Count; Write-Output ("[inject] " + $_.Name + "  " + $js.Length + " -> " + $res.Content.Length + " 字节  readFileSync " + $before + "->" + $after + "  人格路径命中 " + $hit); if ($hit -gt 0) { $script:okCount++ }; if ($write) { $bak = $_.Path + '.bak'; if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $_.Path -Destination $bak }; [System.IO.File]::WriteAllText($_.Path, $res.Content); Write-Output ("       已写盘  备份=" + [System.IO.Path]::GetFileName($bak)) } }
Write-Output ("[result] 成功注入 " + $script:okCount + "/" + $b.Count)
if (-not $write) { Write-Output "[dry-run] 未写盘，加 --write 落盘" }
Write-Output "[done]"
PS1

export BJ_ROOT="$TARGET" BJ_PERSONA="$PERSONA" BJ_WRITE="$WRITE" BJ_LIB="$LIB"
export DOTNET_EnableDiagnostics=0 DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1
"$PWSH" -NoLogo -NonInteractive -Command - < /tmp/_bj_compat.ps1
