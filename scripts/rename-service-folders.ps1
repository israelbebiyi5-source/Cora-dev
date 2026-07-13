$root = 'd:\Compressed\SnapFolio\assets\img\services'
Set-Location -Path $root
Get-ChildItem -Directory | ForEach-Object {
  $old = $_.Name
  $norm = $old.Normalize([Text.NormalizationForm]::FormD) -replace '\p{M}',''
  $new = $norm -replace '[^A-Za-z0-9._-]+','-'
  $new = $new.Trim('-').ToLower()
  if ($old -ne $new) {
    Rename-Item -LiteralPath (Join-Path $root $old) -NewName $new -Force
    Write-Host "Renamed folder '$old' -> '$new'"
  }
}
