/// 检查更新失败的原因，展示层据此选文案。
enum UpdateCheckFailure {
  /// 更新接口未配置（当前直连仓库 Releases API，一般不会出现）。
  notConfigured,

  /// 请求超时或网络不可达。
  network,

  /// 响应不是 JSON 对象，或缺少 `tag_name`。
  invalidResponse,

  /// 仓库还没有发布任何 Release（GitHub 返回 404），按「已是最新」处理。
  noRelease,
}
