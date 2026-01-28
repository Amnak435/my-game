Add-Type -AssemblyName System.Drawing

function Process-Sprite-Advanced {
    param(
        [string]$InputPath,
        [string]$OutputPath,
        [int]$WhiteThreshold = 210,
        [int]$GreyThresholdMin = 140,
        [int]$GreyThresholdMax = 220
    )
    
    if (!(Test-Path $InputPath)) { return }
    
    $img = [System.Drawing.Image]::FromFile($InputPath)
    $bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
    
    # 1. Aggressive background removal
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            $p = $bmp.GetPixel($x, $y)
            
            # White-ish background
            $isWhite = ($p.R -gt $WhiteThreshold -and $p.G -gt $WhiteThreshold -and $p.B -gt $WhiteThreshold)
            
            # Checkered grey squares (more aggressive range)
            $isGrey = ($p.R -gt $GreyThresholdMin -and $p.R -lt $GreyThresholdMax -and [Math]::Abs($p.R - $p.G) -lt 8 -and [Math]::Abs($p.G - $p.B) -lt 8)
            
            if ($isWhite -or $isGrey) {
                $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
            }
        }
    }
    
    # 2. Find bounding box
    $minX = $bmp.Width; $maxX = 0; $minY = $bmp.Height; $maxY = 0;
    $found = $false
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            if ($bmp.GetPixel($x, $y).A -gt 5) {
                # Filter out very transparent edge noise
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
Process-Sprite-Advanced -InputPath "$basePath\ismaeel.jpg" -OutputPath "$basePath\ismaeel_final_v2.png" -WhiteThreshold 200 -GreyThresholdMin 130 -GreyThresholdMax 240
Process-Sprite-Advanced -InputPath "$basePath\usman.png" -OutputPath "$basePath\usman_final_v2.png" -WhiteThreshold 220 -GreyThresholdMin 180 -GreyThresholdMax 220
