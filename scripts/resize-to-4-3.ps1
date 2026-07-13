Add-Type -AssemblyName System.Drawing
$root = 'd:\Compressed\SnapFolio\assets\img\services'
$maxWidth = 1200
Get-ChildItem -Path $root -Recurse -File | ForEach-Object {
  $file = $_.FullName
  try {
    $img = [System.Drawing.Image]::FromFile($file)
  } catch {
    Write-Host "Skip $file: cannot open"
    return
  }
  $w = $img.Width; $h = $img.Height
  if ($w -eq 0 -or $h -eq 0) { $img.Dispose(); return }
  $targetAspect = 4.0/3.0
  $currentAspect = $w / $h
  if ($currentAspect -gt $targetAspect) {
    $newW = [int]([math]::Round($h * $targetAspect))
    $x = [int]([math]::Round(($w - $newW)/2))
    $y = 0
    $srcX = $x; $srcY = $y; $srcW = $newW; $srcH = $h
  } else {
    $newH = [int]([math]::Round($w / $targetAspect))
    $x = 0
    $y = [int]([math]::Round(($h - $newH)/2))
    $srcX = $x; $srcY = $y; $srcW = $w; $srcH = $newH
  }
  $bmp = New-Object System.Drawing.Bitmap $srcW, $srcH
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.DrawImage($img, 0,0, $srcW, $srcH, $srcX, $srcY, $srcW, $srcH, [System.Drawing.GraphicsUnit]::Pixel)
  $g.Dispose()
  $img.Dispose()

  if ($bmp.Width -gt $maxWidth) {
    $finalW = $maxWidth
    $finalH = [int]([math]::Round($bmp.Height * $finalW / $bmp.Width))
    $resized = New-Object System.Drawing.Bitmap $finalW, $finalH
    $g2 = [System.Drawing.Graphics]::FromImage($resized)
    $g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g2.DrawImage($bmp, 0,0, $finalW, $finalH)
    $g2.Dispose()
    $bmp.Dispose()
    $out = $resized
  } else {
    $out = $bmp
  }

  $ext = $_.Extension.ToLower()
  try {
    if ($ext -in @('.jpg','.jpeg')) {
      $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
      $encParams = New-Object System.Drawing.Imaging.EncoderParameters 1
      $encParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality, 85)
      $out.Save($file, $codec, $encParams)
    } elseif ($ext -eq '.png') {
      $out.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    } else {
      $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
      $encParams = New-Object System.Drawing.Imaging.EncoderParameters 1
      $encParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality, 85)
      $out.Save($file, $codec, $encParams)
    }
    Write-Host "Processed: $file -> ${($out.Width)}x${($out.Height)}"
  } catch {
    Write-Host "Failed to save $file: $_"
  }
  $out.Dispose()
}
