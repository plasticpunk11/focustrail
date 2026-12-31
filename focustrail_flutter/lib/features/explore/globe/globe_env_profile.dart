import 'package:flutter/foundation.dart';

/// 3.4 环境探测开关：默认开；`--dart-define=EXPLORE_GLOBE_ENV_PROBE=false`
/// 回退为「按正常环境处理」（不探测 WebGL2/软件渲染）。
const bool kExploreGlobeEnvProbe = bool.fromEnvironment(
  'EXPLORE_GLOBE_ENV_PROBE',
  defaultValue: true,
);

/// 3.4：运行环境画像（启动时探测一次）。
@immutable
class GlobeEnvironmentProfile {
  const GlobeEnvironmentProfile({
    this.webgl2 = true,
    this.softwareRenderer = false,
    this.renderer = '',
  });

  /// WebGL2 上下文是否可获得（非 Web 恒为 true，由引擎加载失败路径兜底）。
  final bool webgl2;

  /// 是否命中软件渲染器（SwiftShader / llvmpipe 等）。
  final bool softwareRenderer;

  /// 渲染器字符串（诊断用，可能为空）。
  final String renderer;

  @override
  String toString() =>
      'GlobeEnvironmentProfile(webgl2: $webgl2, software: $softwareRenderer, '
      'renderer: "$renderer")';
}

/// 3.4：环境探测结果对应的运行档位。
enum GlobeEnvFallback {
  /// 正常：DPR 上限 2 + 既有纹理分档。
  full,

  /// 软件渲染：DPR 压到 1（[kGlobeReducedDprCap]）+ low 纹理档；不新增视觉分支。
  reduced,

  /// 无 WebGL2：直接退 2D（复用现有 `_handleGlobeError` 的退化形态）。
  flat2D,
}

/// 软件渲染器判定关键词（小写子串匹配）。
const List<String> kSoftwareRendererMarkers = <String>[
  'swiftshader',
  'llvmpipe',
  'softpipe',
  'software',
  'microsoft basic render',
  'basic render driver',
];

/// 3.4：渲染器字符串是否像软件渲染（纯函数，便于单测）。
bool looksLikeSoftwareRenderer(String renderer) {
  final String lower = renderer.toLowerCase();
  if (lower.isEmpty) return false;
  for (final String marker in kSoftwareRendererMarkers) {
    if (lower.contains(marker)) return true;
  }
  return false;
}

/// 3.4：环境画像 → 运行档位（纯函数）。
///
/// 无 WebGL2 优先（直接 2D，不再尝试加载 3D）；软件渲染退 `reduced`。
GlobeEnvFallback resolveGlobeEnvFallback(GlobeEnvironmentProfile profile) {
  if (!profile.webgl2) return GlobeEnvFallback.flat2D;
  if (profile.softwareRenderer) return GlobeEnvFallback.reduced;
  return GlobeEnvFallback.full;
}
