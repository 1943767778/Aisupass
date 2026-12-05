import 'package:Aisupass/features/ai/domain/enums/ai_api_type.dart';
import 'package:Aisupass/features/ai/domain/models/ai_config.dart';

/// 首次启动时种入的默认配置：DeepSeek 官网 API。
///
/// 它是一条**普通、可删除**的配置，不再是那种删不掉的内置项。
/// API Key 留空，用户填好自己的 Key 即可使用；地址与协议按官网公开信息写死。
const String defaultAiConfigId = 'default_deepseek';
const String defaultAiConfigName = 'DeepSeek 官网 API';
const String defaultAiConfigBaseUrl = 'https://api.deepseek.com';
const String defaultAiConfigModel = 'deepseek-chat';

/// 是否已种入过默认配置的标记键。删除默认配置后不会再次种入。
const String defaultAiConfigSeededKey = 'ai_default_config_seeded';

/// 组装默认 DeepSeek 配置：无 Key，OpenAI 兼容协议，参数走服务端默认。
AiConfig buildDefaultAiConfig() => const AiConfig(
  id: defaultAiConfigId,
  name: defaultAiConfigName,
  apiUrl: defaultAiConfigBaseUrl,
  apiKey: '',
  modelName: defaultAiConfigModel,
  maxToken: 0,
  temperature: -1,
  apiType: AiApiType.openai,
);
