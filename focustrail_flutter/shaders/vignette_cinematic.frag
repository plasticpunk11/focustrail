// FocusTrail 探索页写实地球 · A4 暗角（与参考 VignettePostShader 同式）
// 真源：参考项目 src/globe/shaders.ts:1899-1928：
//   vec2 uv = (vUv - 0.5) * uOffset;          // uOffset = 1.06
//   float vig = clamp(1.0 - dot(uv, uv) * uDarkness, 0.0, 1.0);
//   rgb *= mix(0.66, 1.0, vig);
// Flutter 无法跨图层做乘法后处理，故这里输出「等效压暗」的黑色叠加层：
//   dst * k  ==  srcOver(dst, black with alpha = 1 - k)，k = mix(0.66, 1.0, vig)
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
out vec4 fragColor;

uniform vec2 uSize;
uniform float uDarkness;
uniform float uOffset;
uniform float uOpacity;

void main() {
  vec2 uv = (FlutterFragCoord().xy / max(uSize, vec2(1.0)) - 0.5) * uOffset;
  float vig = clamp(1.0 - dot(uv, uv) * uDarkness, 0.0, 1.0);
  float alpha = clamp(1.0 - mix(0.66, 1.0, vig), 0.0, 1.0) * uOpacity;
  fragColor = vec4(0.0, 0.0, 0.0, alpha);
}
