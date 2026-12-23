// FocusTrail 探索页写实地球 · A3 行星带（全屏片元，逐像素射线 × 环平面）
// 真源：参考 shaders.ts:1168-1278（ribbonA/B/C + gossamer + fineGrain +
// azimuthBreath + 行进 glint）与 PLANET_SHADOW_GLSL（shaders.ts:74-89）。
// 与 B2 的 52×144 顶点网格相比：径向/角向不再量化，遮挡与阴影逐像素计算，
// 不再出现「球缘硬切线 + 远/近半断口」。
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
out vec4 fragColor;

const float PI = 3.14159265359;

uniform vec2 uCenter;
uniform float uRadius;
uniform float uDistance;
uniform vec3 uCamRight;
uniform vec3 uCamUp;
uniform vec3 uCamForward;
uniform vec3 uSunDir;
uniform float uTime;
uniform float uOpacity;
uniform float uRingDensity;
uniform float uInnerRadius;
uniform float uOuterRadius;
uniform float uPlanetRadius;
uniform float uTerminatorEnabled;
uniform float uNightWeight;
uniform float uHalf; // 0 = far（地球之前）、1 = near（地球之后）
uniform vec3 uRingTilt; // Euler(0.26, 0.14, -0.34)
uniform vec3 uInnerColor;
uniform vec3 uOuterColor;
uniform vec3 uAccentColor;
uniform vec3 uTwilightWarm;

// Three.js `Euler(x, y, z, 'XYZ')` → Matrix4.makeRotationFromEuler，与
// globe_controller.dart 的 Vec3.applyEulerXyz 逐项一致。
vec3 eulerRotate(vec3 v, vec3 r) {
  float a = cos(r.x), b = sin(r.x);
  float c = cos(r.y), d = sin(r.y);
  float e = cos(r.z), f = sin(r.z);
  float m00 = c * e, m01 = -c * f, m02 = d;
  float m10 = a * f + b * e * d, m11 = a * e - b * f * d, m12 = -b * c;
  float m20 = b * f - a * e * d, m21 = b * e + a * f * d, m22 = a * c;
  return vec3(
      m00 * v.x + m01 * v.y + m02 * v.z,
      m10 * v.x + m11 * v.y + m12 * v.z,
      m20 * v.x + m21 * v.y + m22 * v.z);
}

// 旋转矩阵的转置 = 逆（把世界坐标还原到环平面局部系）。
vec3 eulerRotateInverse(vec3 v, vec3 r) {
  float a = cos(r.x), b = sin(r.x);
  float c = cos(r.y), d = sin(r.y);
  float e = cos(r.z), f = sin(r.z);
  float m00 = c * e, m01 = -c * f, m02 = d;
  float m10 = a * f + b * e * d, m11 = a * e - b * f * d, m12 = -b * c;
  float m20 = b * f - a * e * d, m21 = b * e + a * f * d, m22 = a * c;
  return vec3(
      m00 * v.x + m10 * v.y + m20 * v.z,
      m01 * v.x + m11 * v.y + m21 * v.z,
      m02 * v.x + m12 * v.y + m22 * v.z);
}

