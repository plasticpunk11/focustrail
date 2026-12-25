// FocusTrail 探索页写实地球 · A4 深空穹顶（银河 / 暗裂 / 星云 / 日冕）
// 真源：参考项目 src/globe/shaders.ts:1567-1647 createCosmosBackdropMaterial。
// 差异：参考用半径 68 的 BackSide 球体承载视差；这里按「无限远穹顶」用透视射线取方向，
// 只在相机朝向变化时改变（星场自转另由 space_background_painter 负责）。
// 颜色按 THREE.Color(hex) → linear 绑定；输出走与地表一致的 ACES 近似 + gamma。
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
uniform float uNightWeight;
uniform float uExposure;

uniform vec3 uBg;
uniform vec3 uTintA;
uniform vec3 uTintB;
uniform vec3 uMilkyWay;
uniform vec3 uMilkyWayCore;
uniform vec3 uSunGlowColor;
uniform float uSunGlowStrength;

// 参考 NOISE_3D_GLSL（hash31 / vnoise3 / fbm3），逐行一致。
float hash31(vec3 p) {
  p = fract(p * 0.1031);
  p += dot(p, p.zyx + 31.32);
  return fract((p.x + p.y) * p.z);
}

float vnoise3(vec3 p) {
  vec3 i = floor(p);
  vec3 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(
      mix(
          mix(hash31(i + vec3(0.0, 0.0, 0.0)), hash31(i + vec3(1.0, 0.0, 0.0)), f.x),
          mix(hash31(i + vec3(0.0, 1.0, 0.0)), hash31(i + vec3(1.0, 1.0, 0.0)), f.x),
          f.y),
      mix(
          mix(hash31(i + vec3(0.0, 0.0, 1.0)), hash31(i + vec3(1.0, 0.0, 1.0)), f.x),
          mix(hash31(i + vec3(0.0, 1.0, 1.0)), hash31(i + vec3(1.0, 1.0, 1.0)), f.x),
          f.y),
      f.z);
}

float fbm3(vec3 p) {
  float v = 0.0;
  float a = 0.52;
  mat3 m = mat3(
      0.00,  0.80,  0.60,
     -0.80,  0.36, -0.48,
     -0.60, -0.48,  0.64);
  for (int i = 0; i < 4; i++) {
    v += a * vnoise3(p);
    p = m * p * 2.06;
    a *= 0.49;
  }
  return v;
}

vec3 srgbOetf(vec3 c) {
  vec3 low = c * 12.92;
  vec3 high = 1.055 * pow(max(c, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055;
  return mix(low, high, step(vec3(0.0031308), c));
}

// three.js src/renderers/shaders/ShaderChunk/tonemapping_pars_fragment.glsl.js
vec3 rrtAndOdtFit(vec3 v) {
  vec3 a = v * (v + 0.0245786) - 0.000090537;
  vec3 b = v * (0.983729 * v + 0.4329510) + 0.238081;
  return a / b;
}

vec3 threeAces(vec3 color) {
  const mat3 inputMat = mat3(
      0.59719, 0.07600, 0.02840,
      0.35458, 0.90834, 0.13383,
      0.04823, 0.01566, 0.83777);
  const mat3 outputMat = mat3(
      1.60475, -0.10208, -0.00327,
      -0.53108, 1.10813, -0.07276,
      -0.07367, -0.00605, 1.07602);
  color = inputMat * color;
  color = rrtAndOdtFit(color);
  color = outputMat * color;
  return clamp(color, 0.0, 1.0);
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uCenter) / uRadius;
  p.y = -p.y;
  float camDist = max(uDistance, 1.001);
  float tanEdge = inversesqrt(max(camDist * camDist - 1.0, 1e-6));
  vec2 camXY = p * tanEdge;
  vec3 d = normalize(uCamRight * camXY.x + uCamUp * camXY.y - uCamForward);

  // Deep nebula clouds
  float band1 = pow(max(0.0, dot(d, normalize(vec3(0.55, 0.30, -0.78)))), 2.8);
  float band2 = pow(max(0.0, dot(d, normalize(vec3(-0.62, -0.22, -0.70)))), 3.2);
  float nebNoise = fbm3(d * 2.8 + vec3(0.4, 2.1, -1.7));

  // Inclined rich Milky Way galactic band with dark molecular dust rifts
  vec3 galNormal = normalize(vec3(0.38, 0.80, -0.46));
  float planeDist = abs(dot(d, galNormal));
  float milkyMask = exp(-planeDist * planeDist * 13.0);
  float mwCloud = fbm3(d * 4.5 + vec3(1.1, 0.4, 2.3));
  float mwWarp = fbm3(d * 8.2 + vec3(mwCloud * 1.4, -mwCloud * 1.1, 0.8));
  // Dark Great Rift running along the central plane
  float dustRift = exp(-planeDist * planeDist * 120.0) * smoothstep(0.40, 0.72, mwWarp);
  float milky = milkyMask * smoothstep(0.28, 0.82, mwCloud) * (1.0 - dustRift * 0.68);

  // Warm galactic core concentration in one sector
  vec3 coreDir = normalize(vec3(-0.74, 0.16, -0.65));
  float coreGlow = pow(max(0.0, dot(d, coreDir)), 5.5) * milkyMask * (0.65 + 0.55 * mwCloud);

  vec3 col = uBg;
  col += uTintA * band1 * (0.28 + 0.34 * nebNoise);
  col += uTintB * band2 * (0.26 + 0.32 * nebNoise);
  col += uMilkyWay * milky * 0.82;
  col += uMilkyWayCore * coreGlow * 0.95;

  // Subtle distant Sun disc & optical corona glow (attenuated in Full Night mode)
  float sunCos = max(0.0, dot(d, normalize(uSunDir)));
  float sunCorona = pow(sunCos, 16.0) * 0.34 + pow(sunCos, 180.0) * 0.85;
  float sunDisc = smoothstep(0.9986, 0.9996, sunCos) * 1.5;
  col += uSunGlowColor * (sunCorona + sunDisc) * uSunGlowStrength * (1.0 - uNightWeight * 0.85);

  // 参考 OutputPass：three.js ACESFilmicToneMapping（矩阵版 + RRTAndODTFit）。
  // 与地表使用的 Narkowicz 近似不同，矩阵版在 v≈0 处输出负值并被 clamp 为 0，
  // 深空因此是**纯黑**（A4 首轮用 Narkowicz 得到 9/255 的灰雾，与 hw-v2 不符）。
  col = threeAces(col * (uExposure / 0.6));
  // 参考 OutputPass 用精确 sRGB OETF（含 0.0031308 以下线性段），
  // 而非 2.2 gamma：黑位因此压到 ~1–5/255（A4 二轮用 2.2 仍留 13/255 的蓝雾）。
  col = srgbOetf(clamp(col, 0.0, 1.0));
  fragColor = vec4(col, 1.0);
}
