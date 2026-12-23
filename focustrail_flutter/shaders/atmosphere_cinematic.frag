// FocusTrail 探索页写实地球 · A2 大气壳（内缘 1.012R / 外晕 1.15R 屏幕空间近似）
// 真源：参考 shaders.ts:852-991（内 FrontSide pow(1-ndv,3.6) / 外 BackSide pow(rim,4.2)，
// sunBias 昼 1.0 / 夜 0.24，Mie 金弧与前向散射）。Flutter 无多 pass，用射线撞击参数
// 解析出壳层高度，在球缘外侧做加色；地球盘内由 earth_cinematic.frag 的 Fresnel 负责。
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
out vec4 fragColor;

uniform vec2 uCenter;
uniform float uRadius;
uniform float uDistance;
uniform vec3 uCamRight;
uniform vec3 uCamUp;
uniform vec3 uCamForward;
uniform vec3 uSunDir;
uniform vec3 uAtmoInner;
uniform vec3 uAtmoOuter;
uniform vec3 uAtmoTwilight;
uniform float uStrength;
uniform float uNightWeight;

void main() {
  vec2 p = (FlutterFragCoord().xy - uCenter) / uRadius;
  p.y = -p.y;
  float camDist = max(uDistance, 1.001);
  float tanEdge = inversesqrt(max(camDist * camDist - 1.0, 1e-6));
  float pr = length(p);
  float t = pr * tanEdge; // tan(视线与相机轴夹角)
  float st = t * inversesqrt(1.0 + t * t);
  float impact = camDist * st; // 视线到球心的最近距离（以地球半径计）

  if (impact < 0.998) {
    fragColor = vec4(0.0); // 地球盘内交给地表 Fresnel
    return;
  }
  float h = impact - 1.0;
  if (h > 0.16) {
    fragColor = vec4(0.0);
    return;
  }

  vec3 rayDir = normalize(uCamRight * (p.x * tanEdge) + uCamUp * (p.y * tanEdge) - uCamForward);
  float tClose = -camDist * dot(uCamForward, rayDir);
  vec3 closest = normalize(uCamForward * camDist + rayDir * tClose);
  vec3 L = normalize(uSunDir);
  float sunDot = dot(closest, L);

  float dayW = smoothstep(-0.28, 0.30, sunDot);
  float nightDim = mix(0.24, 1.0, dayW); // 参考 sunBias：昼 1.0 / 夜 0.24

  float inner = exp(-h / 0.007);
  float outer = exp(-h / 0.042);
  float density = inner * 0.52 + outer * 0.34;

  vec3 col = mix(uAtmoOuter, uAtmoInner, clamp(inner, 0.0, 1.0));
  // Mie 前向散射：视线朝向太阳时的金色亮弧
  float mie = pow(max(dot(rayDir, L), 0.0), 8.0);
  col += uAtmoInner * mie * 0.75 * dayW;
  // 晨昏线暖弧
  float twi = exp(-pow(sunDot * 5.0, 2.0));
  col = mix(col, uAtmoTwilight * 1.08, twi * inner * 0.50);

  float gain = 0.42 * uStrength * mix(1.0, 0.55, uNightWeight);
  vec3 glow = col * density * gain * nightDim;
  float edge = 1.0 - smoothstep(0.125, 0.16, h);
  // 加色层：预乘 alpha
  fragColor = vec4(glow * edge, edge);
}
