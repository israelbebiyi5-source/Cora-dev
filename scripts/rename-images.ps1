$root = 'd:\Compressed\SnapFolio\assets\img\services'
Get-ChildItem -Path $root -Recurse -File | ForEach-Object {
  $dir = $_.DirectoryName
  $name = $_.Name
  $norm = $name.Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}',''
  $new = $norm -replace '[^A-Za-z0-9._-]+','-'
  $new = $new.Trim('-')
  $new = $new.ToLower()
  $dest = Join-Path $dir $new
  if ($dest -ne $_.FullName) {
    if (Test-Path $dest) {
      $base = [IO.Path]::GetFileNameWithoutExtension($new)
      $ext = $_.Extension
      $i = 1
      while (Test-Path (Join-Path $dir ($base + "-$i" + $ext))) { $i++ }
      $new = $base + "-$i" + $ext
      $dest = Join-Path $dir $new
    }
    Rename-Item -LiteralPath $_.FullName -NewName $new -Force
    Write-Host "Renamed '$name' -> '$new'"
  }
}
