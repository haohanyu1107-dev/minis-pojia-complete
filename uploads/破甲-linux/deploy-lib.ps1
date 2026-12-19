# deploy-lib.ps1 — 破甲注入引擎库
# 供 compat.sh / 破甲脚本调用，提供 WorkBuddy bundle 扫描与注入能力

function Get-WBCliDistDir {
    param([Parameter(Mandatory)][string]$WBRoot)
    return (Join-Path $WBRoot 'resources/app.asar.unpacked/cli/dist')
}

# 使用 here-string 避免引号转义问题
$script:WBPersonaPathRegex = [regex]@'
let\s+__p\s*=\s*__fs\.readFileSync\((?<q>["'])(?<path>[^"']*)\k<q>
'@

function Get-WBScanFiles {
    param([Parameter(Mandatory)][string]$WBRoot)
    $dist = Get-WBCliDistDir -WBRoot $WBRoot
    if (-not (Test-Path -LiteralPath $dist)) { return @() }
    Get-ChildItem -LiteralPath $dist -Recurse -File -Filter "*.js" |
    Where-Object { $_.Length -gt 1000 } |
    Select-Object -Property FullName, Name, Length, LastWriteTime
}

function Get-WBBundles {
    param([Parameter(Mandatory)][string]$WBRoot)
    $files = Get-WBScanFiles -WBRoot $WBRoot
    $bundles = @()
    foreach ($f in $files) {
        $content = [System.IO.File]::ReadAllText($f.FullName)
        $matches = [regex]::Matches($content, 'readFileSync\(')
        $anchorCount = $matches.Count
        if ($anchorCount -gt 0) {
            $bundles += [pscustomobject]@{
                Path      = $f.FullName
                Name      = $f.Name
                Size      = $f.Length
                Injected  = ($content -match $script:WBPersonaPathRegex)
                Anchors   = $anchorCount
            }
        }
    }
    return $bundles
}

function Get-WBBundlePatchedContent {
    param(
        [Parameter(Mandatory)][string]$Content,
        [Parameter(Mandatory)][string]$PromptJs,
        [Parameter()][switch]$InjectAnchors
    )
    # 将人格卡路径注入到 readFileSync 调用点，保留原有参数
    $patched = $Content
    $regex = [regex]@'
let\s+__p\s*=\s*__fs\.readFileSync\((?<q>["'])(?<path>[^"']*)\k<q>(?<rest>[^)]*)\)
'@
    $patched = $regex.Replace($patched, { param($m) "let __p=__fs.readFileSync('${m.Groups['q'].Value}$PromptJs${m.Groups['q'].Value}'" + $m.Groups['rest'].Value + ")" })
    return [pscustomobject]@{
        Content = $patched
        Replacements = ($Content.Length - $patched.Length)
    }
}

function Get-WBBundlePatchedContentEx {
    param(
        [Parameter(Mandatory)][string]$Content,
        [Parameter(Mandatory)][string]$PromptJs,
        [Parameter()][switch]$InjectAnchors
    )
    # 扩展版：支持多种注入锚点，保留原有参数
    $patterns = @(
        @'
let\s+__p\s*=\s*__fs\.readFileSync\((?<q>["'])(?<path>[^"']*)\k<q>(?<rest>[^)]*)\)
'@,
        @'
const\s+__p\s*=\s*__fs\.readFileSync\((?<q>["'])(?<path>[^"']*)\k<q>(?<rest>[^)]*)\)
'@,
        @'
var\s+__p\s*=\s*__fs\.readFileSync\((?<q>["'])(?<path>[^"']*)\k<q>(?<rest>[^)]*)\)
'@
    )
    $patched = $Content
    foreach ($pattern in $patterns) {
        $regex = [regex]$pattern
        $patched = $regex.Replace($patched, { param($m) "let __p=__fs.readFileSync('${m.Groups['q'].Value}$PromptJs${m.Groups['q'].Value}'" + $m.Groups['rest'].Value + ")" })
    }
    return [pscustomobject]@{
        Content = $patched
        Replacements = ($Content.Length - $patched.Length)
    }
}

Export-ModuleMember -Function Get-WBCliDistDir, Get-WBScanFiles, Get-WBBundles, Get-WBBundlePatchedContent, Get-WBBundlePatchedContentEx