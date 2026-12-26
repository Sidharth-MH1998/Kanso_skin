function Update()
    SKIN:Bang("!CommandMeasure", "SensorCommand", "Run")
    return 0
end

function Receive()
    local raw = SKIN:GetMeasure("SensorCommand"):GetStringValue()
    local usage = tonumber(string.match(raw, "^%s*(%d+)%s*$"))
    if usage and (usage < 0 or usage > 100) then usage = nil end
    SKIN:Bang("!SetVariable", "GpuUsage", usage or 0)
    SKIN:Bang("!SetOption", "GpuVal", "Text", usage and string.format("%.0f%%", usage) or "—")
    SKIN:Bang("!UpdateMeasure", "Gpu")
    SKIN:Bang("!UpdateMeter", "GpuVal")
    SKIN:Bang("!UpdateMeter", "GpuBar")
    SKIN:Bang("!Redraw")
end
