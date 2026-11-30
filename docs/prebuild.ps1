# prebuild.ps1 — 在 docfx build 前同步 TKWF 版本号到文档站
# 从 _TKWF/docs/CHANGELOG.md 提取最新 3 版本，更新 7 处维护点：
#   1. docs/llms.txt                        — 当前同步版本号
#   2. docs/index.md                        — 版本动态区块 + Hero badge
#   3. docs/articles/agentic/source-doc-map.md — 对齐 TKWF 版本号
#   4. docs/content/site.json               — SPA 站点版本号
#   5. docs/content/home/versions.json       — SPA 版本动态表
#   6. docs/content/home/hero.json           — SPA Hero 版本徽章
#   7. (index.md 将在 SPA 集成后废弃)
#
# 用法: pwsh docs/prebuild.ps1
# 依赖: ../_TKWF 仓库已 checkout（CI 中由 workflow 控制）

param(
    [string]$TKWFSourceRoot = "",
    [string]$DocsRoot = "docs"
)

$ErrorActionPreference = "Stop"

# ---- 0. 定位 _TKWF 仓库 ----
# 留空时自动探测：本地兄弟目录 ../_TKWF，CI 中 workflow 检出位置 src/TKW.Framework。
# 此前固定默认 "../_TKWF" 导致 CI 静默跳过全部版本同步（CHANGELOG 实际在 src/TKW.Framework/docs/）。
if (-not $TKWFSourceRoot) {
    foreach ($candidate in @("../_TKWF", "src/TKW.Framework")) {
        if (Test-Path (Join-Path $candidate "docs" "CHANGELOG.md")) {
            $TKWFSourceRoot = $candidate
            break
        }
    }
    if (-not $TKWFSourceRoot) { $TKWFSourceRoot = "../_TKWF" }
}
Write-Host "TKWF 仓库: $TKWFSourceRoot"

