Add-Type -AssemblyName System.Drawing

function Process-Sprite {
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
    
    # 1. Remove background pixels
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            $p = $bmp.GetPixel($x, $y)
            $isWhite = ($p.R -gt 220 -and $p.G -gt 220 -and $p.B -gt 220)
            $isGrey = ($p.R -gt 150 -and $p.R -lt 210 -and [Math]::Abs($p.R - $p.G) -lt 5) # Checkered grey
            if ($isWhite -or $isGrey) {
                $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
            }
        }
    }
    
    # 2. Find bounding box of character
    $minX = $bmp.Width; $maxX = 0; $minY = $bmp.Height; $maxY = 0;
    $found = $false
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            if ($bmp.GetPixel($x, $y).A -gt 0) {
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
Process-Sprite -InputPath "$basePath\ismaeel.jpg" -OutputPath "$basePath\ismaeel_final.png"
Process-Sprite -InputPath "$basePath\usman.png" -OutputPath "$basePath\usman_final.png"
