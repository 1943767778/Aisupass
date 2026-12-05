import 'package:Aisupass/core/constants/app_links.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/features/update/data/services/apk_install_service.dart';
import 'package:Aisupass/features/update/data/services/update_download_service.dart';
import 'package:Aisupass/features/update/domain/models/app_update.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/apk_install_provider.dart';
import '../providers/update_download_provider.dart';
import '../providers/update_proxy_provider.dart';

/// 发现新版本时的提示弹窗。
///
/// 三条出路：跳转到 Releases 页手动下载、在应用内下载并安装（可走代理）、
/// 稍后再说。[AppUpdate.force] 为真时不提供「稍后再说」且不可点遮罩关闭。
Future<void> showUpdatePromptDialog(
  BuildContext context, {
  required AppUpdate update,
}) => showDialog<void>(
  context: context,
  barrierDismissible: !update.force,
  builder: (BuildContext dialogContext) => _UpdatePromptDialog(update: update),
);

class _UpdatePromptDialog extends HookConsumerWidget {
  const _UpdatePromptDialog({required this.update});

  final AppUpdate update;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final String notes = update.notes.trim().isEmpty
        ? l10n.updateNotesFallback
        : update.notes.trim();

    final ValueNotifier<bool> useProxy = useState<bool>(true);
    final ValueNotifier<int> progress = useState<int>(-1);
    final ValueNotifier<bool> busy = useState<bool>(false);
    final ValueNotifier<bool> testingProxy = useState<bool>(false);
    final String proxyPrefix = ref.watch(selectedUpdateProxyProvider);

    Future<void> openReleasePage() async {
      final Uri? uri = Uri.tryParse(
        update.releaseUrl.isEmpty ? AppLinks.releasesPage : update.releaseUrl,
      );
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }

    Future<void> updateInApp() async {
      if (busy.value) return;
      if (update.downloadUrl.isEmpty) {
        await openReleasePage();
        return;
      }
      busy.value = true;
      progress.value = -1;
      try {
        final UpdateDownloadService service =
            ref.read(updateDownloadServiceProvider);
        final String path = await service.download(
          url: update.downloadUrl,
          version: update.version,
          useProxy: useProxy.value,
          proxyPrefix: proxyPrefix,
          onProgress: (int percent) {
            if (!context.mounted) return;
            progress.value = percent;
          },
        );
        if (!context.mounted) return;

        final ApkInstallService installer = ref.read(apkInstallServiceProvider);
        if (!await installer.canInstallUnknownApps()) {
          await installer.openUnknownSourceSettings();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.updateNeedUnknownSource)),
          );
        } else {
          progress.value = 100;
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.updateInstalling)),
          );
          await installer.install(path);
        }
        if (context.mounted) Navigator.of(context).pop();
      } on Object {
        if (!context.mounted) return;
        busy.value = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.updateDownloadFailed)),
        );
      }
    }

    return AlertDialog(
      title: Text(l10n.updateAvailableTitle),
      content: SizedBox(
        width: 320.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.updateAvailableVersion(update.version),
              style: TextStyle(
                fontSize: 12.5.sp,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.updateNotesTitle,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Flexible(
              child: SingleChildScrollView(
                child: SelectableText(
                  notes,
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.6,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            if (busy.value) ...<Widget>[
              SizedBox(height: 12.h),
              LinearProgressIndicator(
                value: progress.value < 0 ? null : progress.value / 100,
              ),
              SizedBox(height: 4.h),
              Text(
                progress.value < 0
                    ? l10n.updateDownloading(0)
                    : l10n.updateDownloading(progress.value),
                style: TextStyle(
                  fontSize: 11.sp,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ] else
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: useProxy.value,
                      onChanged: (bool? value) =>
                          useProxy.value = value ?? false,
                      title: Text(
                        l10n.updateUseProxy,
                        style: TextStyle(fontSize: 12.5.sp),
                      ),
                      subtitle: Text(
                        l10n.updateUseProxyDesc,
                        style: TextStyle(fontSize: 10.5.sp),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    Row(
                      children: <Widget>[
                        TextButton.icon(
                          onPressed: testingProxy.value
                              ? null
                              : () async {
                                  testingProxy.value = true;
                                  try {
                                    await ref
                                        .read(pickFastestUpdateProxyProvider)();
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.updateProxyTestDone,
                                        ),
                                      ),
                                    );
                                  } on Object {
                                    // 测速失败时静默保留当前代理，下载仍会回退直链。
                                  } finally {
                                    testingProxy.value = false;
                                  }
                                },
                          icon: testingProxy.value
                              ? SizedBox(
                                  width: 12.sp,
                                  height: 12.sp,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.6,
                                  ),
                                )
                              : Icon(Icons.speed_rounded, size: 14.sp),
                          label: Text(
                            testingProxy.value
                                ? l10n.updateProxyTesting
                                : l10n.updateAutoSelectProxy,
                            style: TextStyle(fontSize: 11.5.sp),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l10n.updateProxyCurrent(proxyPrefix),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: <Widget>[
        if (!update.force)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.updateLater),
          ),
        TextButton(
          onPressed: openReleasePage,
          child: Text(l10n.updateOpenPage),
        ),
        FilledButton(
          onPressed: busy.value ? null : updateInApp,
          child: Text(l10n.updateInApp),
        ),
      ],
    );
  }
}