// 参考 PLANET_SHADOW_GLSL：返回 vec2(本影衰减 0..1, 半影琥珀折射唇 0..1)。
vec2 computeEarthShadow(vec3 worldPos, vec3 sunDir, float radius) {
  vec3 L = normalize(sunDir);
  float proj = dot(worldPos, L);
  if (proj >= 0.0) {
    return vec2(1.0, 0.0);
  }
  float distToAxis = length(worldPos - L * proj);
  float coneExpand = (-proj) * 0.018;
  float umbraEdge = radius * 0.965 + coneExpand * 0.4;
  float penumbraEdge = radius * 1.075 + coneExpand;
  float shadow = smoothstep(umbraEdge, penumbraEdge, distToAxis);
  float lip = exp(-pow((distToAxis - (umbraEdge + penumbraEdge) * 0.5) /
                           (radius * 0.045),
                       2.0));
  return vec2(shadow, lip * (1.0 - shadow * 0.65));
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uCenter) / uRadius;
  p.y = -p.y;
  float camDist = max(uDistance, 1.001);
  float tanEdge = inversesqrt(max(camDist * camDist - 1.0, 1e-6));
  vec3 dir = normalize(
      uCamRight * (p.x * tanEdge) + uCamUp * (p.y * tanEdge) - uCamForward);
  vec3 eye = uCamForward * camDist;

  // 透视射线 × 环平面（过球心，法线 = 倾斜后的 +Y）
  vec3 planeN = eulerRotate(vec3(0.0, 1.0, 0.0), uRingTilt);
  float denom = dot(dir, planeN);
  if (abs(denom) < 1e-4) {
    fragColor = vec4(0.0);
    return;
  }
  float t = -dot(eye, planeN) / denom;
  if (t <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  vec3 P = eye + dir * t;
  float r = length(P);
  float span = max(uOuterRadius - uInnerRadius, 1e-4);
  float rT = (r - uInnerRadius) / span;
  if (rT < 0.0 || rT > 1.0) {
    fragColor = vec4(0.0);
    return;
  }

  // 远/近半：以过球心、垂直视线的平面拆分；远半在地球之前画，近半在地球之后画。
  float side = dot(P, uCamForward);
  if (uHalf > 0.5 && side <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  if (uHalf < 0.5 && side > 0.0) {
    fragColor = vec4(0.0);
    return;
  }

  // 逐像素地球遮挡：射线先穿过地球则该环点不可见（替代 B2 的单元中心剔除）
  float bq = dot(dir, eye);
  float cE = dot(eye, eye) - uPlanetRadius * uPlanetRadius;
  float discE = bq * bq - cE;
  if (discE > 0.0) {
    float tE = -bq - sqrt(discE);
    if (tE > 0.0 && tE < t) {
      fragColor = vec4(0.0);
      return;
    }
  }

  // 参考里 uv.y = atan2(y, x) / 2π + 0.5，片元再取 theta = uv.y * 2π，
  // 即 theta = 几何角 + π；几何在 rotateX(-90°) 后为 (r cosA, 0, -r sinA)。
  vec3 local = eulerRotateInverse(P, uRingTilt);
  float theta = atan(-local.z, local.x) + PI;

  float innerFade = smoothstep(0.0, 0.22, rT);
  float outerFade = smoothstep(1.0, 0.72, rT);
  float ribbonA = exp(-pow((rT - 0.30) / 0.085, 2.0)) * 0.42;
  float ribbonB = exp(-pow((rT - 0.54) / 0.068, 2.0)) * 0.78;
  float ribbonC = exp(-pow((rT - 0.76) / 0.052, 2.0)) * 0.34;
  float gossamer =
      smoothstep(0.08, 0.45, rT) * (1.0 - smoothstep(0.55, 0.96, rT)) * 0.14;
  float fineGrain =
      0.86 + 0.10 * sin(rT * 72.0) + 0.04 * cos(rT * 138.0 + 0.9);
  float azimuthBreath =
      0.48 + 0.52 * pow(sin(theta + 0.65) * 0.5 + 0.5, 0.85);
  float opticalDepth =
      (ribbonA + ribbonB + ribbonC + gossamer) * fineGrain * innerFade * outerFade;
  if (opticalDepth < 0.008) {
    fragColor = vec4(0.0);
    return;
  }

  // 行进 glint：像刷金的细针，随方位缓慢移动
  float sparklePhase = abs(fract(theta / (2.0 * PI) - uTime * 0.016) - 0.5);
  float glintWave = exp(-sparklePhase * 52.0) * 0.22;

  vec2 sh = computeEarthShadow(P, uSunDir, uPlanetRadius);
  float effShadow = mix(
      mix(1.0, mix(0.22, 1.0, sh.x), uTerminatorEnabled), 0.70, uNightWeight);

  vec3 col = mix(uInnerColor, uOuterColor, smoothstep(0.18, 0.84, rT));
  col = mix(col, uAccentColor, clamp(glintWave + ribbonB * 0.16, 0.0, 1.0));
  col = mix(col, uTwilightWarm * 0.95,
            sh.y * 0.28 * uTerminatorEnabled * (1.0 - uNightWeight));

  // 参考经 ACESFilmic + 1.06 曝光输出；这里做同式近似，否则线性色直接当 sRGB 会整体发灰
  col *= 1.06;
  col = (col * (2.51 * col + 0.03)) / (col * (2.43 * col + 0.59) + 0.14);
  col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));

  float alpha =
      opticalDepth * azimuthBreath * (uOpacity * 0.48) * uRingDensity * effShadow;
  if (alpha < 0.003) {
    fragColor = vec4(0.0);
    return;
  }
  alpha = clamp(alpha, 0.0, 0.26);
  // Flutter 要求预乘 alpha
  fragColor = vec4(col * alpha, alpha);
}
