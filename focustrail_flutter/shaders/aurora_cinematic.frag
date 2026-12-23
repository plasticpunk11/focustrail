// FocusTrail 探索页写实地球 · A3 极光（全屏片元，磁坐标单交点表面式）
// 真源：参考 shaders.ts:994-1165 createAuroraMaterial（6 条折叠偶极帘幕、
// fbm3 域扭曲细射线、四色光谱、亚暴行波、夜半球与球缘增强）+ GlobeViewport.tsx:552-589
// （tiltGroup 0.09/0/0.20、spin 0.020 rad/s、baseRadius 1.018、3 北 3 南）。
//
// 与参考的差异：Flutter 标准 FragmentProgram 没有顶点着色器，画不出 224×18 折面。
// 这里在 1.018–1.183R 的极光壳里沿视线取样，但**只取最强的一次带内命中**（表面式），
// 不做体积累加——累加会让掠射路径把整片极盖叠成横条/绿雾。
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
out vec4 fragColor;

const float PI = 3.14159265359;
const float R_BASE = 1.018;
const float R_OUTER = 1.019 + 0.165;
const float BAND_W = 0.014; // 帘幕纬度半宽（rad）≈0.8°
const int STEPS = 32; // 16 步时 max 取样在掠射处出现折线锯齿

uniform vec2 uCenter;
uniform float uRadius;
uniform float uDistance;
uniform vec3 uCamRight;
uniform vec3 uCamUp;
uniform vec3 uCamForward;
uniform vec3 uSunDir;
uniform float uTime;
uniform float uOpacity;
uniform float uTerminatorEnabled;
uniform float uNightWeight;
uniform float uGlowOnly;
uniform vec3 uAuroraTilt; // Euler(0.09, 0, 0.20)
uniform float uAuroraSpin; // elapsed * 0.020
uniform vec3 uColorEdge;
uniform vec3 uColorLow;
uniform vec3 uColorMid;
uniform vec3 uColorHigh;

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

// Three.js Euler XYZ 旋转（与 globe_controller.dart Vec3.applyEulerXyz 一致）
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

vec3 toAuroraLocal(vec3 w) {
  vec3 a = eulerRotateInverse(w, uAuroraTilt);
  float c = cos(uAuroraSpin), s = sin(uAuroraSpin);
  return vec3(c * a.x - s * a.z, a.y, s * a.x + c * a.z);
}

vec3 fromAuroraLocal(vec3 l) {
  float c = cos(uAuroraSpin), s = sin(uAuroraSpin);
  vec3 spun = vec3(c * l.x + s * l.z, l.y, -s * l.x + c * l.z);
  return eulerRotate(spun, uAuroraTilt);
}

// 参考 createAuroraOvalGeometry 的折叠 S 曲线
float curtainWobble(float ang, float wave, float seed) {
  return sin(ang * 2.0 + seed) * wave +
      cos(ang * 4.0 - seed * 1.4) * (wave * 0.58) +
      sin(ang * 7.0 + seed * 2.3) * (wave * 0.34) +
      cos(ang * 11.0 - seed * 0.9) * (wave * 0.16);
}

vec3 auroraSpectrum(float v) {
  vec3 col = mix(uColorEdge, uColorLow, smoothstep(0.02, 0.17, v));
  col = mix(col, uColorMid, smoothstep(0.28, 0.56, v));
  return mix(col, uColorHigh, smoothstep(0.52, 0.94, v));
}

