$script = @'
$raw = netsh wlan show networks mode=bssid
$keywords = 'iPhone','Android','Galaxy','Pixel','Hotspot','Mobile','Phone','OnePlus','Xiaomi','Redmi'
$records = @()
$currentSsid = '(Hidden)'
$currentAuth = ''
$currentEnc = ''
$currentBssid = ''
$currentSignal = $null
$currentRadio = ''
$currentChannel = $null

function Add-Record {
    if ([string]::IsNullOrWhiteSpace($script:currentBssid)) { return }
    $matched = @($script:keywords | Where-Object { $script:currentSsid -match [regex]::Escape($_) })
    $script:records += [PSCustomObject]@{
        Timestamp       = (Get-Date).ToString('o')
        SSID            = $script:currentSsid
        BSSID           = $script:currentBssid
        Authentication  = $script:currentAuth
        Encryption      = $script:currentEnc
        SignalPct       = $script:currentSignal
        Channel         = $script:currentChannel
        RadioType       = $script:currentRadio
        KeywordHints    = $matched
    }
}

foreach ($line in $raw) {
    if ($line -match '^\s*SSID\s+\d+\s*:\s*(.*)$') {
        Add-Record
        $currentSsid = if ([string]::IsNullOrWhiteSpace($Matches[1])) { '(Hidden)' } else { $Matches[1].Trim() }
        $currentAuth = ''; $currentEnc = ''; $currentBssid = ''; $currentSignal = $null; $currentRadio = ''; $currentChannel = $null
    }
    elseif ($line -match '^\s*Network type\s*:') { continue }
    elseif ($line -match '^\s*Authentication\s*:\s*(.*)$') { $currentAuth = $Matches[1].Trim() }
    elseif ($line -match '^\s*Encryption\s*:\s*(.*)$') { $currentEnc = $Matches[1].Trim() }
    elseif ($line -match '^\s*BSSID\s+\d+\s*:\s*(.*)$') {
        Add-Record
        $currentBssid = $Matches[1].Trim()
        $currentSignal = $null; $currentRadio = ''; $currentChannel = $null
    }
    elseif ($line -match '^\s*Signal\s*:\s*(\d+)%') { $currentSignal = [int]$Matches[1] }
    elseif ($line -match '^\s*Radio type\s*:\s*(.*)$') { $currentRadio = $Matches[1].Trim() }
    elseif ($line -match '^\s*Channel\s*:\s*(\d+)') { $currentChannel = [int]$Matches[1] }
}
Add-Record

$signals = @($records | Where-Object { $null -ne $_.SignalPct } | Select-Object -ExpandProperty SignalPct)
$avgSignal = if ($signals.Count -gt 0) { [math]::Round(($signals | Measure-Object -Average).Average, 1) } else { $null }
$peakSignal = if ($signals.Count -gt 0) { ($signals | Measure-Object -Maximum).Maximum } else { $null }

$channels = @($records | Where-Object { $null -ne $_.Channel } | Group-Object Channel | Sort-Object Name | ForEach-Object {
    [PSCustomObject]@{ Channel = [int]$_.Name; BSSIDCount = $_.Count }
})

$summary = [PSCustomObject]@{
    GeneratedAt     = (Get-Date).ToString('o')
    TotalSSIDs      = @($records | Select-Object -ExpandProperty SSID -Unique).Count
    TotalBSSIDs     = $records.Count
    AvgSignalPct    = $avgSignal
    PeakSignalPct   = $peakSignal
    KeywordHintRows = @($records | Where-Object { $_.KeywordHints.Count -gt 0 }).Count
    Channels        = $channels
    Records         = $records
}

$outPath = Join-Path ([Environment]::GetFolderPath('Desktop')) 'wlan_stats.json'
$summary | ConvertTo-Json -Depth 5 | Out-File -FilePath $outPath -Encoding UTF8
Write-Output "Saved $outPath ($($records.Count) BSSID records)"
'@

$target = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'wlan_stats.ps1'
Set-Content -Path $target -Value $script -Encoding UTF8
