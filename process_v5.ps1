Add-Type -AssemblyName System.Drawing

function Process-Sprite-Ultra {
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
            
            # Check for grey/vignette/shadow background
            # Most background pixels in the checkered grid have R, G, B within 10 of each other
            $isGrey = ([Math]::Abs($p.R - $p.G) -lt 15 -and [Math]::Abs($p.G - $p.B) -lt 15)
            
            # Remove anything that isn't clearly the character
            # The character has vibrant colors (red, blue) or dark saturation
            # Background is usually light grey or white
            $isLight = ($p.R -gt 80 -and $p.G -gt 80 -and $p.B -gt 80)
            
            if ($isGrey -and $isLight) {
                # Doubly check it's not the skin or jeans
                # Skin is usually warmer (R > G > B)
                $isSkin = ($p.R -gt ($p.G + 20) -and $p.G -gt $p.B)
                # Jeans are bluer
                $isJeans = ($p.B -gt ($p.R + 20))
                
                if (-not $isSkin -and -not $isJeans) {
                    $bmp.SetPixel($x, $y, [System.Drawing.Color]::Transparent)
                }
            }
        }
    }
    
    $bmp.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $img.Dispose()
    $bmp.Dispose()
    $g.Dispose()
}

$basePath = "C:\Users\user\Downloads\FireBoy-and-WaterGirl-main\FireBoy-and-WaterGirl-main\assets\images"
Process-Sprite-Ultra -InputPath "$basePath\ismaeel_v4.png" -OutputPath "$basePath\ismaeel_v5.png"
