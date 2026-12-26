function Update()
    local status = SKIN:GetMeasure("BatteryStatus"):GetValue()
    local ac = SKIN:GetMeasure("ACLine"):GetValue()
    local percent = SKIN:GetMeasure("BatteryPercent"):GetValue()
    if status == 0 then return "NO BATTERY" end
    if status == 1 then return "CHARGING" end
    if ac == 1 then
        if percent >= 99 then return "FULLY CHARGED" end
        return "PLUGGED IN"
    end
    if status == 2 then return "BATTERY CRITICAL" end
    if status == 3 then return "BATTERY LOW" end
    return "ON BATTERY"
end