# 逐字写入——Set-Content -Value 会把以换行结尾的字符串当成"末尾空行"，再追加一个 OS 换行符，
# 导致每次运行都给文件累积一个空行（非幂等）。UTF8Encoding($false) 不写 BOM，保留文件既有换行风格。
function Write-FileVerbatim {
    param([string]$Path, [string]$Content)
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

# ---- 1. 读取 CHANGELOG ----
# 框架仓 2026-11-30 将 docs/CHANGELOG.md 移动并更名为 docs/02-迭代开发/变更记录.md
# （原路径留跳转桩，内容不再维护）——优先读新路径，回退旧路径兼容历史提交。
$changelog = Join-Path $TKWFSourceRoot "docs" "02-迭代开发" "变更记录.md"
if (-not (Test-Path $changelog)) {
    $changelog = Join-Path $TKWFSourceRoot "docs" "CHANGELOG.md"
}
if (-not (Test-Path $changelog)) {
    Write-Error "未找到 CHANGELOG: $changelog —— 版本同步失败（请以 -TKWFSourceRoot 指定 _TKWF 仓库路径）"
    exit 1
}

$content = Get-Content $changelog -Raw

# 解析版本条目，兼容两种格式：
#   格式 A（旧）: ## [{version}] — {date}
#   格式 B（v4.10.x 起）: ## [{version}]  换行  > {date} · {摘要}
$versionPattern     = '^## \[(\d+\.\d+\.\d+)\]\s*—\s*(\d{4}-\d{2}-\d{2})\s*$'
$versionPatternBare = '^## \[(\d+\.\d+\.\d+)\]\s*$'
$dateDescPattern    = '^>\s*(\d{4}-\d{2}-\d{2})\s*·\s*(.+)$'

function Get-TagDate([string]$ver) {
    $d = (& git -C $TKWFSourceRoot log -1 --format='%ad' --date=short "v$ver" 2>$null)
    if ($d) { return $d.Trim() } else { return "" }
}

$entries = [System.Collections.ArrayList]@()
$currentVer = $null
$currentDate = $null
$currentDesc = ""

foreach ($line in $content -split "`n") {
    $line = $line.Trim()
    if ($line -match $versionPattern) {
        # 保存前一条
        if ($currentVer) {
            $null = $entries.Add(@{Ver=$currentVer; Date=$currentDate; Desc=$currentDesc.Trim()})
        }
        $currentVer = $Matches[1]
        $currentDate = $Matches[2]
        $currentDesc = ""
    } elseif ($line -match $versionPatternBare) {
        # 格式 B：日期在随后的 blockquote 摘要行里
        if ($currentVer) {
            $null = $entries.Add(@{Ver=$currentVer; Date=$currentDate; Desc=$currentDesc.Trim()})
        }
        $currentVer = $Matches[1]
        $currentDate = $null
        $currentDesc = ""
    } elseif ($currentVer) {
        if ($line -match $dateDescPattern) {
            # "> 2026-10-27 · 摘要" —— 日期 + 摘要一次补齐
            if (-not $currentDate) { $currentDate = $Matches[1] }
            if ($currentDesc.Trim() -eq "") { $currentDesc = $Matches[2].Trim() }
        } elseif ($line -match '^> (.+)') {
            # 无日期 blockquote（如 "> 扩展机制...：..."）—— 仅当摘要尚空时取第一行
            if ($currentDesc.Trim() -eq "") { $currentDesc += $Matches[1] + " " }
        } elseif ($currentDesc.Trim() -eq "" -and $line -match '^- (.+)') {
            # 无摘要时回退取首条 bullet（v4.9.87+ 部分版本直接 ### Fixed/Changed，无 blockquote 摘要）
            $currentDesc += ($Matches[1] -replace '\*+', '') + " "
        }
    }
}
# 保存最后一条
if ($currentVer) {
    $null = $entries.Add(@{Ver=$currentVer; Date=$currentDate; Desc=$currentDesc.Trim()})
}

# 日期缺失（格式 B 未取到 blockquote 日期）→ 回退 git tag 提交日期，保证排序可用
foreach ($e in $entries) {
    if (-not $e.Date) { $e.Date = Get-TagDate $e.Ver }
}

# 取最新 3 版本（按日期排序，取最新的 3 个）
$latest = $entries | Where-Object { $_.Date } | Sort-Object { [DateTime]::ParseExact($_.Date, "yyyy-MM-dd", $null) } -Descending | Select-Object -First 3

# ---- 1.5 git tag 权威版本校正 ----
# _TKWF CHANGELOG 自 v4.9.93 起格式漂移：v4.10.x 全部堆积在 [Unreleased] 块（无独立版本头）、
# v4.9.93+ 版本头无日期——日期正则解析不到，导致本站版本号停滞（曾停在 V4.9.92 而框架已 v4.10.x）。
# 以 git tag 为权威版本源（描述从 CHANGELOG 匹配或 git log 兜底）。
$gitTagVersions = @()
try {
    $gitTagOutput = & git -C $TKWFSourceRoot tag --list 'v*' --sort=-v:refname 2>$null
    if ($LASTEXITCODE -eq 0 -and $gitTagOutput) {
        $gitTagVersions = @($gitTagOutput | ForEach-Object { ($_ -replace '^v', '').Trim() } | Where-Object { $_ -match '^\d+\.\d+\.\d+$' })
    }
} catch { }

$tagLatest = @()
foreach ($ver in ($gitTagVersions | Select-Object -First 3)) {
    $existing = $entries | Where-Object { $_.Ver -eq $ver } | Select-Object -First 1
    if ($existing) {
        $tagLatest += @{ Ver = $ver; Date = $existing.Date; Desc = $existing.Desc }
    } else {
        # 无独立版本头（v4.10.x 在 [Unreleased]）——git 日期 + Unreleased 块内 （Vx.y.z） 标注 bullet 提取描述
        $tagDate = (& git -C $TKWFSourceRoot log -1 --format='%ad' --date=short "v$ver" 2>$null).Trim()
        $esc = [regex]::Escape($ver)
        $desc = ""
        $bullet = [regex]::Match($content, "(?ms)^-\s*\*\*([^*]+[（(][Vv]$esc[，,）)][^*]*)\*\*")
        if ($bullet.Success) {
            $desc = ($bullet.Groups[1].Value -replace '[（(][Vv][^）)]*[）)]', '').Trim()
        }
        if (-not $desc) {
            $desc = (& git -C $TKWFSourceRoot log -1 --format='%s' "v$ver" 2>$null).Trim()
        }
        $tagLatest += @{ Ver = $ver; Date = $tagDate; Desc = $desc }
    }
}
if ($tagLatest.Count -ge 1 -and ($latest.Count -eq 0 -or $tagLatest[0].Ver -ne $latest[0].Ver)) {
    $parsedVer = if ($latest.Count -ge 1) { $latest[0].Ver } else { "无" }
    Write-Host "  ℹ️  CHANGELOG 解析到 $parsedVer（格式漂移/跳转桩），采用 git tag 权威版本 $($tagLatest[0].Ver)"
    $latest = $tagLatest
}

if ($latest.Count -eq 0) {
    Write-Warning "CHANGELOG 中未解析到版本条目"
    exit 0
}

$newestVer = $latest[0].Ver
Write-Host "当前最新版本: V$newestVer"

# ---- 2. 更新 llms.txt ----
$llms = Join-Path $DocsRoot "llms.txt"
if (Test-Path $llms) {
    $llmsContent = Get-Content $llms -Raw
    $llmsContent = $llmsContent -replace '- 当前同步版本：V[\d\.]+', "- 当前同步版本：V$newestVer"
    Write-FileVerbatim $llms $llmsContent
    Write-Host "  ✅ llms.txt  → V$newestVer"
}

# ---- 2.5 更新仓库根 README.md 当前同步版本行 ----
$repoRoot = (Resolve-Path (Join-Path $DocsRoot '..')).Path
$readme = Join-Path $repoRoot 'README.md'
if (Test-Path $readme) {
    $readmeContent = Get-Content $readme -Raw
    $readmeContent = $readmeContent -replace '当前同步版本：V[\d\.]+', "当前同步版本：V$newestVer"
    Write-FileVerbatim $readme $readmeContent
    Write-Host "  ✅ README.md  → V$newestVer"
}

# ---- 3. 更新 index.md 版本动态区块 ----
$index = Join-Path $DocsRoot "index.md"
if (Test-Path $index) {
    $indexContent = Get-Content $index -Raw

    # 探测文件换行风格（混合换行时以多数为准）——避免写入破坏既有风格
    $crlfCount = [regex]::Matches($indexContent, "`r`n").Count
    $lfOnlyCount = [regex]::Matches($indexContent, "(?<!`r)`n").Count
    $fileNl = if ($crlfCount -gt $lfOnlyCount) { "`r`n" } else { "`n" }

    $tableRows = ""
    # 从新到旧排列（$latest[0] 最新）
    for ($i = 0; $i -lt $latest.Count; $i++) {
        $e = $latest[$i]
        $shortDesc = $e.Desc
        if ($shortDesc.Length -gt 80) { $shortDesc = $shortDesc.Substring(0, 80) + "…" }
        $tableRows += "| **$($e.Ver)** | $($e.Date) | $shortDesc |$fileNl"
    }

    # 替换版本动态区块中的表格（从 ## 最近版本动态 标题后到 CHANGELOG 链接前）
    # \r?\n 兼容 CRLF/LF/混合换行——固定宽度前瞻（(?<=) 不支持 [\r\n]+）
    $tablePattern = '(?s)(?<=## 最近版本动态\r?\n\r?\n).*?(?=\r?\n> 完整变更历史)'
    if ($indexContent -match $tablePattern) {
        $newBlock = "| 版本 | 日期 | 核心内容 |$fileNl|:-----|:-----|:---------|$fileNl$tableRows"
        $indexContent = $indexContent -replace $tablePattern, $newBlock
        Write-Host "  ✅ index.md  → V$newestVer 及前 2 版本"
    } else {
        Write-Warning "  ⚠️ index.md  未匹配到「最近版本动态」表格区块，表格未更新（请检查标题文本）"
    }

    # 同步 Hero 区版本 badge（区块 1）
    $indexContent = $indexContent -replace 'badge/version-[\d\.]+-green', "badge/version-$newestVer-green"
    $indexContent = $indexContent -replace 'alt="Version [\d\.]+"', "alt=`"Version $newestVer`""

    Write-FileVerbatim $index $indexContent
    Write-Host "  ✅ index.md Hero badge → V$newestVer"
}

# ---- 4. 更新 source-doc-map.md 对齐版本行 ----
$sdm = Join-Path $DocsRoot "articles" "agentic" "source-doc-map.md"
if (Test-Path $sdm) {
    $sdmContent = Get-Content $sdm -Raw
    $sdmContent = $sdmContent -replace '> 对齐 TKWF：V[\d\.]+', "> 对齐 TKWF：V$newestVer"
    if ($sdmContent -notmatch '> 对齐 TKWF：') {
        # 在末尾追加
        $sdmContent = $sdmContent.TrimEnd() + "`n`n---`n`n> 对齐 TKWF：V$newestVer · $(Get-Date -Format 'yyyy-MM-dd')`n"
    }
    Write-FileVerbatim $sdm $sdmContent
    Write-Host "  ✅ source-doc-map.md → V$newestVer"
}

