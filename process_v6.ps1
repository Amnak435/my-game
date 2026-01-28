Add-Type -AssemblyName System.Drawing

function Process-Sprite-Ultra-Clean {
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
    
    # Aggressive removal of checkered grey and near-white
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            $p = $bmp.GetPixel($x, $y)
            $isWhite = ($p.R -gt 210 -and $p.G -gt 210 -and $p.B -gt 210)
            $isGrey = ([Math]::Abs($p.R - $p.G) -lt 8 -and [Math]::Abs($p.G - $p.B) -lt 8 -and $p.R -gt 100 -and $p.R -lt 210)
            
            if ($isWhite -or $isGrey) {
                $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
            }
        }
    }
    
    # Crop to content with high alpha threshold to avoid floating pixels
    $minX = $bmp.Width; $maxX = 0; $minY = $bmp.Height; $maxY = 0; $found = $false
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            if ($bmp.GetPixel($x, $y).A -gt 100) {
                # High threshold to ignore semi-transparent ghosts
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
Process-Sprite-Ultra-Clean -InputPath "$basePath\ismaeel.jpg" -OutputPath "$basePath\ismaeel_v6.png"
Process-Sprite-Ultra-Clean -InputPath "$basePath\usman.png" -OutputPath "$basePath\usman_v6.png"
