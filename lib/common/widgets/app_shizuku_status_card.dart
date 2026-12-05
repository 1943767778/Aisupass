import 'package:Aisupass/common/widgets/app_status_card.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/models/shizuku_status.dart';
import 'package:Aisupass/core/models/stellar_service_status.dart';
import 'package:Aisupass/core/providers/shizuku_provider.dart';
import 'package:Aisupass/core/providers/stellar_service_provider.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 首页 Shizuku 授权卡片。
///
/// Shizuku 负责「授权并拉起内置特权服务」，真正的命令执行仍走 Stellar 服务：
/// 这样终端能继续用 pty，不必为 Shizuku 另写一套没有回显与 SIGINT 的裸会话。
class AppShizukuStatusCard extends HookConsumerWidget {
  const AppShizukuStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isAndroidPlatform) return const SizedBox.shrink();

    final AppLocalizations l10n = context.l10n;
    final ColorScheme colors = context.colorScheme;
    final bool isDesktop = isDesktopPlatform;

    // 授权对话框在 Shizuku 里，回到前台时权限位可能已经变了。
    useEffect(() {
      final AppLifecycleListener listener = AppLifecycleListener(
        onResume: () => ref.invalidate(shizukuStatusProvider),
      );
      return listener.dispose;
    }, <Object?>[ref]);

    final AsyncValue<ShizukuStatus> statusAsync = ref.watch(
      shizukuStatusProvider,
    );
    final ShizukuStatus? status = statusAsync.value;
    final bool authorized =
        status?.serviceRunning == true && status?.granted == true;

    final AsyncValue<StellarServiceStatus> stellar = ref.watch(
      stellarServiceStatusProvider,
    );
    final bool stellarReady = stellar.value?.available ?? false;

    late final String subtitle;
    if (!statusAsync.hasValue) {
      subtitle = statusAsync.hasError
          ? l10n.shizukuStatusServiceNotRunning
          : l10n.shizukuStatusDetecting;
    } else if (!status!.serviceRunning) {
      subtitle = l10n.shizukuStatusServiceNotRunning;
    } else if (!status.granted) {
      subtitle = l10n.shizukuStatusNotGranted;
    } else {
      subtitle = l10n.shizukuStatusReady(status.uid);
    }

    final String hint = !authorized
        ? (status == null || status.serviceRunning
            ? l10n.shizukuGrantHint
            : l10n.shizukuNotInstalled)
        : l10n.shizukuAuthorizedHint;

    late final String actionLabel;
    late final IconData actionIcon;
    late final VoidCallback action;
    if (!authorized && (status == null || status.serviceRunning)) {
      actionLabel = l10n.shizukuGrantAction;
      actionIcon = Icons.key_rounded;
      action = () => ref.read(shizukuGrantProvider)();
    } else if (!authorized) {
      actionLabel = l10n.shizukuOpenApp;
      actionIcon = Icons.open_in_new_rounded;
      action = () => ref.read(shizukuOpenAppProvider)();
    } else {
      actionLabel = stellarReady
          ? l10n.stellarStopService
          : l10n.stellarStartService;
      actionIcon = stellarReady ? Icons.close_rounded : Icons.play_arrow_rounded;
      action = () => stellarReady
          ? ref.read(stellarLaunchProvider.notifier).stop()
          : ref.read(stellarLaunchProvider.notifier).start();
    }

    return AppStatusCard(
      title: l10n.shizukuCardTitle,
      subtitle: subtitle,
      icon: Icons.android_rounded,
      // 描边跟随「已授权」文案：uid 只是展示用的附加信息，
      // 探测失败时不该让已授权状态退化成未激活的灰卡。
      isActivated: authorized,
      isLoading: !statusAsync.hasValue,
      isRefreshing: statusAsync.isLoading,
      onRefresh: () => ref.invalidate(shizukuStatusProvider),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (hint != null)
            Text(
              hint,
              style: TextStyle(
                fontSize: isDesktop ? 11 : 11.sp,
                height: 1.35,
                color: colors.onSurfaceVariant.withValues(alpha: 0.8),
              ),
            ),
          SizedBox(height: isDesktop ? 8 : 8.h),
          SizedBox(
            height: isDesktop ? 36 : 36.h,
            child: OutlinedButton.icon(
              onPressed: action,
              icon: Icon(actionIcon, size: isDesktop ? 15 : 15.sp),
              label: Text(
                actionLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isDesktop ? 12.5 : 12.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.primary,
                side: BorderSide(color: colors.primary.withValues(alpha: 0.45)),
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(isDesktop ? 10 : 12.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