Write-Host "版本同步完成: V$newestVer"

# ---- 5. 更新 docs/content/site.json ----
$siteJson = Join-Path $DocsRoot "content" "site.json"
if (Test-Path $siteJson) {
    $site = Get-Content $siteJson -Raw | ConvertFrom-Json
    $site.version = $newestVer
    $site | ConvertTo-Json -Depth 10 | Set-Content $siteJson -Encoding UTF8
    Write-Host "  ✅ content/site.json  → V$newestVer"
}

# ---- 6. 更新 docs/content/home/versions.json ----
$versionsJson = Join-Path $DocsRoot "content" "home" "versions.json"
if (Test-Path $versionsJson) {
    $versions = @()
    for ($i = 0; $i -lt $latest.Count; $i++) {
        $e = $latest[$i]
        # 与 index.md 表格一致：描述截断至 80 字，避免 SPA 版本卡片显示整段 CHANGELOG 正文
        $shortDesc = $e.Desc
        if ($shortDesc.Length -gt 80) { $shortDesc = $shortDesc.Substring(0, 80) + "…" }
        $versions += [ordered]@{ version = $e.Ver; date = $e.Date; description = $shortDesc }
    }
    $versions | ConvertTo-Json -Depth 5 | Set-Content $versionsJson -Encoding UTF8
    Write-Host "  ✅ content/home/versions.json  → $($latest.Count) 条版本"
}

# ---- 7. 更新 docs/content/home/hero.json 版本徽章 ----
$heroJson = Join-Path $DocsRoot "content" "home" "hero.json"
if (Test-Path $heroJson) {
    $hero = Get-Content $heroJson -Raw | ConvertFrom-Json
    foreach ($badge in $hero.badges) {
        if ($badge.label -eq "version") {
            $badge.value = $newestVer
        }
    }
    $hero | ConvertTo-Json -Depth 10 | Set-Content $heroJson -Encoding UTF8
    Write-Host "  ✅ content/home/hero.json  → badge V$newestVer"
}