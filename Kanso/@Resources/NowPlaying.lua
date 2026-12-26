local previous = nil

function Update()
    SKIN:Bang("!CommandMeasure", "NowPlayingCommand", "Run")
    return 0
end

function Receive()
    local raw = SKIN:GetMeasure("NowPlayingCommand"):GetStringValue()
    local status, title, artist, album, art, source = string.match(raw, "^%s*([^|]*)|([^|]*)|([^|]*)|([^|]*)|([01])|([^\r\n]*)")
    if not status then return end
    if raw == previous then return end
    previous = raw
    local playing = status == "Playing"
    if playing then
        SKIN:Bang("!SetOption", "PlayPauseButton", "Shape3", "Rectangle 18,13,4,18,1 | Extend Glyph")
        SKIN:Bang("!SetOption", "PlayPauseButton", "Shape4", "Rectangle 27,13,4,18,1 | Extend Glyph")
        SKIN:Bang("!SetOption", "PlayPauseButton", "ToolTipText", "Pause")
    else
        SKIN:Bang("!SetOption", "PlayPauseButton", "Shape3", "Path Triangle | Extend Glyph")
        SKIN:Bang("!SetOption", "PlayPauseButton", "Shape4", "Rectangle 0,0,1,1 | Fill Color 0,0,0,0 | StrokeWidth 0")
        SKIN:Bang("!SetOption", "PlayPauseButton", "ToolTipText", "Play")
    end
    SKIN:Bang("!UpdateMeter", "PlayPauseButton")
    local hasArt = art == "1"
    if status == "Idle" then
        status = "READY TO PLAY"
    else
        status = string.upper(status)
        if source and source ~= "" then status = status .. "  /  " .. source end
    end
    SKIN:Bang("!SetOption", "PlaybackStatus", "Text", status)
    SKIN:Bang("!SetOption", "TrackTitle", "Text", title)
    SKIN:Bang("!SetOption", "TrackArtist", "Text", artist ~= "" and artist or " ")
    SKIN:Bang("!SetOption", "TrackAlbum", "Text", album ~= "" and album or " ")
    SKIN:Bang(hasArt and "!HideMeter" or "!ShowMeter", "ArtPlaceholder")
    if hasArt then
        SKIN:Bang("!SetOption", "AlbumArt", "ImageName", SKIN:GetVariable("SKINSPATH") .. "Kanso\\@Resources\\NowPlaying.png")
    end
    SKIN:Bang(hasArt and "!ShowMeter" or "!HideMeter", "AlbumArt")
    SKIN:Bang("!UpdateMeter", "PlaybackStatus")
    SKIN:Bang("!UpdateMeter", "TrackTitle")
    SKIN:Bang("!UpdateMeter", "TrackArtist")
    SKIN:Bang("!UpdateMeter", "TrackAlbum")
    SKIN:Bang("!UpdateMeter", "ArtPlaceholder")
    SKIN:Bang("!UpdateMeter", "AlbumArt")
    SKIN:Bang("!Redraw")
end




