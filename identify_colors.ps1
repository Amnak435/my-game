Add-Type -AssemblyName System.Drawing

function Get-TopColors {
    param([string]$Path)
    if (!(Test-Path $Path)) { return }
    $img = [System.Drawing.Image]::FromFile($Path)
    $bmp = New-Object System.Drawing.Bitmap($img)
    $colors = @{}
    
    for ($x = 0; $x -lt $bmp.Width; $x += 10) {
        for ($y = 0; $y -lt $bmp.Height; $y += 10) {
            $p = $bmp.GetPixel($x, $y)
            $key = "$($p.R),$($p.G),$($p.B)"
            $colors[$key] += 1
        }
    }
    $colors.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 10
    $img.Dispose()
    $bmp.Dispose()
}

Get-TopColors -Path "C:\Users\user\Downloads\FireBoy-and-WaterGirl-main\FireBoy-and-WaterGirl-main\assets\images\ismaeel_transparent.png"
