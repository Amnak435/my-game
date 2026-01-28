Add-Type -AssemblyName System.Drawing

function Remove-FakeTransparency {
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
    
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            $p = $bmp.GetPixel($x, $y)
            
            # Threshold for white background
            $isWhite = ($p.R -gt 200 -and $p.G -gt 200 -and $p.B -gt 200)
            
            # Threshold for checkered grey squares (often around 190-205)
            # We check if R, G, B are close to each other (grey) and in the right range
            $isGreyScale = ([Math]::Abs($p.R - $p.G) -lt 10 -and [Math]::Abs($p.G - $p.B) -lt 10)
            $isCheckeredGrey = ($isGreyScale -and $p.R -gt 150 -and $p.R -lt 220)

            if ($isWhite -or $isCheckeredGrey) {
                $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
            }
        }
    }
    
    $bmp.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $img.Dispose()
    $bmp.Dispose()
    $g.Dispose()
}

$basePath = "C:\Users\user\Downloads\FireBoy-and-WaterGirl-main\FireBoy-and-WaterGirl-main\assets\images"
Remove-FakeTransparency -InputPath "$basePath\ismaeel_transparent.png" -OutputPath "$basePath\ismaeel_clean.png"
Remove-FakeTransparency -InputPath "$basePath\usman_transparent.png" -OutputPath "$basePath\usman_clean.png"

# Also process original ones just in case
Remove-FakeTransparency -InputPath "$basePath\ismaeel.jpg" -OutputPath "$basePath\ismaeel_clean_v2.png"
Remove-FakeTransparency -InputPath "$basePath\usman.png" -OutputPath "$basePath\usman_clean_v2.png"
