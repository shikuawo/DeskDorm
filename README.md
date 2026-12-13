# DeskDorm

Windows 桌面宠物。小克、白龙、哈基米会在桌面上走来走去，能拎起来，能接 AI 聊天；托盘里的 DeskDorm 管着她们。

代码 MIT · 角色 CC BY-NC-SA 4.0 · 非官方同人，与 Anthropic、OpenAI、Google 无关

## 下载

到 **Releases** 下载 `DeskDorm-v1.0.0-win64-15fps.zip`，解压到自己的文件夹（别放 `C:\Program Files`），双击 `manager\DeskDorm.exe`。自带 Godot，不用另装东西。

第一次打开 Windows 可能提示「已保护你的电脑」，点「更多信息」→「仍要运行」。

## 目录

```
manager/      DeskDorm 管理器（C#）
  DeskDorm.cs
  build.cmd   编译，用 Windows 自带的 .NET Framework 编译器
  pets.ini    桌宠列表
pets/         三只桌宠，各是一个 Godot 4 工程
  xiaoke/     小克
  bailong/    白龙
  hajimi/     哈基米
```

每只里面：`pet.gd` 本体，`brain.gd` 接 AI，`panel_view.gd` 面板，`keystore.gd` 存 key，`presence.gd` 看你在不在，`single_instance.gd` 防止开两只。

## 改代码

动作图在发布页的包里，直接在包上改：改好的 `.gd` 覆盖进包里的 `pets\<她>\`；改了管理器就把 `DeskDorm.cs` 和 `build.cmd` 放进包里的 `manager\`，双击 `build.cmd` 重新编译。

## 接 AI（可选）

面板 → 设置 → AI 模型 →「打开设定文件」，填上 key，点「重新读」。支持 Claude、GPT、Gemini、DeepSeek、千问和其他 OpenAI 兼容接口。

## 隐私

- 不统计、不上报。
- 接着 AI 时（填了 key、总开关开着）：你说的话、她记在心上的事和日记材料会发给你选的那一家；你点「读剪贴板」时的剪贴板文字、拖给她的文件名也会。换一家以后，之前的聊天记录和记下的事会接着发给新的那家。
- 没接 AI 时（没 key，或者总开关关着）说的话、点的选项只留在本机：聊天内容、今天的好事、问答和选择题的回答、教她说的话、说的身体不舒服和心情、答应早睡、说去哪了，还有那段时间的流水账。她自己的日记和闲话里照样用，以后接上 AI 也不会发出去。
- 你让她记下的昵称、生日、提醒、待办、倒数日、下班时间、小账本，接上 AI 以后会作为背景发出去，好让她叫你、提醒你，没接 AI 时记下的也一样。不想发就在面板里删掉或者改掉；待办在小本子上划掉以后就不再带上，不过接着 AI 时记下、划掉它的那一句会进当天的日记材料。
- 「忘掉刚才聊的话」清掉聊天记录、日记材料里聊过的话（包括选择题的回答、说的不舒服和去哪）和还没回来的那句。「忘掉聊过的话和记在心上的事」再清掉记在心上的事、从聊天里听来的身体和心情、日志 `brain.log`；写好的日记、记忆池、每天的好事、昵称、生日、提醒、待办、倒数日、小账本和教的话都留着。
- `brain.log` 只记哪一路、哪家、几个字、等了几秒、token 和认得的出错类型（认不得的记成 unknown），不记聊天原文和服务器回的原文，最多 256 KB。
- key 用 Windows 的数据保护（DPAPI）加密存在本机。加密、存密文或者清掉明文哪一步没成，key 会照明文留在 `brain.cfg` 里先用着，她会在启动和「重新读」时冒泡说。
- 存档在 `%APPDATA%\Godot\app_userdata\<她的名字>\`。
- 会起一个 PowerShell 读「多久没动鼠标键盘」。
- 「开机自动打开」写在注册表 `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 的 `DeskDorm` 一项。

## 致谢与授权

三只的形象出自 B 站 **ZipZipPipe** 的 AI 拟人二创：白龙是 GPT 娘，小克是 Claude 娘，哈基米是 Gemini 娘。立绘和动作图是 DeskDorm 按这些设定用 AI 生图工具重画的，性格、台词和动作是 DeskDorm 的二创。原作者有异议请提 Issue，会马上改或下架。

共同作者：[家妻是一里](https://space.bilibili.com/394862112)（B 站），做了小克的多视图设定图。

- 代码：[MIT](LICENSE)
- 角色立绘和设定：[CC BY-NC-SA 4.0](LICENSE-ART.md)（署名、不商用、相同方式共享）
- 文中的 AI 产品和公司名称是各自公司的商标，只用来指代对应产品。
