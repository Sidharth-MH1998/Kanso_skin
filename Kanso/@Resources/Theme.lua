local paletteOrder = {"Vermilion", "Sakura", "Matcha", "Indigo", "Kintsugi"}
local palettes = {
    Vermilion = {
        Paper = {"247,243,235,250", "174,66,50", "205,198,185", "232,225,213"},
        Glass = {"24,29,34,92", "255,155,130"}
    },
    Sakura = {
        Paper = {"252,239,240,250", "164,69,100", "220,194,203", "240,218,225"},
        Glass = {"64,35,52,92", "255,177,204"}
    },
    Matcha = {
        Paper = {"239,244,232,250", "76,115,66", "194,208,183", "220,232,209"},
        Glass = {"31,52,37,92", "184,226,147"}
    },
    Indigo = {
        Paper = {"235,241,249,250", "55,85,145", "189,202,221", "215,226,244"},
        Glass = {"29,42,70,92", "161,190,255"}
    },
    Kintsugi = {
        Paper = {"250,243,225,250", "143,98,36", "222,205,172", "239,225,194"},
        Glass = {"58,45,29,92", "240,202,123"}
    }
}

function Update()
    return 0
end

local function applyTheme(finish, paletteName)
    local palette = palettes[paletteName]
    if not palette then return end
    local clear = finish == "Clear"
    local glass = finish == "Glass"
    local frost = finish == "Frost"
    local dark = clear or glass or frost
    local colors = dark and palette.Glass or palette.Paper
    local fill = clear and "0,0,0,0" or colors[1]
    local edge = dark and "0,0,0,0" or colors[3]
    local nextFinish = {Paper = "GLASS", Glass = "CLEAR", Clear = "FROST", Frost = "PAPER"}
    local values = {
        Paper = frost and "38,43,54,130" or fill,
        PanelTop = frost and "245,248,255,82" or fill,
        PanelBottom = frost and "27,32,44,132" or fill,
        Red = clear and paletteName == "Vermilion" and "255,76,76" or colors[2],
        Ink = clear and "255,255,255" or (dark and "250,248,244" or "39,43,38"),
        Muted = dark and "230,230,230" or "105,107,99",
        Rule = dark and "255,255,255,30" or colors[3],
        Border = edge,
        EdgeTop = frost and "255,255,255,155" or edge,
        EdgeBottom = frost and "255,255,255,45" or edge,
        EdgeWidth = frost and "1.5" or (dark and "0" or "1"),
        Corner = frost and "22" or "13",
        Separator = frost and "255,255,255,33" or edge,
        TextEffect = dark and "Shadow" or "None",
        TextShadow = dark and "0,0,0,190" or "0,0,0,0",
        Button = frost and "255,255,255,30" or (clear and "0,0,0,1" or (glass and "255,255,255,8" or colors[4])),
        Theme = finish,
        ThemeAction = nextFinish[finish] or "PAPER",
        Palette = paletteName,
        PaletteLabel = paletteName,
        PaletteTip = "Cycle five Japanese-inspired color palettes"
    }
    local root = SKIN:GetVariable("SKINSPATH") .. "Kanso\\"
    for _, folder in ipairs({"Greeting", "System", "Media", "Launcher", "Power"}) do
        local path = root .. folder .. "\\" .. folder .. ".ini"
        for key, value in pairs(values) do
            SKIN:Bang("!WriteKeyValue", "Variables", key, value, path)
        end
    end
    for _, folder in ipairs({"System", "Media", "Launcher", "Power", "Greeting"}) do
        SKIN:Bang("!Refresh", "Kanso\\" .. folder)
    end
end

function Toggle()
    local nextFinish = {Paper = "Glass", Glass = "Clear", Clear = "Frost", Frost = "Paper"}
    local finish = nextFinish[SKIN:GetVariable("Theme")] or "Paper"
    applyTheme(finish, SKIN:GetVariable("Palette"))
end

function SetPalette(name)
    applyTheme(SKIN:GetVariable("Theme"), name)
end

function Reapply()
    applyTheme(SKIN:GetVariable("Theme"), SKIN:GetVariable("Palette"))
end

function SetFrost()
    applyTheme("Frost", SKIN:GetVariable("Palette"))
end

function SetClear()
    applyTheme("Clear", SKIN:GetVariable("Palette"))
end

function NextPalette()
    local current = SKIN:GetVariable("Palette")
    for i, name in ipairs(paletteOrder) do
        if name == current then
            SetPalette(paletteOrder[i % #paletteOrder + 1])
            return
        end
    end
    SetPalette(paletteOrder[1])
end






