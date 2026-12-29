[CmdletBinding()]
param([string]$HistoryPath = (Join-Path $PSScriptRoot 'mock-history.csv'))
if (-not (Test-Path -LiteralPath $HistoryPath -PathType Leaf)) { Write-Host 'No status changes recorded yet.'; exit 0 }
Import-Csv -LiteralPath $HistoryPath | Format-Table CheckedAt, CaseId, PreviousStatus, NewStatus -AutoSize
