param([string]$RainmeterExe = 'C:\Program Files\Rainmeter\Rainmeter.exe', [ValidateSet('Windows', 'Light', 'Dark')][string]$Theme = 'Windows',
    [ValidatePattern('^[0-9A-Fa-f]{64}$')][string]$AccentPalette,
    [ValidateSet('zh-CN', 'en-US')][string]$WidgetLocale)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$testRoot = Join-Path $env:TEMP ('Win11Widgets-Rainmeter5-' + [char]0x17E + '-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($testRoot)
$testRoot = (Get-Item -LiteralPath $testRoot).FullName
$skins = Join-Path $testRoot 'Skins'
$suite = Join-Path $skins 'Win11 Widgets'
[void][IO.Directory]::CreateDirectory($suite)
[void][IO.Directory]::CreateDirectory((Join-Path $testRoot 'Win11Widgets'))
$unicodeName = 'Test ' + [char]0x17E + [char]0xE9
$devices = "updated=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())`nfixture|mouse|$unicodeName|73|discharging`n"
[IO.File]::WriteAllText((Join-Path $testRoot 'Win11Widgets/devices.txt'), $devices, (New-Object Text.UTF8Encoding($false)))
foreach ($item in Get-ChildItem -LiteralPath $root -Force | Where-Object { $_.Name -notin @('dist', 'Tests', 'win 11 source pack', '.git', '.codex', '.agents') }) {
    Copy-Item -LiteralPath $item.FullName -Destination $suite -Recurse
}
if ($WidgetLocale) {
    $variables = Join-Path $suite '@Resources\variables.ini'
    $fixture = [IO.File]::ReadAllText($variables) -replace '\[MeasureWidgetLocale\]\s*Measure=Registry', "[MeasureWidgetLocale]`nMeasure=String`nString=$WidgetLocale"
    [IO.File]::WriteAllText($variables, $fixture)
}
# Exercise all five additional drive labels independently of the host's disks.
$combo = Join-Path $suite 'Performance - Combo\Combo.ini'
$fixture = [IO.File]::ReadAllText($combo) -replace '(?m)^ExtraDisks=.*$', 'ExtraDisks=D:|E:|F:|G:|H:'
[IO.File]::WriteAllText($combo, $fixture)
# Exercise the actual installed engine against disposable copies. Prevent external
# programs, network requests and device helpers from running in this offline check.
$script:stubbed = New-Object 'Collections.Generic.List[string]'
foreach ($file in Get-ChildItem -LiteralPath $suite -Recurse -Filter '*.ini') {
    $text = [IO.File]::ReadAllText($file.FullName)
    $text = [regex]::Replace($text, '(?ms)^\[([^\]\r\n]+)\]\r?\n(?:(?!^\[).)*', {
        param($match)
        $block = $match.Value
        if ($block -match '(?im)^Plugin=(?:Plugin\\)?(?:RunCommand|WebParser(?:\.dll)?)\s*$' -or
            $block -match '(?im)^Measure=(?:RunCommand|WebParser)\s*$') {
            $script:stubbed.Add($match.Groups[1].Value)
            $block = [regex]::Replace($block, '(?m)^Measure=.*$', 'Measure=String')
            $block = [regex]::Replace($block, '(?m)^Plugin=.*\r?\n', '')
        }
        $block
    })
    [IO.File]::WriteAllText($file.FullName, $text, (New-Object Text.UTF8Encoding($false)))
}
if ($Theme -ne 'Windows') {
    # Force a transition from the opposite mode without changing the user's registry.
    $variables = Join-Path $suite '@Resources\variables.ini'
    $mode = [int]($Theme -eq 'Light')
    $fixture = [IO.File]::ReadAllText($variables) -replace '\[MeasureAppsLight\]\s*Measure=Registry', "[MeasureAppsLight]`nMeasure=String`nString=$mode"
    [IO.File]::WriteAllText($variables, $fixture)
    $initial = if ($mode) { 'Dark' } else { 'LightNormal' }
    [IO.File]::WriteAllText((Join-Path $suite '@Resources\theme.inc'), "[Variables]`nThemeCacheVersion=4`nAppliedTheme=$initial`n")
}
if ($AccentPalette) {
    $colors = Join-Path $suite '@Resources\systemColors.ini'
    $fixture = [IO.File]::ReadAllText($colors).Replace('Measure=Registry', "Measure=String`nString=$AccentPalette")
    [IO.File]::WriteAllText($colors, $fixture)
    # Start in the requested mode so that the accent change triggers a refresh.
    if ($Theme -ne 'Windows') {
        $initial = if ($mode) { 'LightNormal' } else { 'Dark' }
        [IO.File]::WriteAllText((Join-Path $suite '@Resources\theme.inc'), "[Variables]`nThemeCacheVersion=4`nAppliedTheme=$initial`n")
    }
}
$stubNames = @($script:stubbed | Sort-Object -Unique) -join '|'
foreach ($file in Get-ChildItem -LiteralPath $suite -Recurse -File -Include '*.ini', '*.lua') {
    $text = [IO.File]::ReadAllText($file.FullName)
    $text = [regex]::Replace($text, '\[!(?:CommandMeasure\s+(?:' + $stubNames + ')\s+"?(?:Run|Kill|Close)"?|RunCommand:(?:Run|Kill|Close)\s+(?:' + $stubNames + '))\]', '')
    # Preserve BOM on Lua scripts so the engine uses Unicode mode.
    [IO.File]::WriteAllText($file.FullName, $text, (New-Object Text.UTF8Encoding($file.Extension -eq '.lua')))
}
$variants = @(Get-ChildItem -LiteralPath $suite -Recurse -Filter '*.ini' | Where-Object { $_.FullName -notlike (Join-Path $suite '@Resources\*') -and $_.Name -ne 'RMSKIN.ini' } | Sort-Object FullName)
$driverDir = Join-Path $skins 'MigrationTest'
[void][IO.Directory]::CreateDirectory($driverDir)
[IO.File]::WriteAllText((Join-Path $driverDir 'Assertions.lua'), @'
function Update()
    local config = SKIN:GetVariable('CURRENTCONFIG')
    if SKIN:GetVariable('CURRENTFILE') == 'Battery-Medium.ini' then
        local light = tonumber(SKIN:GetMeasure('MeasureAppsLight'):GetStringValue()) == 1
        local palette = SKIN:GetMeasure('MeasureAccentPalette'):GetStringValue():upper()
        if #palette == 64 then
            assert(SKIN:GetVariable('AppliedPalette') == palette, 'Accent palette did not refresh')
            assert(SKIN:GetVariable('WindowsColor') == palette:sub(25,30), 'Wrong Windows accent')
            local active = SKIN:GetVariable('WindowsColorLight')
            assert(active == (light and palette:sub(33,38) or palette:sub(9,14)), 'Wrong accent shade')
            assert(SKIN:GetVariable('BorderColor') == palette:sub(25,30) .. '66', 'Wrong border accent')
            assert(SKIN:GetVariable('BatteryIconColor') == active, 'Battery did not inherit accent')
        end
        assert(SKIN:GetVariable('AppliedTheme') == (light and 'LightNormal' or 'Dark'), 'Theme did not switch')
        assert(SKIN:GetVariable('BackgroundColor') == (light and '249,249,249,235' or '32,32,32,235'), 'Wrong card color')
        assert(SKIN:GetVariable('SolidWhite') == (light and '26,26,26,255' or '255,255,255,255'), 'Wrong foreground')
    end
    local expected = 'Test ' .. string.char(197, 190, 195, 169)
    if config:match('\\DateTime$') then
        local date = SKIN:GetMeasure('MeasureDate')
        assert(date:GetOption('FormatLocale') == 'Local', 'Date locale must follow Windows')
        assert(date:GetStringValue() ~= '', 'Empty localized date')
        assert(date:GetOption('Format') == '%#x', 'Expected Windows long date')
        assert(SKIN:GetMeter('Date'):GetOption('MeasureName') == 'MeasureDate', 'Date must use Windows format directly')
        print('Date: ' .. date:GetStringValue())
        local locale = SKIN:GetMeasure('MeasureWidgetLocale'):GetStringValue():lower()
        if locale == 'zh-cn' then
            assert(SKIN:GetVariable('LClock12') == '12 小时制', 'Chinese labels missing')
            assert(SKIN:GetVariable('LWeatherClear') == '晴', 'Weather translation missing')
        elseif locale == 'en-us' then
            assert(SKIN:GetVariable('LClock12') == '12-hour time', 'English labels missing')
        end
    end
    if config:match('\\Performance') then
        if SKIN:GetVariable('CURRENTFILE') == 'Memory-Large.ini' then
            local label = SKIN:GetVariable('WidgetLanguage') == 'zh-Hans' and '内存' or 'RAM'
            assert(SKIN:GetMeter('Label2'):GetOption('Text') == label, 'Incorrect large memory label')
        end
        local colors = {
            CPU='57,184,227', Memory='92,158,250', Disk='130,195,24',
            Network='245,98,142', NetworkLight='250,170,196', GPU='222,104,242'
        }
        for resource, color in pairs(colors) do
            assert(SKIN:GetVariable('TaskManager' .. resource) == color, resource .. ' graph color changed')
        end
    end
    if config:match('\\Devices$') then
        assert(SKIN:GetMeter('DevName1'):GetOption('Text') == expected, 'Unicode device name was corrupted')
        assert(SKIN:GetMeter('DevPercent1'):GetOption('Text') == '73%', 'Device battery fixture was not parsed')
    elseif config:match('\\Volume$') then
        local light = tonumber(SKIN:GetMeasure('MeasureAppsLight'):GetStringValue()) == 1
        local thumb = SKIN:GetMeter('VolumeBarCap'):GetOption('Shape')
        local fill = light and '255,255,255' or '69,69,69'
        assert(thumb:find('Fill Color ' .. fill .. ' |', 1, true), 'Wrong volume thumb fill')
        local sound = SKIN:GetVariable('VolumeFeedbackSound')
        assert(not sound:find('%%WINDIR%%') and not sound:find('[%%WINDIR]', 1, true), 'Environment variable is unresolved')
        assert(sound:match('Media\\Windows Background%.wav$'), 'Feedback sound path is invalid')
    elseif SKIN:GetVariable('CURRENTFILE') == 'Combo.ini' and SKIN:GetVariable('ExtraDisks') == 'D:|E:|F:|G:|H:' then
        local label = SKIN:GetVariable('WidgetLanguage') == 'zh-Hans' and '硬盘' or 'Disk'
        for i, drive in ipairs({'D:', 'E:', 'F:', 'G:', 'H:'}) do
            local text = SKIN:GetMeter('XDLabel' .. i):GetOption('Text')
            assert(text == label .. ' (' .. drive .. ')', 'Unexpected drive label: ' .. text)
            print('Drive label: ' .. text)
        end
    elseif SKIN:GetVariable('CURRENTFILE') == 'Weather-ExtraLarge.ini' then
        SKIN:Bang('!ShowMeterGroup', 'WeatherMeters')
        SKIN:Bang('!UpdateMeterGroup', 'WeatherMeters')
        local wind = SKIN:GetMeter('MeterWind')
        local arrow = SKIN:GetMeter('MeterWindDirection')
        assert(arrow:GetX() == SKIN:GetMeter('MeterFeelsLike'):GetX()
            and wind:GetX() == arrow:GetX() + 12, 'Unexpected wind arrow position')
        assert(arrow:GetOption('ImageTint') == SKIN:GetVariable('SolidWhite'), 'Wind arrow must match text color')
    elseif config:match('\\Performance %- Combo$') and SKIN:GetVariable('CURRENTFILE') == 'Combo-Wide.ini' then
        local value = SKIN:GetMeter('Value4')
        local width = SKIN:ParseFormula(value:GetOption('ClipStringW'))
        assert(width > 0, 'Network clipping width is invalid')
        assert(value:GetX() + width <= SKIN:GetMeter('Top5'):GetX(), 'Network text overlaps the GPU graph')
    end
    return 1
end
'@, (New-Object Text.UTF8Encoding($true)))
foreach ($variant in $variants) {
    [IO.File]::AppendAllText($variant.FullName, "`r`n[MigrationAssertions]`r`nMeasure=Script`r`nScriptFile=$driverDir\Assertions.lua`r`nUpdateDivider=-1`r`n")
}
[IO.File]::WriteAllText((Join-Path $testRoot 'result.txt'), '')
$commands = New-Object Text.StringBuilder
foreach ($variant in $variants) {
    $relative = $variant.DirectoryName.Substring($skins.Length + 1)
    [void]$commands.Append('[!ActivateConfig "' + $relative + '" "' + $variant.Name + '"][!Delay 180]')
}
[void]$commands.Append('[!CommandMeasure Driver "Finish()"]')
$driver = @"
[Rainmeter]
SyntaxVersion=2
Update=100
OnRefreshAction=[!RunCommand:Run NativeRun]$commands
[Variables]
NativeRunFinished=0
[NativeRun]
Measure=RunCommand
Program=[%WINDIR]\System32\cmd.exe
Parameter=/c echo native-command-ok
OutputType=ANSI
State=Hide
FinishAction=[!SetVariable NativeRunFinished 1]
UpdateDivider=-1
[Driver]
Measure=Script
ScriptFile=Driver.lua
UpdateDivider=-1
[Text]
Meter=String
Text=Migration verification
"@
[IO.File]::WriteAllText((Join-Path $driverDir 'Driver.ini'), $driver)
$lua = @'
function Finish()
    local ok, message = pcall(Check)
    if not ok then print(message) end
    SKIN:WriteTextFile(SKIN:GetVariable('SETTINGSPATH') .. 'result.txt', ok and 'completed' or 'failed', 'UTF-8')
    SKIN:Bang('!Quit')
end
function Check()
    assert(SKIN:GetVariable('NativeRunFinished') == '1', 'Native RunCommand bang did not finish')
    assert(SKIN:GetMeasure('NativeRun'):GetStringValue():find('native%-command%-ok'), 'Native RunCommand output missing')
end
'@
[IO.File]::WriteAllText((Join-Path $driverDir 'Driver.lua'), $lua, (New-Object Text.UTF8Encoding($true)))
$settings = "[Rainmeter]`r`nSkinPath=$skins\`r`nLogging=1`r`nDisableAutoUpdate=1`r`nTrayIcon=0`r`n[MigrationTest]`r`nActive=1`r`nWindowX=0`r`nWindowY=0`r`n"
$ini = Join-Path $testRoot 'Rainmeter.ini'
[IO.File]::WriteAllText($ini, $settings, [Text.Encoding]::Unicode)
$startInfo = New-Object Diagnostics.ProcessStartInfo
$startInfo.FileName = $RainmeterExe
$startInfo.Arguments = '"' + $ini + '"'
$startInfo.UseShellExecute = $false
$startInfo.WindowStyle = [Diagnostics.ProcessWindowStyle]::Hidden
$startInfo.EnvironmentVariables['TEMP'] = $testRoot
$startInfo.EnvironmentVariables['TMP'] = $testRoot
$process = [Diagnostics.Process]::Start($startInfo)
try {
    if (-not $process.WaitForExit(45000)) { throw 'Isolated Rainmeter verification timed out.' }
}
finally { if (-not $process.HasExited) { $process.Kill() } }
$log = [IO.File]::ReadAllText((Join-Path $testRoot 'Rainmeter.log'))
$errors = @($log -split '\r?\n' | Where-Object { $_ -match '^ERRO ' })
$loaded = @($log -split '\r?\n' | Where-Object { $_ -match 'Win11 Widgets\\.*: Refreshing skin' })
Write-Output "Verification files: $testRoot"
if ($errors.Count) { $errors | Write-Output; throw "$($errors.Count) Rainmeter errors." }
if ([IO.File]::ReadAllText((Join-Path $testRoot 'result.txt')).Trim() -ne 'completed') { throw 'Driver did not complete.' }
if ($loaded.Count -lt $variants.Count) { throw "Only $($loaded.Count) of $($variants.Count) widget variants loaded." }
Write-Output "PASS: $($variants.Count) widget variants loaded by Rainmeter with no errors (external programs and network requests stubbed)."
