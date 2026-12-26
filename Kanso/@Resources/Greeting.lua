function Update()
    local hour = tonumber(os.date("%H"))
    local message
    if hour < 5 then message = "Good night"
    elseif hour < 12 then message = "Good morning"
    elseif hour < 18 then message = "Good afternoon"
    else message = "Good evening" end
    local name = SKIN:GetVariable("UserName", "")
    return name ~= "" and (message .. ", " .. name) or message
end
