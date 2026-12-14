# data_app

《移动软件应用开发》第十一课 · 实践作业十一：网络数据 + 三态列表 + 分页缓存。

## 功能

- 网络请求：`http.get` + 8 秒超时，错误按 `socket / timeout / http / parse` 四类归类（`AppException`）。
- 模型：`Book` 七个字段，`fromJson`（严格）与 `fromJsonSafe`（缺字段兜底）两套入口。
- 三态列表：加载中 / 错误 + 重试 / 空态；下拉刷新；点击卡片进详情页显示全部字段。
- 分页：列表滚动到底自动加载第二页（`books_page1/2.json` 各 18 条，合计 36 条）。
- 本地缓存：成功请求后写入应用文档目录 `books_cache.json`；冷启动先渲染缓存，再用网络结果覆盖（先旧后新）。
- 关于页：数据来源、虚构数据声明、AI 使用标注、缓存路径与清空缓存。
- 演示入口（右上角 ⋮）：三态演示（空态 / 404）、数据链路验证（NET1）。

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

`dataset/` 目录下的 `books.json`（36 条）与 `books_page1.json`、`books_page2.json`（各 18 条）为课程教学演示虚构数据，不对应真实馆藏或统计，请勿引用为事实。

## 目录

```
lib/
  config.dart              数据源地址、每页条数
  models/book.dart         图书模型（严格 / 兜底解析）
  data/books_api.dart      请求、超时、错误分类、解析
  data/book_cache.dart     本地文件缓存（读 / 写 / 清空）
  pages/book_list_page.dart   三态列表 + 下拉刷新 + 分页 + 缓存
  pages/book_detail_page.dart 详情页
  pages/about_page.dart       关于页
  pages/net_probe_page.dart   数据链路验证页（NET1）
  widgets/status_views.dart   错误态 / 空态组件
tool/
  net_probe.dart           命令行验证请求与解析
```
