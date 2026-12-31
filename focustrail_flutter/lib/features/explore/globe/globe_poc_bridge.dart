/// 路线 C POC（dev-only）状态切换桥：把 `window.__globePoc.apply({...})`
/// 暴露给对拍/走查脚本，相机/太阳/时间/图层切换不 reload 页面。
///
/// 只在 `lib/dev/globe_scene_poc_main.dart` 引入，不进入产品路由。
library;

export 'globe_poc_bridge_web.dart'
    if (dart.library.io) 'globe_poc_bridge_stub.dart';
