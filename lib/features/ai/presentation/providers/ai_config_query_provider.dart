import 'package:Aisupass/core/storage/storage_providers.dart';
import 'package:Aisupass/features/ai/data/datasources/ai_config_action_datasource.dart';
import 'package:Aisupass/features/ai/data/datasources/ai_config_query_datasource.dart';
import 'package:Aisupass/features/ai/data/models/ai_config_dto.dart';
import 'package:Aisupass/features/ai/data/repositories/ai_config_query_repository_impl.dart';
import 'package:Aisupass/features/ai/domain/constants/default_ai_config.dart';
import 'package:Aisupass/features/ai/domain/models/ai_config.dart';
import 'package:Aisupass/features/ai/domain/repositories/ai_config_query_repository.dart';
import 'package:Aisupass/features/ai/domain/repositories/ai_model_query_repository.dart';
import 'package:Aisupass/features/ai/presentation/providers/ai_model_query_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ai_config_query_provider.g.dart';

/// AI 配置列表与当前启用项。
@immutable
class AiConfigState {
  const AiConfigState({required this.configs, required this.currentId});

  /// 全部配置，按存储顺序排列。
  final List<AiConfig> configs;

  /// 当前启用的配置 id，未设置时为空串。
  final String currentId;

  /// 当前启用的配置，未匹配到时回退到首项。
  AiConfig? get current {
    for (final AiConfig config in configs) {
      if (config.id == currentId) return config;
    }
    return configs.isEmpty ? null : configs.first;
  }

  /// 按 id 取配置，找不到返回 `null`。
  AiConfig? byId(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final AiConfig config in configs) {
      if (config.id == id) return config;
    }
    return null;
  }
}

/// AI 配置的只读数据源。
@riverpod
AiConfigQueryDatasource aiConfigQueryDatasource(Ref ref) {
  return AiConfigQueryDatasource(
    preferences: ref.watch(preferencesStoreProvider),
    secure: ref.watch(secureStoreProvider),
  );
}

/// AI 配置的查询仓储。
@riverpod
AiConfigQueryRepository aiConfigQueryRepository(Ref ref) {
  return AiConfigQueryRepositoryImpl(
    datasource: ref.watch(aiConfigQueryDatasourceProvider),
  );
}

/// 读取全部 AI 配置及当前启用项。
///
/// 只读，写操作统一走 `aiConfigActionsProvider`，写完后由写侧失效本 Provider。
@riverpod
Future<AiConfigState> aiConfig(Ref ref) async {
  final AiConfigQueryRepository repository = ref.watch(
    aiConfigQueryRepositoryProvider,
  );
  List<AiConfig> stored = await repository.loadAll();
  String storedId = await repository.readCurrentId();

  // 首次启动（从未种入过）落一条 DeepSeek 官网 API 默认配置。
  // 它是普通可删除配置，不是不可删的内置项；API Key 留空，由用户自行填写。
  final bool seeded = await ref
      .read(preferencesStoreProvider)
      .read<bool>(defaultAiConfigSeededKey, defaultValue: false);
  if (!seeded) {
    final AiConfigActionDatasource action = AiConfigActionDatasource(
      preferences: ref.read(preferencesStoreProvider),
      secure: ref.read(secureStoreProvider),
    );
    final AiConfigDto dto = AiConfigDto.fromEntity(buildDefaultAiConfig());
    await action.writeAll(<AiConfigDto>[dto]);
    await action.writeCurrentId(dto.id);
    await ref
        .read(preferencesStoreProvider)
        .write<bool>(defaultAiConfigSeededKey, true);
    stored = <AiConfig>[dto.toEntity()];
    storedId = dto.id;
  }

  final String currentId = stored.any(
    (AiConfig config) => config.id == storedId,
  )
      ? storedId
      : (stored.isEmpty ? '' : stored.first.id);
  return AiConfigState(configs: stored, currentId: currentId);
}

/// AI 是否可用（首页状态卡与底栏共用）。
///
/// 判定依据：当前配置能成功拉到模型列表即视为已激活，
/// 与配置编辑页的连通性检测同源，不额外发对话请求。
///
/// 用非 autoDispose 缓存结果，避免每次进入首页都请求一次；
/// 配置保存、切换、删除都会失效 [aiConfigProvider]，本 Provider 随之重算。
final FutureProvider<bool> aiStatusProvider = FutureProvider<bool>((
  Ref ref,
) async {
  try {
    // 仓储必须在第一个 await 之前取出：await 之后再用 ref 会命中已销毁的 Ref。
    final AiModelQueryRepository repository = ref.read(
      aiModelQueryRepositoryProvider,
    );
    final AiConfigState state = await ref.watch(aiConfigProvider.future);
    final AiConfig? config = state.current;
    if (config == null || config.apiUrl.trim().isEmpty) return false;

    await repository.fetchModels(config);
    return true;
  } catch (_) {
    // 地址、Key、网络任一环节失败都按未激活处理，交由用户去配置页修正。
    return false;
  }
});
