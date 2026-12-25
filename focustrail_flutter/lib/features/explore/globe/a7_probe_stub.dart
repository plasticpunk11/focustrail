/// A7 QA probe 的非 Web 实现：编译期关闭，全部为空操作。
library;

const bool kA7ProbeEnabled = false;

void a7ProbePublish(Map<String, Object?> snapshot) {}

void a7ProbeEvent(Map<String, Object?> snapshot, String name) {}

void a7ProbeTimeline(List<Map<String, Object?>> timeline) {}
