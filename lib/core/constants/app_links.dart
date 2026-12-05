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

  /// 应用内更新走 GitHub 下载代理时的前缀。
  ///
  /// 直连 `github.com` 在国内经常超时，这里用一个公开代理转发
  /// release 附件；下载失败时会自动回退到直链。
  static const String downloadProxyPrefix = 'https://gh-proxy.com/';

  /// 把 release 附件直链转成代理地址。
  static String proxied(String url) =>
      url.startsWith('http') ? '$downloadProxyPrefix$url' : url;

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