// 参考 OutputPass：ACESFilmic + 1.06 曝光 + gamma；末尾补回一点饱和度
vec3 auroraOutput(vec3 c) {
  // 曝光压到 0.62：参考的 OutputPass 作用在整帧线性值上，逐层套 1.06 会把
  // 极光的高 alpha 部分直接推过 ACES 肩部，绿色被漂成白灰
  c *= 0.62;
  c = (c * (2.51 * c + 0.03)) / (c * (2.43 * c + 0.59) + 0.14);
  c = pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2));
  return mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, 1.45);
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uCenter) / uRadius;
  p.y = -p.y;
  float camDist = max(uDistance, 1.001);
  float tanEdge = inversesqrt(max(camDist * camDist - 1.0, 1e-6));
  vec3 dir = normalize(
      uCamRight * (p.x * tanEdge) + uCamUp * (p.y * tanEdge) - uCamForward);
  vec3 eye = uCamForward * camDist;

  float bq = dot(dir, eye);
  float eyeLen2 = dot(eye, eye);

  float discOut = bq * bq - (eyeLen2 - R_OUTER * R_OUTER);
  if (discOut <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  float sqOut = sqrt(discOut);
  float t0 = max(-bq - sqOut, 0.0);
  float t1 = -bq + sqOut;
  if (t1 <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }

  float discIn = bq * bq - (eyeLen2 - R_BASE * R_BASE);
  float tIn0 = -bq - sqrt(max(discIn, 0.0));
  float tIn1 = -bq + sqrt(max(discIn, 0.0));
  float discE = bq * bq - (eyeLen2 - 1.0);
  float tE = discE > 0.0 ? -bq - sqrt(discE) : -1.0;

  // 可见段：射线先撞地球时只剩「地球前方」这一段；未撞地球时前后两段都可见。
  float segA0 = t0;
  float segALen;
  float segB0 = 0.0;
  float segBLen = 0.0;
  bool twoSeg = false;
  if (tE > 0.0) {
    segALen = max(min(tIn0, tE) - t0, 0.0);
  } else if (discIn > 0.0 && tIn1 > 0.0) {
    segALen = max(tIn0 - t0, 0.0);
    segB0 = max(tIn1, 0.0);
    segBLen = max(t1 - segB0, 0.0);
    twoSeg = true;
  } else {
    segALen = t1 - t0;
  }
  if (segALen <= 0.0 && (!twoSeg || segBLen <= 0.0)) {
    fragColor = vec4(0.0);
    return;
  }

  // 表面式：只保留最强的一次带内命中（不做沿视线的体积累加）
  float bestBand = 0.0;
  float bestWide = 0.0;
  float bestV = 0.0;
  float bestLat = 0.0;
  float bestAng = 0.0;
  float bestSeed = 0.0;
  vec3 bestWorld = vec3(0.0, 1.0, 0.0);

  for (int i = 0; i < STEPS; i++) {
    float f = (float(i) + 0.5) / float(STEPS);
    float tt;
    if (twoSeg && f >= 0.5) {
      tt = segB0 + (f * 2.0 - 1.0) * segBLen;
    } else if (twoSeg) {
      tt = segA0 + f * 2.0 * segALen;
    } else {
      tt = segA0 + f * segALen;
    }
    vec3 q = eye + dir * tt;
    float rq = length(q);
    if (rq < R_BASE) continue;

    vec3 md = toAuroraLocal(q / rq);
    float latS = asin(clamp(md.y, -1.0, 1.0));
    float angS = atan(md.z, md.x);
    float sgn = latS >= 0.0 ? 1.0 : -1.0;

    for (int b = 0; b < 3; b++) {
      float latC = b == 0
          ? (sgn > 0.0 ? 70.0 : -69.5)
          : (b == 1 ? (sgn > 0.0 ? 66.8 : -66.0)
                    : (sgn > 0.0 ? 63.6 : -63.0));
      float hgt = b == 0
          ? (sgn > 0.0 ? 0.165 : 0.155)
          : (b == 1 ? (sgn > 0.0 ? 0.135 : 0.125)
                    : (sgn > 0.0 ? 0.105 : 0.095));
      float wav = b == 0
          ? (sgn > 0.0 ? 0.048 : 0.046)
          : (b == 1 ? (sgn > 0.0 ? 0.056 : 0.052)
                    : (sgn > 0.0 ? 0.042 : 0.038));
      float sd = b == 0
          ? (sgn > 0.0 ? 0.4 : 1.7)
          : (b == 1 ? (sgn > 0.0 ? 2.3 : 3.6)
                    : (sgn > 0.0 ? 4.1 : 5.5));
      float v = (rq - R_BASE) / hgt;
      if (v < 0.0 || v > 1.0) continue;
      float w = curtainWobble(angS, wav, sd);
      float effLat = latC * PI / 180.0 + (latC >= 0.0 ? w : -w);
      float dLat = (latS - effLat) / BAND_W;
      float band = exp(-dLat * dLat);
      // 4 倍宽的同一层帘幕 = 参考里那层柔和的绿色光幕（UnrealBloom 的宽光晕近似）
      float wide = exp(-dLat * dLat * 0.1111) * 0.55;
      // 参考 vGrad：下缘锐亮 + 上缘丝状淡出
      float vGrad = smoothstep(0.0, 0.09, v) * pow(max(1.0 - v, 0.0), 1.45);
      bestWide = max(bestWide, wide * vGrad);
      if (band < 0.004) continue;
      float wv = band * vGrad;
      if (wv > bestBand) {
        bestBand = wv;
        bestV = v;
        bestLat = latS;
        bestAng = angS;
        bestSeed = sd;
        bestWorld = q;
      }
    }
  }
  if (bestBand < 1e-4) {
    fragColor = vec4(0.0);
    return;
  }

  // 帘幕面法线 ≈ 当地「北向」；切线视角保持亮度，正面俯视压暗（否则整片极盖是绿雾）
  vec3 localN = vec3(-sin(bestLat) * cos(bestAng), cos(bestLat),
                     -sin(bestLat) * sin(bestAng));
  vec3 n = fromAuroraLocal(localN);
  vec3 V = normalize(eye - bestWorld);
  float viewDot = abs(dot(n, V));
  // 参考正面帘幕是整片发亮的，只在极正面略压；压得太狠会只剩球缘几条细带
  float faceFade = mix(0.26, 1.0, smoothstep(0.12, 0.70, 1.0 - viewDot));
  float limbBoost = 0.78 + 0.65 * (1.0 - viewDot);

  float ndl = dot(normalize(bestWorld), normalize(uSunDir));
  float nightBoost = mix(
      mix(0.85, mix(1.30, 0.16, smoothstep(-0.18, 0.36, ndl)),
          uTerminatorEnabled),
      1.25, uNightWeight);

  // 逐像素细射线 / 亚暴行波 / 弧段遮罩（参考 shaders.ts:1125-1137）
  vec3 circ = vec3(cos(bestAng), sin(bestAng), bestSeed * 0.45);
  float warp = fbm3(circ * 2.5 + vec3(uTime * 0.11, -uTime * 0.08, 0.0));
  float fineRays = fbm3(vec3(cos(bestAng) * 14.0, sin(bestAng) * 14.0,
                             uTime * 0.18 + warp * 3.1));
  float microRays = vnoise3(vec3(cos(bestAng) * 32.0, sin(bestAng) * 32.0,
                                 uTime * 0.26 + warp * 2.0));
  float streaks = smoothstep(0.24, 0.78, fineRays) *
      (0.55 + 0.45 * smoothstep(0.12, 0.72, microRays));
  // 低频调制：让细射线成簇，避免球缘出现整齐的「条形码」
  streaks *= 0.88 + 0.12 * smoothstep(0.25, 0.75, fbm3(circ * 6.5 + 3.1));
  float substorm =
      0.58 + 0.55 * pow(0.5 + 0.5 * sin(bestAng * 2.0 - uTime * 0.65 + bestSeed),
                        2.8);
  float arcMask = smoothstep(
      0.26, 0.70, fbm3(circ * 1.5 + vec3(0.0, uTime * 0.045, 1.3)));
  // 沿弧段的明暗分段，避免整圈均匀发绿
  arcMask *= 0.86 + 0.14 * smoothstep(0.2, 0.8, fbm3(circ * 4.2 + 7.0));

  // 下缘 hot edge 的颜色增强（参考 col *= 1 + baseBright*0.85*substorm）
  float baseBright =
      smoothstep(0.03, 0.12, bestV) * smoothstep(0.28, 0.10, bestV);

  // 帘幕谱（下缘增亮收窄；×1.85 会把亮核推进 ACES 白区，帘幕变白灯管）
  vec3 colR = auroraOutput(auroraSpectrum(clamp(bestV, 0.0, 1.0)) *
      (1.0 + baseBright * 0.35 * substorm));
  // 光幕谱：同一帘幕偏内侧（低 v）→ 参考里那片柔和的青绿，不是灰紫
  vec3 colV = auroraOutput(auroraSpectrum(clamp(bestV * 0.42, 0.0, 1.0)));

  float gate = arcMask * substorm * nightBoost * faceFade * uOpacity;
  // 细齿只做纹理、不主导 alpha：参考的帘幕是半透明丝绢面，不是肋条
  float aRibbon = bestBand * (0.62 + 0.38 * streaks) * limbBoost * gate * 0.46;
  float aVeil = bestWide * (0.50 + 0.50 * streaks) * gate * 0.26;
  float alpha = aRibbon + aVeil;
  if (alpha < 0.004) {
    fragColor = vec4(0.0);
    return;
  }
  alpha = min(alpha, 0.50);
  // 两部分各自预乘后再相加（光幕是独立的一层，不跟着帘幕谱变紫）
  vec3 rgb = colR * aRibbon + colV * aVeil;
  rgb = min(rgb, vec3(alpha));

  if (uGlowOnly > 0.5) {
    // 只让真正的亮核发光：门槛放高、增益压低，避免极冠处压缩成星芒
    float hot = pow(smoothstep(0.30, 0.92, aRibbon), 1.4);
    fragColor = vec4(colR * hot * 0.55, hot * 0.6);
    return;
  }
  // Flutter 要求预乘 alpha
  fragColor = vec4(rgb, alpha);
}
