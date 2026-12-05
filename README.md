# Bangumi 小组数据 · 月报归档

此仓库只保存准备公开的网站文件和部署配置，不包含原始数据库、采集缓存或实验工程。

## 当前结构

```text
public/
├─ index.html                         # 报告门户：最新一期 + 往期归档
├─ assets/
│  ├─ logo_riff.png                   # Bangumi Riff 字标
│  └─ bg_musume_2x.png                # Riff 看板娘 sprite
└─ reports/
   ├─ manifest.json                   # 报告索引
   ├─ anime-timeline-ranking.html     # 番剧评论 · 时间动态榜（专题）
   └─ 2026-11/
      └─ activity/
         └─ index.html               # 2026 年 11 月小组用户活跃度
```

`public/index.html` 是门户页，具体报告放在 `public/reports/` 下。每份报告都是自包含的独立 HTML，页面内嵌数据，不依赖服务端。

## Cloudflare 部署

继续使用现有 Workers 项目 `bangumi-topic-reports` 的 Connect GitHub 配置：

- 生产分支：`main`
- 根目录：仓库根目录
- Build command：留空
- Deploy command：`npm run deploy`

`wrangler.jsonc` 的静态资源目录是 `./public`，新增报告时不需要改 Cloudflare 配置。推送 `main` 后会自动部署。

## 更新已有报告

把原分析项目生成的 HTML 同步到对应路径：

```powershell
./update-report.ps1 `
  -SourcePath '../11月小组用户活跃度统计/codex-activity.html' `
  -Destination 'reports/2026-11/activity/index.html'
```

脚本只允许写入 `public/` 目录，并会校验复制后的文件哈希。复制完成后：

```powershell
git status
git diff --stat
git add public
git commit -m "Update 2026-11 activity report"
git push
```

## 新增一期报告

1. 在 `public/reports/YYYY-MM/<报告类型>/` 下放置 `index.html`。
2. 在 `public/reports/manifest.json` 增加一条记录。
3. 在 `public/index.html` 的往期归档和最新一期区域增加入口。
4. 本地打开检查后提交推送。

例如 2026 年 12 月的活跃度报告：

```powershell
./update-report.ps1 `
  -SourcePath '../11月小组用户活跃度统计/codex-activity.html' `
  -Destination 'reports/2026-12/activity/index.html'
```

## 本地预览与部署检查

```powershell
npm ci
npm run dev
npm run check:deploy
```

`npm run check:deploy` 只检查部署配置，不会发布线上网站。

## 公开范围

仓库与网站均公开，网页及其内嵌数据可被所有访客读取。不要放入原始数据库、登录信息、Cookie、缓存或未脱敏的中间数据。
