// FocusTrail 探索页写实地球 · A3 极光（全屏片元，磁坐标 2.5D 体积步进）
// 真源：参考 shaders.ts:994-1165 createAuroraMaterial（6 条折叠偶极帘幕、
// fbm3 域扭曲细射线、四色光谱、亚暴行波、夜半球与球缘增强）+ GlobeViewport.tsx:552-589
// （tiltGroup 0.09/0/0.20、spin 0.020 rad/s、baseRadius 1.018、3 北 3 南）。
//
// 替代 B2 的 192×12 顶点帘幕：Flutter 标准 FragmentProgram 没有顶点着色器，
// 顶点网格在球缘会切出矩形硬条、正面帘幕又会被球面整片盖掉。这里改为：
//   透视射线 × 1.018–1.183R 极光壳体积 → 逐像素步进 → 反算地磁坐标取帘幕带，
//   并按地球交点 t 做逐像素遮挡（地球之后绘制，正面/背面帘幕都正确）。
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
out vec4 fragColor;

const float PI = 3.14159265359;
const float R_BASE = 1.018;
const float R_OUTER = 1.019 + 0.165;
const float BAND_W = 0.020; // 帘幕纬度半宽（rad）≈1.1°：薄于 1° 会在折面处走样成断条
const int STEPS = 8;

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

// 世界 → 极光局部（先逆 tilt，再逆 spin）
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

  vec3 colAcc = vec3(0.0);
  float wAcc = 0.0;
  float bestW = 0.0;
  float bestLat = 0.0;
  float bestAng = 0.0;
  float bestSeed = 0.0;
  vec3 bestWorld = vec3(0.0, 1.0, 0.0);

  for (int i = 0; i < STEPS; i++) {
    float f = (float(i) + 0.5) / float(STEPS);
    float tt;
    float ds;
    if (twoSeg && f >= 0.5) {
      tt = segB0 + (f * 2.0 - 1.0) * segBLen;
      ds = segBLen * 2.0 / float(STEPS);
    } else if (twoSeg) {
      tt = segA0 + f * 2.0 * segALen;
      ds = segALen * 2.0 / float(STEPS);
    } else {
      tt = segA0 + f * segALen;
      ds = segALen / float(STEPS);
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
      float band = exp(-pow((latS - effLat) / BAND_W, 2.0));
      if (band < 0.004) continue;
      // 参考 vGrad：下缘锐亮 + 上缘丝状淡出；下缘 baseBright 触发 bloom
      float vGrad = smoothstep(0.0, 0.09, v) * pow(max(1.0 - v, 0.0), 1.65);
      float baseBright = smoothstep(0.03, 0.12, v) * smoothstep(0.28, 0.10, v);
      // 高斯带沿视线的线积分归一（∫exp(-(s/L)²)ds = L·√π），避免步长/视距改变亮度；
      // 单步上限 0.22：掠射（帘幕切线处）不再把整段路径叠成一整块，球缘才会是连续帘幕
      float wi = min(band * vGrad * ds / max(BAND_W * rq * 1.7725, 1e-5), 0.55);
      colAcc += auroraSpectrum(clamp(v, 0.0, 1.0)) * wi * (1.0 + baseBright * 0.85);
      wAcc += wi;
      if (wi > bestW) {
        bestW = wi;
        bestLat = latS;
        bestAng = angS;
        bestSeed = sd;
        bestWorld = q;
      }
    }
  }
  if (wAcc < 1e-4) {
    fragColor = vec4(0.0);
    return;
  }

  // 帘幕面法线 ≈ 当地「北向」（垂直帘幕面）；球缘侧视时 viewSoft 拉满、正面俯视时变淡
  vec3 localN = vec3(-sin(bestLat) * cos(bestAng), cos(bestLat),
                     -sin(bestLat) * sin(bestAng));
  vec3 n = fromAuroraLocal(localN);
  vec3 V = normalize(eye - bestWorld);
  float viewDot = abs(dot(n, V));
  float viewSoft = mix(0.32, 1.0, smoothstep(0.05, 0.58, viewDot));
  float limbBoost = 0.78 + 0.65 * (1.0 - viewDot);

  float ndl = dot(normalize(bestWorld), normalize(uSunDir));
  float nightBoost = mix(
      mix(0.85, mix(1.30, 0.16, smoothstep(-0.18, 0.36, ndl)),
          uTerminatorEnabled),
      1.25, uNightWeight);

  // 逐像素细射线 / 亚暴行波 / 弧段遮罩（参考 shaders.ts:1125-1137）
  vec3 circ = vec3(cos(bestAng), sin(bestAng), bestSeed * 0.45);
  float warp = fbm3(circ * 2.5 + vec3(uTime * 0.11, -uTime * 0.08, 0.0));
  float fineRays = fbm3(vec3(cos(bestAng) * 20.0, sin(bestAng) * 20.0,
                             uTime * 0.18 + warp * 3.1));
  // 参考的 32 频点噪声在 2.38 视距下只有 ~9px，提到 90 才能得到球缘的细齿；
  // 幅度也从「±32%」提到「±45%」，否则细齿被低频 fbm 盖成大楔形。
  float microRays = vnoise3(vec3(cos(bestAng) * 90.0, sin(bestAng) * 90.0,
                                 uTime * 0.26 + warp * 2.0));
  float streaks = smoothstep(0.26, 0.72, fineRays) *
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

  vec3 col = colAcc / max(wAcc, 1e-4);
  // 参考经 ACESFilmic + 1.06 曝光输出；这里做同式近似，避免线性色直接当 sRGB 变灰
  col *= 1.06;
  col = (col * (2.51 * col + 0.03)) / (col * (2.43 * col + 0.59) + 0.14);
  col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));

  // wAcc 是「表面等效」积分：掠射路径可远超 1，按参考的单面带 alpha 上限收敛，
  // 否则正面俯视整片极盖会被压成一块均匀绿雾。
  float alpha = min(wAcc, 1.05) * (0.34 + 0.90 * streaks) * arcMask * substorm *
      nightBoost * viewSoft * limbBoost * uOpacity * 0.62;
  if (alpha < 0.004) {
    fragColor = vec4(0.0);
    return;
  }
  alpha = min(alpha, 0.85);

  if (uGlowOnly > 0.5) {
    // 只取最亮的下缘 hot edge 做 bloom，避免整片极光被模糊成绿雾
    float hot = pow(smoothstep(0.25, 0.9, alpha), 1.6);
    fragColor = vec4(col * hot * 1.4, hot);
    return;
  }
  // Flutter 要求预乘 alpha
  fragColor = vec4(col * alpha, alpha);
}
