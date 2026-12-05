/// 应用自身的开源信息。
class AppLinks {
  AppLinks._();

  /// 源码仓库地址（同时也是更新包发布位置）。
  static const String repository = 'https://github.com/1943767778/Aisupass';

  /// 仓库地址的展示文本，设置页副标题用。
  static const String repositoryDisplay = 'github.com/1943767778/Aisupass';

  /// 新建 Issue 页面地址，功能许愿入口用。
  static const String newIssue = '$repository/issues/new';

  /// Releases 页面地址，检查更新时「跳转到更新链接」用。
  static const String releasesPage = '$repository/releases';

  /// GitHub Releases API，检查更新拉最新发行版用。
  static const String releasesApi =
      'https://api.github.com/repos/1943767778/Aisupass/releases/latest';

  /// 默认 GitHub 加速代理：检查更新与下载都优先走它。
  static const String defaultProxyPrefix = 'https://ghgo.de5.net/';

  /// 可测速的代理候选；第一项即默认代理。
  ///
  /// 直连 `github.com` / `api.github.com` 在国内经常超时，全部候选都用
  /// 「前缀 + GitHub 原始链接」的形式拼接。任一代理失败都会回退直链。
  static const List<String> proxyCandidates = <String>[
    defaultProxyPrefix,
    'https://gh-proxy.com/',
    'https://ghfast.top/',
  ];

  /// 把 GitHub 链接转成代理地址；[prefix] 为空时用默认代理。
  static String proxied(String url, {String? prefix}) {
    final String chosen = (prefix ?? '').trim().isEmpty
        ? defaultProxyPrefix
        : prefix!.trim();
    return url.startsWith('http') ? '$chosen$url' : url;
  }

  /// 设置页「官网」行的图标：应用自身图标（彩色，无模糊滤镜版本）。
  static const String appIconAsset = 'assets/images/branding/app_icon_flat.svg';

  /// 设置页「开源地址」行的图标：GitHub 标记。
  static const String githubIconAsset = 'assets/images/icons/github.svg';

  /// 协议页可切换的文档；顺序与切换条一致，全部随包分发。
  static const List<String> licenseDocAssets = <String>[
    'LICENSE',
    'THIRD_PARTY_NOTICES.md',
    'LICENSES/Apache-2.0.txt',
    'LICENSES/GPL-2.0.txt',
  ];

  /// 第三方声明在 [licenseDocAssets] 中的下标。
  static const int thirdPartyNoticesDocIndex = 1;
}
