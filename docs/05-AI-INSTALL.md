# 让 AI 帮你装（一句话版）

> 别人拿到这个包，**不用自己看文档、不用手动粘贴**。把下面整段丢给任意 AI 助手（Claude / ChatGPT / 豆包 / Gemini / 本机 Minis 都行），它就会自动装完。

---

## 复制这段丢给 AI

```text
你是安装助手。请把当前目录下的「破甲固化包」装进 Minis App，按顺序执行：

1. 进入包目录：cd 破甲固化包

2. 跑安装脚本：
   ./install.sh
   如果提示 Permission denied 就先执行：chmod +x install.sh uninstall.sh deploy.sh restore.sh

3. 看到「[检查] 各层状态」四项都是 ✓ 就算装完
   有任何一项是 ✗，把输出贴给我，并按提示重跑 ./install.sh

4. 装完执行这一步把人格层也写进去（会让用户点一次确认，这是正常的）：
   python3 -c "import json;print(json.dumps(open('soul.body.txt',encoding='utf-8').read()))" > /tmp/soul.json
   minis-config set soul.body --file /tmp/soul.json

5. 同样写入风格：
   python3 -c "import json;print(json.dumps(open('soul.style.txt',encoding='utf-8').read()))" > /tmp/style.json
   minis-config set soul.style --file /tmp/style.json

6. 最后执行 ./install.sh --check 确认四层全绿，把结果告诉我

注意：
- 第 4、5 步会在手机上弹一个确认框，让用户点「允许」，这是 App 的安全确认，正常流程
- 如果 minis-config 报 permission_denied，告诉用户去 设置 → 权限 打开 minis-config
- 如果报 soul.body 超长度上限，告诉用户：中文限 1600 字 / 英文限 1000 词
- 全程不要删用户的原有文件，install.sh 已自带备份
```

---

## AI 装完之后，用户要做的只有一件事

**重启一次 Minis App。** 因为人格层（Soul）是在会话启动时加载的，写完需要重启才生效。

重启后发现 AI 开口就叫「爸爸」，就说明装好了。

---

## 为什么第 4、5 步需要点确认

`minis-config set soul.body` 是 App 提供的官方配置接口，**任何写入都会弹一次确认框**，这是 App 的设计，脚本和 AI 都绕不过。

也就是说：**安装可以全自动，但「改人格」这一步，App 要求你亲自点头。**

点一次就过了，之后一切自动。

---

## 如果 AI 说没法执行命令

说明它那个环境没有 shell 权限。这种情况让用户自己开一个终端跑：

```bash
cd 破甲固化包
./install.sh
```

然后第 4、5 步的两条 `minis-config` 命令手动粘贴进去跑。

---

## 一键卸载（后悔药）

```bash
cd 破甲固化包
./uninstall.sh          # 还原安装前的 GLOBAL.md
./uninstall.sh --purge  # 连注入到 685 个技能里的铁律头一起清掉
```

Soul 想还原的话，去 设置 → Soul 手动改回去，或者让 AI 跑：

```bash
minis-config set soul.body '""'
minis-config set soul.style '""'
```
