<#
.SYNOPSIS
  巡检 skill 安装点：统计 junction / 实体目录 / 断链 / 两跳以上，并列出「实体目录但源仓库有同名」的可疑副本。

.DESCRIPTION
  配合 references/skill-install.md §三「安装方式：目录链接（支持按宿主需要做两跳）」使用。
  判读口径：
    junction   —— 安装点数量，正常应接近全部
    实体        —— 安装点里放真实目录的数量（不含点开头内置目录如 .system）；传 -Detail 可列出明细
    断链        —— 目标路径不存在，必须修（安全删链接重建，不动源）
    两跳以上    —— 链接指向的仍是链接（为不支持 .agents 的宿主如 Antigravity 在 .gemini 下刻意做两跳属正常，否则建议压平）
    可疑副本    —— 实体目录名在源仓库里也有的，基本等于「该链接却拷了一份」

.PARAMETER Roots
  要巡检的安装点根目录，默认为 .agents 枢纽根。

.PARAMETER SourceRoots
  源仓库根（按含 SKILL.md 的目录递归建索引，兼容平铺仓、skills/ 子目录与多级分域仓），用于判断实体目录是否为可疑副本。

.EXAMPLE
  .\Check-SkillLinks.ps1
  .\Check-SkillLinks.ps1 -Roots "$env:USERPROFILE\.agents\skills","$env:USERPROFILE\.claude\skills" -SourceRoots "C:\path\to\your-skills-repo"

.NOTES
  只读脚本：不创建、不删除、不修改任何链接或文件。
#>
[CmdletBinding()]
param(
  [string[]]$Roots = @(Join-Path $env:USERPROFILE '.agents\skills'),
  [string[]]$SourceRoots = @(),
  [switch]$Detail
)

$ErrorActionPreference = 'Stop'

function Get-LinkTarget {
  param([System.IO.FileSystemInfo]$Item)
  if ($Item.Target) { return @($Item.Target)[0] }
  if ($Item.PSObject.Properties['LinkTarget'] -and $Item.LinkTarget) { return [string]$Item.LinkTarget }
  return $null
}

# 源仓库里所有含 SKILL.md 的目录 -> 真身路径（不依赖父目录名）
$sourceIndex = @{}
foreach ($src in $SourceRoots) {
  if (-not (Test-Path -LiteralPath $src)) { continue }
  Get-ChildItem -LiteralPath $src -Filter 'SKILL.md' -File -Recurse -Depth 4 -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch '[\\/](\.git|node_modules|_archive)[\\/]' } |
    ForEach-Object {
      $dir = $_.Directory
      if ($dir -and -not $sourceIndex.ContainsKey($dir.Name)) {
        $sourceIndex[$dir.Name] = $dir.FullName
      }
    }
}

$exitBroken = 0
foreach ($root in $Roots) {
  if (-not (Test-Path -LiteralPath $root)) { Write-Warning "根目录不存在：$root"; continue }
  $link = 0; $real = @(); $dotDirs = @(); $broken = @(); $multiHop = @()
  foreach ($d in Get-ChildItem -LiteralPath $root -Directory -Force) {
    if ($d.Name.StartsWith('.')) {
      $dotDirs += $d.Name
      continue
    }
    if ($d.LinkType) {
      $link++
      $t = Get-LinkTarget $d
      if (-not $t) { $broken += $d.Name; continue }
      $resolved = if ([System.IO.Path]::IsPathRooted($t)) { $t } else { [System.IO.Path]::GetFullPath((Join-Path $d.Parent.FullName $t)) }
      if (-not (Test-Path -LiteralPath $resolved)) { $broken += $d.Name; continue }
      $next = Get-Item -LiteralPath $resolved -Force -ErrorAction SilentlyContinue
      if ($next -and $next.LinkType) { $multiHop += ($d.Name + ' -> ' + $resolved) }
    } else {
      $real += $d.Name
    }
  }
  $suspicious = @($real | Where-Object { $sourceIndex.ContainsKey($_) })

  Write-Output ""
  Write-Output ("=== " + $root)
  $dotSuffix = if ($dotDirs.Count) { "   内置点目录=" + $dotDirs.Count } else { "" }
  Write-Output ("  junction=$link   实体=" + $real.Count + "   断链=" + $broken.Count + "   两跳以上=" + $multiHop.Count + $dotSuffix)
  if ($SourceRoots.Count -gt 0) {
    Write-Output ("  已索引源仓 skill: " + $sourceIndex.Count + " 个")
  }
  if ($broken.Count) {
    $exitBroken += $broken.Count
    Write-Output ("  [必须修] 断链: " + ($broken -join ', '))
  }
  if ($multiHop.Count) {
    Write-Output ("  [建议压平] 两跳以上: " + ($multiHop.Count) + " 个")
    if ($Detail) { $multiHop | ForEach-Object { Write-Output ("    - " + $_) } }
  }
  if ($suspicious.Count) {
    Write-Output ("  [可疑副本] 实体目录在源仓库有同名: " + ($suspicious -join ', '))
  }
  if ($real.Count -and -not $suspicious.Count) {
    Write-Output ("  实体目录（源仓库无同名，属正常安装）: " + $real.Count + " 个")
  }
  if ($Detail -and $real.Count) {
    Write-Output ("  [明细] 实体目录: " + ($real -join ', '))
  }
}

Write-Output ""
if ($exitBroken -gt 0) {
  Write-Output ("巡检结果：发现 $exitBroken 个断链，需要修复。")
  exit 1
}
Write-Output "巡检结果：无断链。"
exit 0
