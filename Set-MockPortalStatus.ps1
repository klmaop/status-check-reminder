[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('Pending','Action required','Approved')]
    [string]$Status,
    [string]$FeedPath = (Join-Path $PSScriptRoot 'mock-status.json')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$caseId = 'DEMO-001'
if (Test-Path -LiteralPath $FeedPath -PathType Leaf) {
    $existing = Get-Content -LiteralPath $FeedPath -Raw | ConvertFrom-Json
    if ($existing.caseId) { $caseId = [string]$existing.caseId }
}
[PSCustomObject]@{ caseId=$caseId; status=$Status; updatedAt=(Get-Date).ToString('o') } |
    ConvertTo-Json | Set-Content -LiteralPath $FeedPath -Encoding UTF8
Write-Host "Mock status feed updated: $caseId -> $Status" -ForegroundColor Cyan
