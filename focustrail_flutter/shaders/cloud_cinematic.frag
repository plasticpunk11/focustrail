// FocusTrail 探索页写实地球 · A2 独立云壳（1.016R）
// 真源：参考 shaders.ts:48-70 / 716-849 sampleClouds + sampleCirrus（3D 域扭曲、自阴影、
// 晨昏金/玫瑰、夜间城市底光）；Flutter 无多 pass，按全屏片元 + 透视射线-球求交实现。
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
out vec4 fragColor;

const float PI = 3.14159265359;
const float CLOUD_RADIUS = 1.016;

uniform vec2 uCenter;
uniform float uRadius;
uniform float uDistance;
uniform vec3 uCamRight;
uniform vec3 uCamUp;
uniform vec3 uCamForward;
uniform vec3 uSunDir;
uniform float uTime;
uniform float uOpacity;
uniform float uGlowOnly;
uniform float uAuroraEnabled;
uniform float uTerminatorEnabled;
uniform float uNightWeight;
uniform vec3 uCloudDay;
uniform vec3 uCloudShadow;
uniform vec3 uCloudTwilight;
uniform vec3 uCloudNight;
uniform vec3 uCityLightWarm;
uniform vec3 uAtmoInner;
uniform vec3 uAuroraLow;

uniform sampler2D uNightMap;
uniform sampler2D uDataMap;

float wrapU(float u) {
  return u - floor(u);
}

float hash31(vec3 p) {
  p = fract(p * vec3(0.1031, 0.1030, 0.0973));
  p += dot(p, p.yzx + 33.33);
  return fract((p.x + p.y) * p.z);
}

float vnoise3(vec3 p) {
  vec3 i = floor(p);
  vec3 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
  float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
  float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
  float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
  float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
  float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
  float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
  float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
  return mix(
      mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
      mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y),
      f.z);
}

