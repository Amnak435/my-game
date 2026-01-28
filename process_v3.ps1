Add-Type -AssemblyName System.Drawing

function Process-Sprite-Final {
    param(
        [string]$InputPath,
        [string]$OutputPath
    )
    
    if (!(Test-Path $InputPath)) { return }
    
    $img = [System.Drawing.Image]::FromFile($InputPath)
    $bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
    
    # 1. Aggressive background removal based on identified checkered colors
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            $p = $bmp.GetPixel($x, $y)
            
            # Match grey ranges found in ismaeel_transparent.png
            $isDarkGrey = ($p.R -gt 90 -and $p.R -lt 120 -and [Math]::Abs($p.R - $p.G) -lt 5 -and [Math]::Abs($p.G - $p.B) -lt 5)
            $isLightGrey = ($p.R -gt 160 -and $p.R -lt 195 -and [Math]::Abs($p.R - $p.G) -lt 5 -and [Math]::Abs($p.G - $p.B) -lt 5)
            $isWhite = ($p.R -gt 230 -and $p.G -gt 230 -and $p.B -gt 230)
            
            if ($isDarkGrey -or $isLightGrey -or $isWhite) {
                $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
            }
        }
    }
    
    # 2. Crop to content
    $minX = $bmp.Width; $maxX = 0; $minY = $bmp.Height; $maxY = 0; $found = $false
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            if ($bmp.GetPixel($x, $y).A -gt 10) {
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
Process-Sprite-Final -InputPath "$basePath\ismaeel_transparent.png" -OutputPath "$basePath\ismaeel_v3.png"
Process-Sprite-Final -InputPath "$basePath\usman_transparent.png" -OutputPath "$basePath\usman_v3.png"
