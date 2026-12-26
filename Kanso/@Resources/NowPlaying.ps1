$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
function Clean-MediaField($value) {
    return ([string]$value -replace '[\r\n|]', ' ' ).Trim()
}
function Get-MediaSource([string]$appId) {
    if (!$appId) { return '' }
    if ($appId -match 'spotify') { return 'Spotify' }
    if ($appId -match 'youtube.?music|music\.youtube') { return 'YouTube Music' }
    if ($appId -match 'youtube') { return 'YouTube' }
    if ($appId -match '_crx_|\.pwa|!App') {
        $app = Get-StartApps | Where-Object { $_.AppID -eq $appId } | Select-Object -First 1
        if ($app.Name) { return Clean-MediaField $app.Name }
    }
    switch -Regex ($appId) {
        'chrome' { return 'Chrome' }
        'msedge|microsoftedge' { return 'Edge' }
        'firefox' { return 'Firefox' }
        'vlc' { return 'VLC' }
        'zune|microsoft.media.player' { return 'Media Player' }
        'foobar' { return 'foobar2000' }
        'applemusic|apple.music' { return 'Apple Music' }
    }
    $app = Get-StartApps | Where-Object { $_.AppID -eq $appId } | Select-Object -First 1
    if ($app.Name) { return Clean-MediaField $app.Name }
    return Clean-MediaField ([IO.Path]::GetFileNameWithoutExtension($appId))
}
try {
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $managerType = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager,Windows.Media.Control,ContentType=WindowsRuntime]
    $mediaType = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties,Windows.Media.Control,ContentType=WindowsRuntime]
    $streamType = [Windows.Storage.Streams.IRandomAccessStreamWithContentType,Windows.Storage.Streams,ContentType=WindowsRuntime]
    $asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.IsGenericMethodDefinition -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
    } | Select-Object -First 1
    function Wait-MediaOperation($operation,[type]$resultType) {
        $task = $asTask.MakeGenericMethod($resultType).Invoke($null,@($operation))
        if (!$task.Wait(4000)) { throw 'Media request timed out' }
        return $task.Result
    }
    $manager = Wait-MediaOperation ($managerType::RequestAsync()) $managerType
    $session = $manager.GetCurrentSession()
    if (!$session) { [Console]::WriteLine('Idle|Nothing playing|||0|'); exit }
    $status = [string]$session.GetPlaybackInfo().PlaybackStatus
    $source = Get-MediaSource $session.SourceAppUserModelId
    $media = Wait-MediaOperation ($session.TryGetMediaPropertiesAsync()) $mediaType
    $title = Clean-MediaField $media.Title
    $artist = Clean-MediaField $media.Artist
    $album = Clean-MediaField $media.AlbumTitle
    if (!$title) { $title = 'Untitled track' }
    $imagePath = Join-Path $PSScriptRoot 'NowPlaying.png'
    $keyPath = Join-Path $PSScriptRoot 'NowPlaying.key'
    $hasArt = '0'
    if ($media.Thumbnail) {
        try {
            $key = "$title|$artist|$album|$($session.SourceAppUserModelId)"
            if ((Test-Path -LiteralPath $imagePath) -and (Test-Path -LiteralPath $keyPath) -and ((Get-Content -LiteralPath $keyPath -Raw).Trim() -eq $key)) {
                $hasArt = '1'
            } else {
                $stream = Wait-MediaOperation ($media.Thumbnail.OpenReadAsync()) $streamType
                $method = [System.IO.WindowsRuntimeStreamExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsStream' -and $_.GetParameters().Count -eq 1 } | Select-Object -First 1
                $netStream=$method.Invoke($null,@($stream))
                Add-Type -AssemblyName System.Drawing
                $bitmap = [Drawing.Image]::FromStream($netStream)
                $temp = Join-Path $PSScriptRoot 'NowPlaying.next.png'
                try {
                    $bitmap.Save($temp,[Drawing.Imaging.ImageFormat]::Png)
                    Move-Item -LiteralPath $temp -Destination $imagePath -Force
                    [IO.File]::WriteAllText($keyPath,$key)
                    $hasArt = '1'
                } finally {
                    $bitmap.Dispose()
                    $netStream.Dispose()
                }
            }
        } catch { $hasArt = '0' }
    }
    [Console]::WriteLine("$status|$title|$artist|$album|$hasArt|$source")
} catch {
    [Console]::WriteLine('Idle|Nothing playing|||0|')
}




