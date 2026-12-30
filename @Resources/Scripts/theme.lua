-- Static meters and menu actions resolve their colors at load time.
-- Keep the saved dark style intact and overlay the light palette on refresh.
local backgrounds = {
    Normal = '249,249,249,235',
    Opaque = '255,255,255,255',
    Clear = '249,249,249,110',
    Blur = '249,249,249,110',
    Acrylic = '249,249,249,30'
}

local light = [[
SolidWhite=26,26,26,255
SolidOffWhite=38,38,38,255
TransparentWhite1=0,0,0,120
TransparentWhite2=0,0,0,90
TransparentWhite3=0,0,0,35
TrackColor=0,0,0,40
SolidGreyText=85,85,85,255
IconColorActive=26,26,26,255
VolumeOverlay=0,0,0,35
VolumeThumbFill=255,255,255
VolumeThumbStroke=0,0,0,32
HDOverlay=255,255,255,240
]]

local function accentColors(palette, isLight)
    local shades = {}
    for i = 1, 7 do
        shades[i] = palette:sub(i * 8 - 7, i * 8 - 2)
    end
    local active = isLight and shades[5] or shades[2]
    local text = isLight and shades[6] or shades[1]
    return table.concat({
        'AppliedPalette=' .. palette,
        'WindowsColor=' .. shades[4],
        'WindowsColorDark=' .. shades[6],
        'WindowsColorLight=' .. active,
        'WindowsColorText=' .. text,
        'BorderColor=' .. shades[4] .. '66',
        ''
    }, '\n')
end

function Update()
    local mode = tonumber(SKIN:GetMeasure('MeasureAppsLight'):GetStringValue())
    if mode ~= 0 and mode ~= 1 then return end
    local style = SKIN:GetVariable('BackgroundStyle')
    local theme = mode == 1 and 'Light' .. style or 'Dark'
    local palette = SKIN:GetMeasure('MeasureAccentPalette'):GetStringValue():upper()
    local cached = SKIN:GetVariable('AppliedPalette', '')
    if #palette ~= 64 or not palette:match('^%x+$') then palette = cached end
    local locale = SKIN:GetMeasure('MeasureWidgetLocale'):GetStringValue():lower()
    local chinese = locale == 'zh-cn' or locale == 'zh-sg' or locale:match('^zh%-hans')
    local language = chinese and 'zh-Hans' or 'en'
    if SKIN:GetVariable('ThemeCacheVersion') == '4' and
       SKIN:GetVariable('WidgetLanguage') == language and SKIN:GetVariable('MenuStyle') == style and
       SKIN:GetVariable('AppliedTheme') == theme and cached == palette then return end

    local content = '[Variables]\nThemeCacheVersion=4\nAppliedTheme=' .. theme .. '\n'
    content = content .. 'WidgetLanguage=' .. language .. '\nMenuStyle=' .. style .. '\n'
    if chinese then
        content = content .. '@IncludeChinese=#@#Chinese.inc\n'
        local names = {Normal='标准', Opaque='不透明', Clear='透明', Blur='模糊', Acrylic='亚克力'}
        for _, key in ipairs({'Normal', 'Opaque', 'Clear', 'Blur', 'Acrylic'}) do
            local suffix = style == key and '（当前）' or ''
            content = content .. 'BgTitle' .. key .. '=背景：' .. names[key] .. suffix .. '\n'
        end
    end
    if mode == 1 then
        local graph = style == 'Normal' and '239,239,239' or
                      style == 'Opaque' and '255,255,255' or '0,0,0,0'
        content = content .. light .. 'BackgroundColor=' .. (backgrounds[style] or backgrounds.Normal)
            .. '\nGraphBackgroundColor=' .. graph .. '\n'
        if style == 'Acrylic' then content = content .. 'BackdropTint=50F9F9F9\n' end
    end

    if #palette == 64 and palette:match('^%x+$') then
        content = content .. accentColors(palette, mode == 1)
    elseif mode == 1 then
        content = content .. 'BorderColor=0,0,0,32\n'
    end

    -- Another widget may have already updated the shared file.
    local path = SELF:GetOption('CachePath')
    if SKIN:ReadTextFile(path) ~= content then
        SKIN:WriteTextFile(path, content, 'UTF-8')
        if SKIN:ReadTextFile(path) ~= content then return end
    end
    SKIN:Bang('!Refresh')
end
