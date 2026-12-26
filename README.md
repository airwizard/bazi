# 本地紫微斗数与八字排盘

在同一个仅供本机访问的网页应用中使用紫微斗数、四柱八字和可选的 GitHub Copilot 紫微文字解读。排盘数据在本机计算；八字排盘不使用 AI。

## 功能

- **紫微斗数**：固定版本的开源 Next.js 排盘应用。
- **八字排盘**：本项目提供表单和本地 API，调用固定版本的 Bazi Skill Python 标准库脚本，可选择公历/农历、闰月、出生钟点/时辰、性别和可选出生地点。
- **紫微 AI 解读（可选）**：使用官方 `@microsoft/copilot-sdk` 和 GitHub Copilot Auto。解读仅在页面明确同意后开始。
- 两个排盘引擎各自独立。项目只保留本地集成补丁与启动/安装脚本，不把两个完整上游仓库复制进本仓库；安装时从固定上游提交获取源码并保留各自许可证。

## 要求

- Windows 10/11 与 PowerShell
- Git
- Node.js 20.19+ 或 22.12+，并包含 npm
- Python 3.6+
- 首次安装需要网络访问 GitHub 和 npm registry

八字脚本仅使用 Python 标准库，不需要 `pip install`。项目不会下载紫微可选数据集或数 TB 原始数据。

## 首次安装

在 PowerShell 中执行：

```powershell
git clone https://github.com/airwizard/bazi.git
cd bazi
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\bazi\setup.ps1
```

安装脚本会浅检出以下固定版本，仅对紫微 Next.js 应用运行 `npm ci`，并应用本仓库保存的集成补丁：

| 引擎 | 来源 | 固定提交 |
| --- | --- | --- |
| 紫微斗数 | [Renhuai123/ziwei-doushu](https://github.com/Renhuai123/ziwei-doushu) | `177186079d08fe5bacb80b58edefe7935071e24f` |
| 八字 | [jinchenma94/bazi-skill](https://github.com/jinchenma94/bazi-skill) | `de259a6e715e47899ac6cb9f5867be6ed9e3a5c3` |

源码在 `bazi\engines\` 下生成，依赖在 `bazi\engines\ziwei-doushu\node_modules\` 下安装；这些目录被 Git 忽略，不会上传到本仓库。

## 日常启动与下次使用

关闭 PowerShell 或电脑后，网页服务会停止。**下次使用不需要重新 clone 或 setup**（前提是保留项目目录、`bazi\engines\` 和已安装依赖）；只需重新打开 PowerShell，进入项目目录并启动：

```powershell
cd <你的项目目录>\bazi
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\bazi\start.ps1
```

启动菜单可以选择紫微或八字。也可以直接启动紫微网页：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\bazi\start.ps1 ziwei
```

网页仅绑定本机回环地址：

- 紫微斗数：<http://127.0.0.1:3000/chart>
- 八字排盘：<http://127.0.0.1:3000/bazi>

打开八字页填写出生资料并选择生成命盘即可。资料仅提交给本机 Bazi Python 脚本，不会发送给 Copilot。八字排盘输出四柱、大运、流年等上游脚本结果。

无需反复输入完整命令：可在桌面创建快捷方式，目标填写：

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\你的路径\bazi\bazi\start.ps1"
```

将路径替换成实际的 `start.ps1` 位置。启动窗口需要保持打开；关闭窗口会停止服务。

只有首次安装、依赖损坏或需要重新获取固定引擎版本时才运行 `setup.ps1`。它会运行 `npm ci`，因此之后若只是再次使用，请运行 `start.ps1`，不要重复 setup。

## GitHub Copilot 解读与隐私

紫微排盘和八字排盘都可独立使用，不需要 AI。紫微页面的 Copilot 解读是可选功能：

1. 页面先检查本机可用的官方 Copilot 授权状态，不会因此发送命盘。
2. 用户必须勾选并确认云端发送提示后，才会发起解读。
3. 确认后，出生资料、完整紫微命盘和本次对话会发送到 GitHub Copilot 云端进行分析；应只对自己有权提交的数据授权。
4. 八字页面和八字 API 不会调用 Copilot，也不会把八字表单资料传给 AI。

应用不会要求把 PAT 粘贴到页面，也不会将凭据写入 `.env` 或仓库。Copilot SDK 使用已有的官方 GitHub/Copilot 授权；如依赖进程环境中的现有 `GH_TOKEN`，启动脚本只在本机 Next.js 进程中使用，不写入文件、网页存储或日志。请不要把令牌添加到源码、`.env` 或提交中。模型可用性、计划额度和组织策略仍由 GitHub Copilot 账号决定。

所有网页/API 默认仅监听 `127.0.0.1`；不要通过反向代理或改绑公网地址暴露本地服务。

## 常见问题

### 找不到 Git、Node.js、npm 或 Python

先安装对应工具并在新 PowerShell 窗口确认它们已加入 `PATH`。Node.js 版本需为 20.19+ 或 22.12+。然后再次运行 `setup.ps1` 或 `start.ps1`。

### PowerShell 阻止脚本执行

按上面的命令使用 `-ExecutionPolicy Bypass` 仅对该 PowerShell 进程生效；不需要修改系统或用户级执行策略。

### 首次安装失败或 npm 下载失败

检查 GitHub/npm 网络连接后重新运行 `setup.ps1`。若引擎目录已存在本地未提交修改，安装程序会拒绝覆盖；先备份并自行检查 `bazi\engines\` 中的改动。

### 页面无法打开或端口 3000 已被占用

保持启动脚本所在 PowerShell 窗口运行，并确认没有其他程序使用 3000 端口。服务退出后可重新执行 `start.ps1`。

### Copilot 解读不可用

紫微与八字本地排盘仍可使用。请检查已有 GitHub Copilot 授权、订阅额度、网络或组织策略；项目不会自动切换到其他模型/API，也不会绕过页面同意步骤。

## 许可证与上游资料

此仓库不替上游项目重新声明许可证。两个上游引擎的许可文件由安装脚本保留在各自检出目录中；本仓库只保存基于固定上游版本应用的集成补丁，不包含完整上游副本。分发或修改集成补丁、上游代码或依赖前，请阅读并遵守相应许可证。

紫微上游可选数据集另有独立许可及下载限制。本项目不下载这些数据，也不应将其加入本仓库；请在使用任何上游可选数据前自行阅读其数据集许可。
