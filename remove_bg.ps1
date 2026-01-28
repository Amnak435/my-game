Add-Type -AssemblyName System.Drawing

function Remove-WhiteBackground {
    param(
        [string]$InputPath,
        [string]$OutputPath
    )
    
    $img = [System.Drawing.Image]::FromFile($InputPath)
    $bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    
    # Ensure transparency is preserved
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
    
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            $p = $bmp.GetPixel($x, $y)
            # Threshold for white background (can adjust if needed)
            if ($p.R -gt 230 -and $p.G -gt 230 -and $p.B -gt 230) {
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
Remove-WhiteBackground -InputPath "$basePath\usman.png" -OutputPath "$basePath\usman_transparent.png"
Remove-WhiteBackground -InputPath "$basePath\ismaeel.jpg" -OutputPath "$basePath\ismaeel_transparent.png"
