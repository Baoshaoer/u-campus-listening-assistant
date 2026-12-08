# u校园听力助手
使用方法：在edge浏览器上打开U校园的英语听力题目，然后让AI使用此skill就能给出答案。

简单的安装方法点击[Releases](https://github.com/Baoshaoer/u-campus-listening-assistant/releases/latest)下载zip文件，然后将其发给Agent让其自己安装。

供 AI Agent 使用的英语听力技能。它读取当前 U 校园题页的题目和选项，使用本地 Whisper 英语模型将录音转写为带时间戳的英文，再按题号给出选项和依据。

## 安装

使用完整发行 ZIP 时，Codex 用户可在插件导入窗口选择压缩包。按项目安装时，解压后复制整个 `skills/listening-assistant` 目录，包括模型和运行程序。

| 客户端 | 项目安装位置 |
| --- | --- |
| Codex、DeepSeek Harness、Google Antigravity | `.agents/skills/listening-assistant/` |
| Claude Code | `.claude/skills/listening-assistant/` |

## 使用

在能访问课程页面的浏览器中打开听力题，然后对 Agent 说：「使用 listening-assistant 完成当前听力，给出每题的选项、依据和时间点。」也可以直接提供题目和 MP3。

本地转写需要文件访问和程序执行权限。Windows x64 完整包内含 CPU 引擎与英语模型；macOS、Linux 和 WSL 需要 Python 3 和可读取输入音频的原生 whisper.cpp 命令行程序。获取在线录音需要网络。若客户端无法接管已登录的浏览器，可以只使用本地转写流程。

## 文件与验证

转写结果通过标准输出返回。Agent 根据本次任务的文件记录和用户要求回收临时文件。用户提供的录音应保留。Windows x64 的转写流程已用真实 MP3 测试；其他客户端的浏览器接管和完整流程尚未逐一实测。

## 第三方组件

- [OpenAI Whisper](https://github.com/openai/whisper) 提供英语语音识别模型。
- [whisper.cpp](https://github.com/ggml-org/whisper.cpp) 提供本地推理引擎。
- 本项目为独立制作的辅助工具。使用与分发第三方组件时请保留相应许可。

## 下载完整包

完整 ZIP 含模型及 Windows 引擎，请在 [Releases](https://github.com/Baoshaoer/u-campus-listening-assistant/releases/latest)下载。

1.1.3 ZIP SHA-256: D2D8FB2D9FD6E791F73D0CAC25AF4223C5938E7F0FE92289254EE1D42F1FDE22
