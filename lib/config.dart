/// 课程统一数据集的仓库托管地址（红线允许的两类地址之一）。
/// 数据集随本仓库 dataset/ 目录提交，字段与实践指南冻结版本一致。
/// 本地联调（本地 HTTP 服务）时覆盖：
///   flutter run -d windows --dart-define=API_BASE=http://127.0.0.1:8000
const String apiBase = String.fromEnvironment(
  'API_BASE',
  defaultValue:
      'https://raw.githubusercontent.com/shale-orbit/11data_app/main/dataset',
);

/// 分页数据集每页条数（books_page1/2.json 各 18 条）。
const int pageSize = 18;
