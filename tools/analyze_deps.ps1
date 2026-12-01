param()
$lib = "<repo>\focustrail_flutter\lib"
$files = Get-ChildItem -Recurse -File $lib -Filter *.dart
$deps = @{}
foreach ($f in $files) {
    $rel = $f.FullName.Substring($lib.Length + 1) -replace '\\', '/'
    $srcLayer = $rel.Split('/')[0]
    if ($rel -like 'features/*') { $srcLayer = 'features/' + $rel.Split('/')[1] }
    if ($rel -like 'shared/*') { $srcLayer = 'shared' }
    $lines = Get-Content $f.FullName
    foreach ($line in $lines) {
        if ($line -match "^\s*import\s+'([^']+)'") {
            $imp = $Matches[1]
            if ($imp -like 'package:focustrail_flutter/*') {
                $target = $imp -replace 'package:focustrail_flutter/', ''
            } elseif ($imp -like 'dart:*' -or $imp -like 'package:*') { continue }
            else {
                # resolve relative
                $base = $rel -replace '/[^/]+$', ''
                $cur = $base
                $parts = $imp -split '/'
                foreach ($p in $parts) {
                    if ($p -eq '.') { continue }
                    elseif ($p -eq '..') { if ($cur -match '/') { $cur = $cur -replace '/[^/]+$', '' } else { $cur = '' } }
                    else { if ($cur) { $cur = "$cur/$p" } else { $cur = $p } }
                }
                $target = $cur
            }
            if ($target -notlike '*.dart') { $target = "$target.dart" }
            $tgtLayer = $target.Split('/')[0]
            if ($target -like 'features/*') { $tgtLayer = 'features/' + $target.Split('/')[1] }
            if ($target -like 'shared/*') { $tgtLayer = 'shared' }
            if ($srcLayer -ne $tgtLayer) {
                $key = "$srcLayer -> $tgtLayer"
                if (-not $deps.ContainsKey($key)) { $deps[$key] = 0 }
                $deps[$key]++
            }
        }
    }
}
$deps.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Key): $($_.Value)" }
