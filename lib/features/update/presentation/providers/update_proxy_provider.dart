import 'package:Aisupass/core/constants/app_links.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 当前下载/检查更新使用的代理前缀；默认走用户指定的高速代理。
class SelectedUpdateProxy extends Notifier<String> {
  @override
  String build() => AppLinks.defaultProxyPrefix;

  void select(String prefix) => state = prefix;
}

final NotifierProvider<SelectedUpdateProxy, String> selectedUpdateProxyProvider =
    NotifierProvider<SelectedUpdateProxy, String>(SelectedUpdateProxy.new);

/// 「自动选择最快代理」：并发测速所有候选，选延迟最低的可用节点。
///
/// 探测用 `releases/latest` 的 302 跳转：只需要一个响应头，不下载附件，
/// 因此对节点和 GitHub 都几乎无负担。全部失败时保持默认代理不变。
final Provider<Future<String> Function()> pickFastestUpdateProxyProvider =
    Provider<Future<String> Function()>((Ref ref) {
  return () async {
    const String probe =
        'https://github.com/1943767778/Aisupass/releases/latest';
    final Dio dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 6),
      ),
    );

    final List<_ProbeResult> results = await Future.wait<_ProbeResult>([
      for (final String prefix in AppLinks.proxyCandidates)
        _probe(dio: dio, prefix: prefix, url: probe),
    ]);

    final List<_ProbeResult> usable = <_ProbeResult>[
      ...results.where((_ProbeResult item) => item.latencyMs != null),
    ]..sort(
      (_ProbeResult a, _ProbeResult b) => a.latencyMs! - b.latencyMs!,
    );
    if (usable.isEmpty) {
      return ref.read(selectedUpdateProxyProvider);
    }

    final String fastest = usable.first.prefix;
    ref.read(selectedUpdateProxyProvider.notifier).select(fastest);
    return fastest;
  };
});

Future<_ProbeResult> _probe({
  required Dio dio,
  required String prefix,
  required String url,
}) async {
  final Stopwatch watch = Stopwatch()..start();
  try {
    final Response<dynamic> response = await dio.get<dynamic>(
      AppLinks.proxied(url, prefix: prefix),
      options: Options(
        followRedirects: false,
        // 302 是预期结果，4xx/5xx 才视为不可用。
        validateStatus: (int? status) => status != null && status < 500,
      ),
    );
    watch.stop();
    if (response.statusCode != null && response.statusCode! < 400) {
      return _ProbeResult(prefix: prefix, latencyMs: watch.elapsedMilliseconds);
    }
  } on DioException {
    watch.stop();
  }
  return _ProbeResult(prefix: prefix, latencyMs: null);
}

class _ProbeResult {
  const _ProbeResult({required this.prefix, required this.latencyMs});

  final String prefix;
  final int? latencyMs;
}
