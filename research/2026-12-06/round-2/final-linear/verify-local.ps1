param([string]$DownloadDirectory)
$ErrorActionPreference = 'Stop'
$m = Get-Content -Raw -LiteralPath "$PSScriptRoot/golomb-final-manifest.json" | ConvertFrom-Json
$log = Get-Content -Raw -LiteralPath "$PSScriptRoot/golomb-final-independent-audit.log"
if ($log -notmatch '(?m)^FULL_WINDOW_AUDIT_OK\r?$' -or
    $log -notmatch '(?m)^unpruned 553270671 input shapes 7066870 placements 32278224 .* missing 0 contiguous_through 63\r?$') {
    throw 'Full audit acceptance missing'
}
if (($m.new_spans.span -join ',') -ne ((47..63) -join ',') -or
    $m.lean_placements -ne 1366 -or $m.prior_total_placements -ne 798288 -or
    ($m.new_spans.placements | Measure-Object -Sum).Sum + $m.prior_total_placements -ne 32279590 -or
    $m.all_placements -ne 32279590) { throw 'Incorrect span coverage or totals' }
if ($DownloadDirectory) {
    $sums = Get-Content -LiteralPath "$PSScriptRoot/finalize-full.log"
    foreach ($range in @(@(47,52),@(53,55),@(56,58),@(59,61),@(62,63))) {
        $filename = "golomb-final-$($range[0])-$($range[1]).tar"
        $src = Join-Path $DownloadDirectory $filename
        if (!(Test-Path -LiteralPath $src -PathType Leaf)) { continue }
        $wanted = @($m.new_spans | Where-Object { $_.span -ge $range[0] -and $_.span -le $range[1] } | ForEach-Object file)
        if (@($wanted | Where-Object { !(Test-Path -LiteralPath "$PSScriptRoot/certificates/$_" -PathType Leaf) }).Count -eq 0) { continue }
        $line = @($sums | Where-Object { $_ -match "^[a-f0-9]{64}  final-bundles/$([regex]::Escape($filename))$" })
        if ($line.Count -ne 1 -or (Get-FileHash -LiteralPath $src).Hash -ne $line[0].Substring(0,64)) { throw "Bundle hash mismatch: $filename" }
        $listing = @(& tar -tvf $src)
        if ($LASTEXITCODE -ne 0 -or $listing.Count -ne $wanted.Count -or
            @($listing | Where-Object { $_ -notmatch '^-.* (golomb-span-[0-9]{2}\.tar\.gz)$' -or $Matches[1] -notin $wanted }).Count) {
            throw "Unexpected tar members: $filename"
        }
        & tar -xf $src -C "$PSScriptRoot/certificates"
        if ($LASTEXITCODE -ne 0) { throw "Extraction failed: $filename" }
    }
}
$missing = @()
foreach ($row in $m.new_spans) {
    if ($row.file -cne "golomb-span-$($row.span).tar.gz") { throw 'Unexpected manifest file name' }
    $path = "$PSScriptRoot/certificates/$($row.file)"
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { $missing += $row.span; continue }
    if ((Get-Item -LiteralPath $path).Length -ne $row.bytes -or (Get-FileHash -LiteralPath $path).Hash -ne $row.sha256) {
        throw "Certificate file mismatch: $($row.file)"
    }
}
if ($missing.Count) { throw "Missing spans: $($missing -join ', ')" }
'Certificate SHA-256 verified: 17 / 17.'
