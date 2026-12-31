/// 3.4 环境探测的非 Web 实现：没有浏览器 WebGL 概念，按正常环境处理
/// （原生 GPU 后端不可用时由引擎加载失败的既有退化路径兜底）。
library;

import 'globe_env_profile.dart';

GlobeEnvironmentProfile probeGlobeEnvironment() =>
    const GlobeEnvironmentProfile();
