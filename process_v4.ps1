Add-Type -AssemblyName System.Drawing

function Process-Sprite-V4 {
    param(
        [string]$InputPath,
        [string]$OutputPath,
        [bool]$AggressiveGrey = $false
    )
    
    if (!(Test-Path $InputPath)) { return }
    
    $img = [System.Drawing.Image]::FromFile($InputPath)
    $bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
    
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            $p = $bmp.GetPixel($x, $y)
            
            # White detection
            $isWhite = ($p.R -gt 220 -and $p.G -gt 220 -and $p.B -gt 220)
            
            # Grey grid detection (clusters found: 105, 178)
            $isGrey1 = ($p.R -gt 90 -and $p.R -lt 120 -and [Math]::Abs($p.R - $p.G) -lt 10 -and [Math]::Abs($p.G - $p.B) -lt 10)
            $isGrey2 = ($p.R -gt 160 -and $p.R -lt 195 -and [Math]::Abs($p.R - $p.G) -lt 10 -and [Math]::Abs($p.G - $p.B) -lt 10)
            
            if ($isWhite -or $isGrey1 -or $isGrey2) {
                $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
            }
        }
    }
    
    # Simple denoise: remove isolated pixels (optional but helpful)
    # Actually, just crop
    
    $minX = $bmp.Width; $maxX = 0; $minY = $bmp.Height; $maxY = 0; $found = $false
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            if ($bmp.GetPixel($x, $y).A -gt 50) {
                # Higher threshold for crop to ignore noise
                if ($x -lt $minX) { $minX = $x }
                if ($x -gt $maxX) { $maxX = $x }
                if ($y -lt $minY) { $minY = $y }
                if ($y -gt $maxY) { $maxY = $y }
                $found = $true
            }
        }
    }
    
    if ($found) {
        $width = $maxX - $minX + 1
        $height = $maxY - $minY + 1
        $crop = New-Object System.Drawing.Bitmap($width, $height)
        $cg = [System.Drawing.Graphics]::FromImage($crop)
        $cg.DrawImage($bmp, (New-Object System.Drawing.Rectangle(0, 0, $width, $height)), $minX, $minY, $width, $height, [System.Drawing.GraphicsUnit]::Pixel)
        $crop.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
        $crop.Dispose()
        $cg.Dispose()
    }
    
    $img.Dispose()
    $bmp.Dispose()
    $g.Dispose()
}

$basePath = "C:\Users\user\Downloads\FireBoy-and-WaterGirl-main\FireBoy-and-WaterGirl-main\assets\images"
# Run Ismaeel aggressively
Process-Sprite-V4 -InputPath "$basePath\ismaeel_transparent.png" -OutputPath "$basePath\ismaeel_v4.png" -AggressiveGrey $true
# Run Usman
Process-Sprite-V4 -InputPath "$basePath\usman_transparent.png" -OutputPath "$basePath\usman_v4.png"
