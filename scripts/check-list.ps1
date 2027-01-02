# Verifies the plugin list .claude-plugin/marketplace.json. Exit 0: all conditions met. Exit 1: names what is wrong.
# First the content of the list, then, for each plugin, its public repository: the commit in "sha" exists, is part of
# the merged history and contains the plugin. Needs Git and network access; an unreachable repository is a failure.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$listFile = '.claude-plugin/marketplace.json'
$listPath = Join-Path $root $listFile
$problems = New-Object System.Collections.Generic.List[string]

function Complete-Check {
    if ($problems.Count -gt 0) {
        $problems | ForEach-Object { Write-Output "[FAIL] $_" }
        Write-Output "RESULT: failed - $($problems.Count) problem(s)."
        exit 1
    }
    Write-Output 'RESULT: list check passed.'
    exit 0
}

# Runs git without letting a native stderr line become a PowerShell error (Windows PowerShell 5.1).
function Invoke-Git([string[]]$GitArgs) {
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = & git @GitArgs 2>&1
        return [pscustomobject]@{ Code = $LASTEXITCODE; Output = (@($output | ForEach-Object { "$_" }) -join "`n") }
    } finally {
        $ErrorActionPreference = $previous
    }
}

# Returns the text value of a field, or '' when the field is missing, is not text or differs in letter case.
function Get-Text($Object, [string]$Field) {
    if ($Object -isnot [pscustomobject]) { return '' }
    foreach ($property in $Object.PSObject.Properties) {
        if ($property.Name -ceq $Field -and $property.Value -is [string]) { return $property.Value.Trim() }
    }
    return ''
}

# Checks one plugin in a fresh copy of its repository, downloaded without credentials, as a stranger would get it.
function Test-Plugin([string]$Name, [string]$Url, [string]$Path, [string]$Sha) {
    $copy = Join-Path ([System.IO.Path]::GetTempPath()) ('list-check-' + [guid]::NewGuid().ToString('N'))
    try {
        $clone = Invoke-Git @('-c', 'credential.helper=', 'clone', '--quiet', '--bare', $Url, $copy)
        if ($clone.Code -ne 0) { $problems.Add("${Name}: cannot download $Url - $($clone.Output)"); return }
        if ((Invoke-Git @("--git-dir=$copy", 'cat-file', '-e', "$Sha^{commit}")).Code -ne 0) {
            $problems.Add("${Name}: commit $Sha does not exist in $Url"); return
        }
        if ((Invoke-Git @("--git-dir=$copy", 'merge-base', '--is-ancestor', $Sha, 'HEAD')).Code -ne 0) {
            $problems.Add("${Name}: commit $Sha is not part of the merged history of $Url"); return
        }
        $manifestFile = "$Path/.claude-plugin/plugin.json"
        $manifest = Invoke-Git @("--git-dir=$copy", 'show', "${Sha}:$manifestFile")
        if ($manifest.Code -ne 0) { $problems.Add("${Name}: commit $Sha has no $manifestFile"); return }
        try { $plugin = $manifest.Output | ConvertFrom-Json } catch {
            $problems.Add("${Name}: $manifestFile in commit $Sha is not valid JSON"); return
        }
        $pluginName = Get-Text $plugin 'name'
        if ($pluginName -cne $Name) { $problems.Add("${Name}: $manifestFile in commit $Sha has the name '$pluginName'") }
        $skills = Invoke-Git @("--git-dir=$copy", 'ls-tree', '-r', '--name-only', $Sha, '--', "$Path/skills/")
        if ($skills.Code -ne 0 -or $skills.Output -cnotmatch '(?m)/SKILL\.md$') {
            $problems.Add("${Name}: commit $Sha has no SKILL.md in $Path/skills/")
        }
    } finally {
        if (Test-Path -LiteralPath $copy) { Remove-Item -Recurse -Force -LiteralPath $copy -ErrorAction SilentlyContinue }
    }
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { $problems.Add('Git was not found on PATH'); Complete-Check }
if (-not (Test-Path -LiteralPath $listPath -PathType Leaf)) { $problems.Add("missing file: $listFile"); Complete-Check }
try { $list = Get-Content -LiteralPath $listPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch {
    $problems.Add("$listFile is not valid JSON: $($_.Exception.Message)"); Complete-Check
}
if ($list -isnot [pscustomobject]) { $problems.Add("$listFile must hold one JSON object"); Complete-Check }

# Installations are recorded under this name, so it never changes.
if ((Get-Text $list 'name') -cne 'ai-in-practice') { $problems.Add("${listFile}: name must be 'ai-in-practice'") }
if (-not (Get-Text $list.owner 'name')) { $problems.Add("${listFile}: owner.name is missing") }
if ($list.plugins -isnot [array] -or $list.plugins.Count -eq 0) {
    $problems.Add("${listFile}: plugins must be an array with at least one plugin"); Complete-Check
}

$env:GIT_TERMINAL_PROMPT = '0'
$names = New-Object System.Collections.Generic.List[string]
$position = 0
foreach ($entry in $list.plugins) {
    $position++
    $before = $problems.Count
    $name = Get-Text $entry 'name'
    $label = if ($name) { $name } else { "plugin number $position" }
    $url = Get-Text $entry.source 'url'
    $path = Get-Text $entry.source 'path'
    $sha = Get-Text $entry.source 'sha'

    if ($name -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
        $problems.Add("${label}: name must be lowercase letters and digits joined by single hyphens")
    }
    if ($names.Contains($name)) { $problems.Add("${label}: the name is listed more than once") }
    $names.Add($name)
    if (-not (Get-Text $entry 'description')) { $problems.Add("${label}: description is missing") }
    if ((Get-Text $entry.source 'source') -cne 'git-subdir') { $problems.Add("${label}: source.source must be 'git-subdir'") }
    if ($url -cnotmatch '^https://github\.com/ai-in-practice-linkedin-project/[A-Za-z0-9._-]+\.git$') {
        $problems.Add("${label}: source.url must be https://github.com/ai-in-practice-linkedin-project/<project>.git")
    }
    if ($path -cne 'plugin') { $problems.Add("${label}: source.path must be 'plugin'") }
    if ($sha -cnotmatch '^[0-9a-f]{40}$') { $problems.Add("${label}: source.sha must be a full 40-character commit") }

    if ($problems.Count -eq $before) {
        Test-Plugin $name $url $path $sha
        if ($problems.Count -eq $before) { Write-Output "[OK] ${name}: commit $sha exists, is merged and contains the plugin." }
    }
}
Complete-Check
