[CmdletBinding()]
param(
    [string]$FeedPath = (Join-Path $PSScriptRoot 'mock-status.json'),
    [string]$StatePath = (Join-Path $PSScriptRoot 'mock-state.json'),
    [string]$HistoryPath = (Join-Path $PSScriptRoot 'mock-history.csv')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $FeedPath -PathType Leaf)) { throw "Status feed not found: $FeedPath" }
try { $feed = Get-Content -LiteralPath $FeedPath -Raw | ConvertFrom-Json } catch { throw "Could not read status feed JSON: $($_.Exception.Message)" }
$currentStatus = ([string]$feed.status).Trim()
$caseId = ([string]$feed.caseId).Trim()
if ($currentStatus -notin @('Pending','Action required','Approved')) { throw "Unsupported feed status '$currentStatus'." }
if ([string]::IsNullOrWhiteSpace($caseId)) { throw 'Feed must contain a caseId.' }

$previousStatus = $null
if (Test-Path -LiteralPath $StatePath -PathType Leaf) {
    try { $previousState = Get-Content -LiteralPath $StatePath -Raw | ConvertFrom-Json } catch { throw "Could not read state JSON: $($_.Exception.Message)" }
    if ($previousState.status) { $previousStatus = [string]$previousState.status }
    elseif ($previousState.NewStatus) { $previousStatus = [string]$previousState.NewStatus }
}

if ($currentStatus -eq $previousStatus) {
    Write-Host "No change. $caseId remains '$currentStatus'." -ForegroundColor DarkGray
    exit 0
}

$entry = [PSCustomObject]@{
    CheckedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')
    CaseId = $caseId
    PreviousStatus = if ($previousStatus) { $previousStatus } else { '(first check)' }
    NewStatus = $currentStatus
}
$parent = Split-Path -Parent $HistoryPath
if ($parent) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
if (Test-Path -LiteralPath $HistoryPath) { $entry | Export-Csv -LiteralPath $HistoryPath -Append } else { $entry | Export-Csv -LiteralPath $HistoryPath }
[PSCustomObject]@{ caseId=$caseId; status=$currentStatus; updatedAt=(Get-Date).ToString('o') } |
    ConvertTo-Json | Set-Content -LiteralPath $StatePath -Encoding UTF8

Write-Host "STATUS CHANGE: $($entry.PreviousStatus) -> $currentStatus" -ForegroundColor Green
Write-Host "Recorded in: $HistoryPath"
