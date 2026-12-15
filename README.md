# data_app

《移动软件应用开发》第十一课 · 实践作业十一：网络数据 + 三态列表 + 分页缓存。

## 功能

### 步骤一：网络请求与数据解析
- `http.get` + 8 秒超时，错误按 `socket / timeout / http / parse` 四类归类（`AppException`）。
- `Book` 七个字段，提供 `fromJson`（严格）与 `fromJsonSafe`（缺字段兜底）两套解析入口。
- 命令行验证脚本 `tool/net_probe.dart`，一次跑通正常、分页、空数组、404 与缺字段四种情况。

### 步骤二：三态列表与详情
- 加载中 / 错误 + 重试 / 空态三种界面状态齐全。
- 下拉刷新；点击卡片进入详情页，显示全部 7 个字段。
- `_future` 缓存在页面状态中，`build` 不发起请求，避免请求风暴。

### 步骤三：分页、缓存与关于页
- 列表滚动到底自动加载第二页（`books_page1/2.json` 各 18 条，合计 36 条）。
- 成功请求后写入应用文档目录 `books_cache.json`；冷启动先渲染缓存，再用网络结果覆盖（先旧后新）。
- 关于页：数据来源、虚构数据声明、缓存路径与条数、清空缓存。
- 演示入口（右上角 ⋮）：三态演示（空态 / 404）、数据链路验证（NET1）。

## 验收清单

### 步骤一：请求与解析
- [ ] `dart run tool/net_probe.dart` 输出 `books.json -> 200，36 条`、`books_page1.json -> 200，18 条`
- [ ] `empty.json -> 200，0 条（空数组）`，未被当作错误
- [ ] `no_such_file.json -> 失败：服务异常：HTTP 404`
- [ ] NET1 页「完整数据」严格/兜底都能解析出 7 个字段
- [ ] NET1 页「缺 5 个字段的数据」：严格版崩溃、兜底版正常解析（显示"佚名 / 未分类 / 0 / —"）
- [ ] 断网后请求提示"网络不可用，请检查网络连接"

### 步骤二：三态列表与详情
- [ ] 启动后经过加载态，显示 36 条图书卡片，首条 `b01 跨平台之路`
- [ ] 下拉刷新（或右上角刷新按钮）重新加载，条数不丢、不报错
- [ ] 点击卡片进入详情页，显示 id / title / category / author / rating / borrowCount / month 共 7 项
- [ ] ⋮ → 空态演示（empty.json）显示"暂时没有数据"，不是报错
- [ ] ⋮ → 错误态演示（404）显示错误提示与「重试」按钮
- [ ] 断网下拉刷新进入错误态，恢复网络后点「重试」列表恢复

### 步骤三：分页、缓存与关于页
- [ ] 滚到列表底部自动加载第二页，状态栏显示「已加载 36 条 · 第 2/2 页」
- [ ] `books_cache.json` 写入应用文档目录，内容含 `page=2`、36 条记录
- [ ] 断网冷启动仍立即显示上次 36 条，并有"当前为本地缓存数据"提示
- [ ] 关于页显示数据来源、虚构数据声明、缓存路径 / 条数 / 写入时间
- [ ] 关于页「清空缓存」后条数归 0，重开应用重新走网络加载

### 工程检查
- [ ] `flutter analyze` 无告警
- [ ] `flutter test` 全部通过
- [ ] `flutter build windows` 构建成功

## 运行

```powershell
flutter run -d windows
```

默认数据源为仓库托管的 GitHub raw 地址（见 `lib/config.dart`）。本地联调可覆盖：

```powershell
# 在 data_app/dataset 下启动本地服务
python -m http.server 8765 --bind 127.0.0.1

flutter run -d windows --dart-define=API_BASE=http://127.0.0.1:8765
```

构建与测试：

```powershell
flutter analyze
flutter test
flutter build windows
```

## 数据

`dataset/` 目录下的 `books.json`（36 条）与 `books_page1.json`、`books_page2.json`（各 18 条）为教学演示虚构数据，不对应真实馆藏或统计，请勿引用为事实。

## 目录

```
lib/
  config.dart                 数据源地址、每页条数
  models/book.dart            图书模型（严格 / 兜底解析）
  data/books_api.dart         请求、超时、错误分类、解析
  data/book_cache.dart        本地文件缓存（读 / 写 / 清空）
  pages/book_list_page.dart   三态列表 + 下拉刷新 + 分页 + 缓存
  pages/book_detail_page.dart 详情页
  pages/about_page.dart       关于页
  pages/net_probe_page.dart   数据链路验证页（NET1）
  widgets/status_views.dart   错误态 / 空态组件
tool/
  net_probe.dart              命令行验证请求与解析
```