// 4 octave fbm（每层交换轴，打散 value-noise 的轴向条纹），归一化到 0–1。
float fbm3(vec3 p) {
  float sum = 0.0;
  float amp = 0.55;
  for (int i = 0; i < 4; i++) {
    sum += amp * vnoise3(p);
    p = vec3(p.z, p.x, p.y) * 2.03 + 17.0;
    amp *= 0.5;
  }
  return sum / 1.03125;
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uCenter) / uRadius;
  p.y = -p.y; // 屏幕 y 向下 → 球面 y 向上
  float camDist = max(uDistance, 1.001);
  float tanEdge = inversesqrt(max(camDist * camDist - 1.0, 1e-6));
  vec3 rayDir = normalize(uCamRight * (p.x * tanEdge) + uCamUp * (p.y * tanEdge) - uCamForward);

  // 透视射线 × 1.016R 球壳
  float bq = 2.0 * camDist * dot(uCamForward, rayDir);
  float c = camDist * camDist - CLOUD_RADIUS * CLOUD_RADIUS;
  float disc = bq * bq - 4.0 * c;
  if (disc <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  float tHit = (-bq - sqrt(disc)) * 0.5;
  vec3 hit = uCamForward * camDist + rayDir * tHit;
  vec3 sp = normalize(hit);
  vec3 V = normalize(uCamForward * camDist - hit);
  vec3 L = normalize(uSunDir);

  // 球壳边缘柔化（避免硬切线）
  float impact = camDist * length(cross(rayDir, uCamForward));
  float shellFade = 1.0 - smoothstep(CLOUD_RADIUS - 0.010, CLOUD_RADIUS, impact);

  float lat = asin(clamp(sp.y, -1.0, 1.0));
  float lon = atan(-sp.z, sp.x);
  vec2 eqUv = vec2(wrapU((lon + PI) / (2.0 * PI)), 0.5 - lat / PI);

  // 3D 域扭曲积云 + 纬向带 + 卷云
  vec3 wind = vec3(uTime * 0.0035, 0.0, uTime * 0.0025);
  vec3 q = sp * 6.6 + wind;
  vec3 qr = vec3(q.z, q.x, q.y) * 1.13;
  float warp = vnoise3(qr * 1.45 + 5.0);
  vec3 qw = q + vec3(warp * 0.70);
  float base = fbm3(qw);
  float detail = vnoise3(qr * 3.9 + 23.0);
  float erode = vnoise3(qr * 7.7 + 41.0);
  float field = base * 0.70 + detail * 0.20 + erode * 0.10;
  float band = 0.74 + 0.26 * cos(lat * 7.3 + 0.7);
  // 窄过渡 + 高频侵蚀：撕开圆钝边缘，形成丝絮而不是软雾团
  float dens = smoothstep(0.575, 0.645, field * (0.92 + 0.20 * band));
  dens *= smoothstep(0.16, 0.44, base * 0.72 + erode * 0.28);
  // 高频二次侵蚀：把圆钝边缘啃出丝絮
  float erode2 = vnoise3(qr * 13.0 + 57.0);
  dens = clamp(dens - erode2 * 0.22, 0.0, 1.0);
  dens = smoothstep(0.0, 0.26, dens);
  // 卷云：经度拉长的丝带
  float cir = smoothstep(0.62, 0.84, fbm3(vec3(q.x * 0.70, q.y * 4.6, q.z * 0.70) + 9.0));
  dens = clamp(dens * 0.82 + cir * 0.22, 0.0, 1.0);

  // 自阴影：向太阳方向偏移后再采样密度（同时用作云底压暗）
  vec3 spSun = normalize(sp + L * 0.012);
  float baseSun = fbm3(spSun * 6.6 + wind + vec3(warp * 0.70));
  float relief = clamp(0.55 + 0.45 * (baseSun - base) * 2.6, 0.42, 1.12);

  float ndl = dot(sp, L);
  // day / fusion / night 三态：night 强制夜云，day 全亮
  float dayW = smoothstep(-0.16, 0.26, ndl);
  dayW = mix(1.0, dayW, uTerminatorEnabled);
  dayW = mix(dayW, 0.0, uNightWeight);
  vec3 lit = mix(uCloudShadow * 0.72, uCloudDay, smoothstep(-0.05, 0.35, ndl)) * mix(0.72, 1.0, relief);
  lit *= 0.86 + 0.28 * detail;
  vec3 col = mix(uCloudNight, lit, dayW);

  // 晨昏金 / 玫瑰边
  float twi = exp(-pow(ndl * 6.0, 2.0));
  float east = dot(cross(vec3(0.0, 1.0, 0.0), sp), L);
  float sunrise = smoothstep(-0.25, 0.25, east);
  col = mix(col, mix(uCloudTwilight, vec3(0.96, 0.62, 0.52), sunrise * 0.5), twi * 0.60 * dayW);

  // 夜间城市底光（NASA Black Marble 透云）
  vec3 cityRaw = texture(uNightMap, eqUv).rgb;
  float cityLum = dot(cityRaw, vec3(0.30, 0.52, 0.18));
  float land = texture(uDataMap, eqUv).g;
  float under = smoothstep(0.10, 0.55, cityLum) * (1.0 - dayW) * mix(0.25, 1.0, smoothstep(0.05, 0.5, land));
  col += uCityLightWarm * under * 0.55;

  // 极光地面反照的云顶反射
  float aur = exp(-pow((abs(sp.y) - 0.918) / 0.055, 2.0)) * uAuroraEnabled * (1.0 - dayW);
  col += mix(uAuroraLow, uCloudDay, 0.2) * aur * 0.18;

  // 球缘薄边
  float ndv = max(dot(sp, V), 0.0);
  float limb = pow(1.0 - ndv, 3.2);
  col += mix(uAtmoInner, uCloudDay, 0.45) * limb * 0.10 * (0.40 + 0.60 * dayW);

  // 夜间云半透明，保证城市灯透云可见（夜间底光由 uNightMap 反照补足）
  float nightAlpha = mix(1.0, 0.15, uNightWeight);
  float alpha = dens * 0.66 * uOpacity * shellFade * nightAlpha;
  alpha = clamp(alpha, 0.0, 0.55);

  if (uGlowOnly > 0.5) {
    vec3 glow = (uCityLightWarm * under * 1.6 +
                 mix(uAtmoInner, uCloudDay, 0.45) * limb * 0.35) * 2.0;
    fragColor = vec4(glow * alpha, alpha);
    return;
  }

  // Flutter 要求预乘 alpha
  fragColor = vec4(col * alpha, alpha);
}
