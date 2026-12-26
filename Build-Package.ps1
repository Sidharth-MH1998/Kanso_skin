param([string]$OutputDirectory = (Join-Path $PSScriptRoot 'dist'))

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$version = '1.0.0'
$skinRoot = Join-Path $PSScriptRoot 'Kanso'
$widgets = @('Greeting','System','Media','Launcher','Power')
$resources = @(
    'Battery.lua','Greeting.lua','NowPlaying.lua','NowPlaying.ps1',
    'Power.ps1','Sensors.lua','Theme.lua',
    'Icons/ChatGPT.png','Icons/Chrome.png','Icons/Telegram.png',
    'Icons/Terminal.png','Icons/VSCode.png','Icons/WhatsApp.png'
)
$entries = @($widgets | ForEach-Object { "$_/$_.ini" })
$entries += @($resources | ForEach-Object { "@Resources/$_" })
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$destination = Join-Path $OutputDirectory "Kanso_$version.rmskin"
$temporary = Join-Path $OutputDirectory ([Guid]::NewGuid().ToString() + '.tmp')
try {
    $package = [IO.Compression.ZipFile]::Open($temporary,'Create')
    try {
        $manifest = $package.CreateEntry('RMSKIN.ini')
        $writer = [IO.StreamWriter]::new($manifest.Open(),[Text.Encoding]::Unicode)
        try {
            $writer.WriteLine(@"
[rmskin]
Name=Kanso
Author=Kanso contributors
Version=$version
MinimumRainmeter=4.5.28
MinimumWindows=10.0
LoadType=Skin
Load=Kanso\Greeting\Greeting.ini
"@)
        } finally { $writer.Dispose() }

        foreach ($entry in $entries) {
            $file = Join-Path $skinRoot $entry
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($package,$file,"Skins/Kanso/$entry")
        }
    } finally { $package.Dispose() }

    $stream = [IO.File]::Open($temporary,'Append')
    $footer = [IO.BinaryWriter]::new($stream)
    try {
        $footer.Write([long]$stream.Length)
        $footer.Write([byte]0)
        $footer.Write([Text.Encoding]::ASCII.GetBytes("RMSKIN" + [char]0))
    } finally { $footer.Dispose() }

    Move-Item -LiteralPath $temporary -Destination $destination -Force
    Get-Item -LiteralPath $destination
} finally {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
}
