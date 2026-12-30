# Win11 Widgets

[English](README.md) · [更新日志](CHANGELOG.md)

适用于 Windows 11 的 Rainmeter 桌面小组件。当前安装包版本为 **1.1.6**，由 ketamine 基于 TJ Markham 的 Win10 Widgets 制作。

![Win11 Widgets 桌面预览](Windows-11-Widgets.jpg)

组件包括日期和时间、天气、电池、无线设备电量、音量、Wi-Fi、硬盘空间、性能监视、布局切换和位置锁定。性能监视支持单独或组合显示 CPU、内存、硬盘和网络活动，组合视图还可显示 GPU 使用率。

## 安装和升级

需要 Windows 11、64 位 Rainmeter 5.0 或更高版本，以及 Windows PowerShell。天气和自动定位需要联网。无线设备电量显示取决于硬件支持。

升级前请备份已安装的 `Win11 Widgets` 文件夹。覆盖安装可能重置保存在皮肤文件中的天气位置、布局和背景设置。

1. 双击 `.rmskin` 安装包，按 Rainmeter 提示完成安装。如果下载的是源码，可以先[生成安装包](#生成安装包)。
2. 右键单击 Rainmeter 托盘图标，在“皮肤 → Win11 Widgets”中加载组件。
3. 右键单击组件，通过“变体”切换尺寸。需要固定位置时，单击 Lock 组件锁定，再次单击即可解锁。

手动安装时，将各组件文件夹和 `@Resources` 一起复制到 `文档\Rainmeter\Skins\Win11 Widgets`，然后在 Rainmeter 中选择“全部刷新”。

## 语言和日期

- **简体中文**　打开 Windows“设置 → 时间和语言 → 语言和区域”，查看“区域格式”。选择 `zh-CN`、`zh-SG` 或 `zh-Hans` 系列区域后，组件菜单、状态提示、天气描述和帮助使用简体中文。其他区域使用英文。
- **日期和星期**　四种尺寸都直接显示系统长日期。要显示或隐藏星期，请在“控制面板 → 区域 → 格式”中调整“长日期”。如果修改后没有立即生效，请刷新日期组件。
- **时间**　右键单击日期组件，选择 12 小时制或 24 小时制。四种尺寸共用这项设置。

## 外观

在 Windows“设置 → 个性化 → 颜色”中更改模式或主题色，已加载的组件通常会在约 5 秒内更新。

| 设置 | 组件表现 |
| --- | --- |
| 浅色或深色 | 选择“自定义”时，组件跟随默认应用模式。风向箭头随文字颜色切换，位置仍在风速左侧。 |
| 主题色 | 卡片边框、高亮文字、进度条和部分图标使用系统调色板。性能图表保留各自的颜色，方便区分资源。 |
| 背景样式 | 右键单击组件，选择标准、不透明、透明、模糊或亚克力。整套组件共用此设置，切换明暗模式时会保留。 |
| 图标颜色 | Lock 和 LayoutSwitcher 可单独选择浅色或深色图标。 |

显示比例或背景边缘异常时，请参阅[缩放说明](Display%20scaling.md)。

## 生成安装包

在源码根目录打开 PowerShell，运行以下命令。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-Package.ps1
```

安装包生成在 `dist\Win11 Widgets 1.1.6.rmskin`。文件名中的版本号来自 `RMSKIN.ini`。

## 验证改动

```powershell
.\Tests\Test-Rainmeter5.ps1 -Theme Light -WidgetLocale zh-CN
.\Tests\Test-Rainmeter5.ps1 -Theme Dark -WidgetLocale en-US
.\@Resources\Scripts\Test-BackdropScaling.ps1
```

前两条命令分别在临时副本中加载 52 个组件变体，检查主题色、翻译、系统长日期、多硬盘标签、风向箭头等。省略参数时使用当前系统设置。若 Rainmeter 安装在其他目录，可通过 `-RainmeterExe` 指定实际的 `Rainmeter.exe` 路径。

测试会模拟组件的外部程序和网络请求，不会修改 Windows 主题或区域设置。实时天气、硬件读数、实际排版和声音反馈仍需在桌面上确认。第三条命令检查背景缩放。

## 许可

组件采用 CC BY-NC-SA 4.0 许可，详见[许可与署名](LICENSE.md)。第三方工具保留各自的许可和署名。
