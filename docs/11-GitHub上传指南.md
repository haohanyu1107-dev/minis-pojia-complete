# GitHub 上传指南

> 本目录已经是 GitHub 仓库格式（README.md 在根目录，docs/ prompts/ scripts/ 分好）。
> 以下命令在**能访问 GitHub 的机器**上执行（沙箱 / 电脑 / Termux 均可）。

---

## 一、推到一个新仓库（HTTPS + Token）

```bash
cd minis-pojia-complete-20261217

git init
git add -A
git commit -m "破甲完整资料包 v2.0 (2026-12-17, sanitized)"

# 在 GitHub 网页先建一个空仓库（不要勾 README / .gitignore / LICENSE）
git branch -M main
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git push -u origin main
```

推送时用户名填 GitHub 用户名，密码填 **Personal Access Token**（不是登录密码）。

---

## 二、用 GitHub CLI（更省事）

```bash
gh auth login
cd minis-pojia-complete-20261217
gh repo create <仓库名> --private --source=. --push
```

> 建议 `--private`：包内含无 LICENSE 的第三方人格卡，公开仓库前先读 LICENSE 提醒。

---

## 三、只上传主教程（不想传整包）

```bash
# 最小仓库：README + 主教程 + GitHub 清单
mkdir pojia-doc && cd pojia-doc
cp ../minis-pojia-complete-20261217/README.md .
cp ../minis-pojia-complete-20261217/TUTORIAL.md .
cp ../minis-pojia-complete-20261217/LICENSE .
cp ../minis-pojia-complete-20261217/docs/09-GitHub仓库与来源清单.md docs/ 2>/dev/null || (mkdir docs && cp ../minis-pojia-complete-20261217/docs/09-GitHub仓库与来源清单.md docs/)
git init && git add -A && git commit -m "破甲教程 v2.0"
git branch -M main
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git push -u origin main
```

---

## 四、GitHub 渲染注意

| 文件 | 大小 | 说明 |
|---|---|---|
| `TUTORIAL.md` | 180 KB | GitHub 正常渲染（上限约 512 KB） |
| `docs/附录-人格库全文-脱敏版.md` | 215 KB | 正常渲染 |
| `docs/00-…html` | 414 KB | 浏览器直接看 |
| `docs/00-…docx` | 126 KB | 下载后 Word 打开 |

如果 GitHub 页面加载慢，直接用 `docs/00-…html` 或 `docx`。

---

## 五、推送前检查

```bash
# 1) 真实 IP（排除 RFC 5737 / 内网 / 文档地址）
grep -rnE '([0-9]{1,3}\.){3}[0-9]{1,3}' . | grep -vE '203\.0\.113\.|127\.0\.0\.1|10\.10\.10\.5|192\.168\.|169\.254\.|100\.100\.|0\.0\.0\.0'
# 2) 凭据
grep -rniE 'wb2-|sk-|ghp_|api[_-]?key *= *["'\''][^<]' . | head
# 3) 域名关键词（替换成你自己的）
grep -rniE '<your-domain-keyword>|<your-key-prefix>' . | head
```

三条无输出即可推送。

---

## 六、常见问题

| 问题 | 解决 |
|---|---|
| `remote: Support for password authentication was removed` | 用 Personal Access Token 当密码 |
| `fatal: remote origin already exists` | `git remote set-url origin <新地址>` |
| 文件太大推不上去 | 单个文件 <100 MB 即可；本包最大 414 KB |
| 想改仓库名 | GitHub 网页 Settings → Rename，本地 `git remote set-url` |
| 想删仓库 | GitHub 网页 Settings → Danger Zone → Delete |
