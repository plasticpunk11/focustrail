// FocusTrail 探索页写实地球 · 极光（方案 B：6 张帘幕「面」+ 解析求交 + 逐命中加色）
// 真源：参考 shaders.ts:994-1165 createAuroraOvalGeometry / createAuroraMaterial
// （224×18 折面、顶点 billow、DoubleSide 加色、depthWrite=false、depthTest=true）、
// GlobeViewport.tsx:552-589（6 条帘幕 / tilt 0.09,0,0.20 / spin 0.020 rad/s）。
//
// 与参考的差异（不假装 1:1）：
// 1. Flutter 标准 FragmentProgram 没有顶点着色器：这里把折面写成隐式面
//    lat = latC ± (wobble(θ) + K·drift(θ,t)·(0.25+1.05v))，逐像素求根。
//    参考的 drift 是沿水平径向外移；这里等价成「|lat| 减小」的纬度扰动（同振幅/相位）。
// 2. 参考由 GPU 深度缓冲做遮挡；这里解析比较 t 与地球近交点 tE（帘幕之间加色顺序无关）。
// 3. 参考在 OutputPass 统一 ACES；Flutter 无法回读背景，这里对极光层做一次编码后再加色。
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
out vec4 fragColor;

const float PI = 3.14159265359;
const float R_BASE = 1.018;
const float R_TOP_MAX = 1.018 + 0.165;
// 水平位移 → 纬度变化：|Δlat| ≈ sin(lat)/r · Δρ（lat≈66°, r≈1.05）
const float K_DRIFT = 0.87;
const int K_SAMPLES = 10; // 每段粗采样数（折面可能多次穿越）
const int K_BISECT = 6; // 二分次数：t 分辨率 ≈ 0.3px
const float OPACITY_BASE = 0.56; // 参考 alpha 的 0.56 系数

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

// Three.js Euler XYZ（与 globe_controller.dart Vec3.applyEulerXyz 一致）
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

// 参考 createAuroraOvalGeometry 的折叠 S 曲线（折面轮廓）
float wobbleAt(float ang, float wave, float seed) {
  return sin(ang * 2.0 + seed) * wave +
      cos(ang * 4.0 - seed * 1.4) * (wave * 0.58) +
      sin(ang * 7.0 + seed * 2.3) * (wave * 0.34) +
      cos(ang * 11.0 - seed * 0.9) * (wave * 0.16);
}

// 参考顶点 shader 的 billow（时间项是「动效」的主体，旧实现漏搬）
float driftAt(float ang, float seed, float t) {
  return sin(ang * 3.0 + t * 0.45 + seed) * 0.032 +
      sin(ang * 8.0 - t * 0.34 + seed * 1.9) * 0.016 +
      cos(ang * 14.0 + t * 0.24 - seed * 0.7) * 0.007;
}

vec3 auroraSpectrum(float v) {
  vec3 col = mix(uColorEdge, uColorLow, smoothstep(0.02, 0.17, v));
  col = mix(col, uColorMid, smoothstep(0.28, 0.56, v));
  return mix(col, uColorHigh, smoothstep(0.52, 0.94, v));
}

// 参考 OutputPass 的近似：ACESFilmic(×1.06) + gamma。整个极光层只做一次。
vec3 encode(vec3 lin) {
  vec3 c = max(lin, vec3(0.0)) * 1.06;
  c = (c * (2.51 * c + 0.03)) / (c * (2.43 * c + 0.59) + 0.14);
  return pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2));
}

// 帘幕面上的点（局部坐标，未做 tilt/spin）
vec3 surfacePoint(vec4 c, float poleSign, float ang, float v, float tnow) {
  float wob = wobbleAt(ang, c.z, c.w);
  float dr = driftAt(ang, c.w, tnow);
  float lat = c.x * PI / 180.0 +
      poleSign * (wob - K_DRIFT * dr * (0.25 + 1.05 * v));
  float r = R_BASE + pow(v, 1.08) * c.y;
  return vec3(r * cos(lat) * cos(ang), r * sin(lat), r * cos(lat) * sin(ang));
}

// 单点求值：F(t) = lat(p) − latTarget(θ, v, t)
float evalAt(
    vec3 eye,
    vec3 dir,
    float t,
    vec4 c,
    float poleSign,
    float tnow,
    out float vOut,
    out float angOut,
    out vec3 pOut,
    out float latOut) {
  vec3 p = eye + dir * t;
  vec3 loc = toAuroraLocal(p);
  float r = length(loc);
  float lat = asin(clamp(loc.y / max(r, 1e-6), -1.0, 1.0));
  float ang = atan(loc.z, loc.x);
  float v = clamp(pow(clamp((r - R_BASE) / c.y, 0.0, 1.0), 1.0 / 1.08), 0.0, 1.0);
  // 折面纬度：参考 wobble 按半球取号；drift 外移 → |lat| 减小（两个半球都朝赤道）
  float latTarget = c.x * PI / 180.0 +
      poleSign * (wobbleAt(ang, c.z, c.w) -
                  K_DRIFT * driftAt(ang, c.w, tnow) * (0.25 + 1.05 * v));
  vOut = v;
  angOut = ang;
  pOut = p;
  latOut = lat;
  return lat - latTarget;
}

// 一个命中的着色与累加（参考 shaders.ts:1144-1156）。cov 用于掠射/切线像素的覆盖率。
void addHit(
    vec3 eye,
    vec3 dir,
    float th,
    vec4 c,
    float poleSign,
    float tnow,
    float cov,
    inout vec3 rgb,
    inout float aSum,
    inout float bestW,
    inout float bestAng,
    inout float bestSeed) {
  float vh, ah, lh;
  vec3 ph;
  evalAt(eye, dir, th, c, poleSign, tnow, vh, ah, ph, lh);

  // 参考用 computeVertexNormals：法线含折面斜率。若只用纬度切线，帘幕会是一片平滑渐变。
  float vv = clamp(vh, 1e-3, 0.999);
  vec3 pA = surfacePoint(c, poleSign, ah, vv, tnow);
  vec3 pB = surfacePoint(c, poleSign, ah + 1e-3, vv, tnow);
  vec3 pC = surfacePoint(c, poleSign, ah, min(vv + 1e-3, 1.0), tnow);
  vec3 nLocal = cross(pB - pA, pC - pA);
  if (dot(nLocal, nLocal) < 1e-12) {
    nLocal = vec3(-sin(lh) * cos(ah), cos(lh), -sin(lh) * sin(ah));
  }
  vec3 n = fromAuroraLocal(normalize(nLocal));
  vec3 V = normalize(eye - ph);
  float viewDot = abs(dot(n, V));
  float vGrad = smoothstep(0.0, 0.09, vh) * pow(max(1.0 - vh, 0.0), 1.65);
  float viewSoft = mix(0.32, 1.0, smoothstep(0.05, 0.58, viewDot));
  float limbBoost = 0.78 + 0.65 * (1.0 - viewDot);
  float ndl = dot(normalize(ph), normalize(uSunDir));
  float nightBoost = mix(
      mix(0.85, mix(1.30, 0.16, smoothstep(-0.18, 0.36, ndl)),
          uTerminatorEnabled),
      1.25,
      uNightWeight);
  float baseBright = smoothstep(0.03, 0.12, vh) * smoothstep(0.28, 0.10, vh);
  float substorm =
      0.58 + 0.55 * pow(0.5 + 0.5 * sin(ah * 2.0 - tnow * 0.65 + c.w), 2.8);
  vec3 col = auroraSpectrum(vh) * (1.0 + baseBright * 0.85 * substorm);
  float w = vGrad * viewSoft * limbBoost * nightBoost * substorm * cov;
  rgb += col * w;
  aSum += w;
  if (w > bestW) {
    bestW = w;
    bestAng = ah;
    bestSeed = c.w;
  }
}

// 一段区间内的所有穿越：粗采样找符号变化 → 二分 → 累加；
// 掠射/切线像素只有单点触零（无符号变化），用极小值三分细化并降覆盖率，避免轮廓漏 1px。
void marchInterval(
    vec4 c,
    float poleSign,
    vec3 eye,
    vec3 dir,
    float ta,
    float tb,
    float tnow,
    inout vec3 rgb,
    inout float aSum,
    inout float bestW,
    inout float bestAng,
    inout float bestSeed) {
  if (tb <= ta) return;
  float dt = (tb - ta) / float(K_SAMPLES);
  float prevT = ta;
  float v0, ang0, lat0;
  vec3 p0;
  float prevF = evalAt(eye, dir, prevT, c, poleSign, tnow, v0, ang0, p0, lat0);
  float bestT = prevT;
  float bestAbs = abs(prevF);
  float crossT = -1.0;

  for (int i = 1; i <= K_SAMPLES; i++) {
    float tt = mix(ta, tb, float(i) / float(K_SAMPLES));
    float v1, ang1, lat1;
    vec3 p1;
    float fv = evalAt(eye, dir, tt, c, poleSign, tnow, v1, ang1, p1, lat1);
    if (abs(fv) < bestAbs) {
      bestAbs = abs(fv);
      bestT = tt;
    }
    if (prevF * fv < 0.0) {
      float lo = prevT;
      float hi = tt;
      float flo = prevF;
      for (int b = 0; b < K_BISECT; b++) {
        float mid = 0.5 * (lo + hi);
        float vm, am, lm;
        vec3 pm;
        float fm = evalAt(eye, dir, mid, c, poleSign, tnow, vm, am, pm, lm);
        if (flo * fm <= 0.0) {
          hi = mid;
        } else {
          lo = mid;
          flo = fm;
        }
      }
      crossT = 0.5 * (lo + hi);
      addHit(eye, dir, crossT, c, poleSign, tnow, 1.0, rgb, aSum,
          bestW, bestAng, bestSeed);
    }
    prevT = tt;
    prevF = fv;
  }

  bool separateTangency = crossT < 0.0 || abs(bestT - crossT) > 2.0 * dt;
  if (bestAbs < 0.0035 && separateTangency) {
    float lo = max(bestT - dt, ta);
    float hi = min(bestT + dt, tb);
    for (int i = 0; i < 18; i++) {
      float m1 = lo + (hi - lo) / 3.0;
      float m2 = hi - (hi - lo) / 3.0;
      float vm, am, lm;
      vec3 pm;
      float a1 = abs(evalAt(eye, dir, m1, c, poleSign, tnow, vm, am, pm, lm));
      float a2 = abs(evalAt(eye, dir, m2, c, poleSign, tnow, vm, am, pm, lm));
      if (a1 < a2) {
        hi = m2;
      } else {
        lo = m1;
      }
    }
    addHit(eye, dir, 0.5 * (lo + hi), c, poleSign, tnow, 0.5, rgb, aSum,
        bestW, bestAng, bestSeed);
  }
}

// 一条帘幕：先按纬度带粗判，再分别处理「壳前段 / 壳后段」两个可见区间
void addCurtain(
    vec4 c,
    float poleSign,
    vec3 eye,
    vec3 dir,
    float bq,
    float eyeLen2,
    float tLimit,
    float tnow,
    float latMin,
    float latMax,
    inout vec3 rgb,
    inout float aSum,
    inout float bestW,
    inout float bestAng,
    inout float bestSeed) {
  float latC = c.x * PI / 180.0;
  // 折面最大摆幅：4 项 wobble 之和 + drift 的最大纬度位移，再留 20% 余量
  float band = (2.08 * c.z + 0.055 * K_DRIFT * 1.30) * 1.2;
  if (latMax < latC - band || latMin > latC + band) return;

  float rTop = R_BASE + c.y;
  float dOut = bq * bq - (eyeLen2 - rTop * rTop);
  if (dOut <= 0.0) return;
  float sOut = sqrt(dOut);
  float lo = max(-bq - sOut, 0.0);
  float hi = min(-bq + sOut, tLimit);
  if (hi <= lo) return;

  float aLo = lo;
  float aHi = hi;
  float bLo = hi;
  float bHi = hi;
  float dIn = bq * bq - (eyeLen2 - R_BASE * R_BASE);
  if (dIn > 0.0) {
    float sIn = sqrt(dIn);
    aHi = min(-bq - sIn, hi);
    bLo = max(-bq + sIn, lo);
  }
  if (aHi > aLo) {
    marchInterval(c, poleSign, eye, dir, aLo, aHi, tnow, rgb, aSum, bestW,
        bestAng, bestSeed);
  }
  if (bHi > bLo) {
    marchInterval(c, poleSign, eye, dir, bLo, bHi, tnow, rgb, aSum, bestW,
        bestAng, bestSeed);
  }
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
  float discOut = bq * bq - (eyeLen2 - R_TOP_MAX * R_TOP_MAX);
  if (discOut <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  float sOut = sqrt(discOut);
  float shellT0 = max(-bq - sOut, 0.0);
  float shellT1 = -bq + sOut;

  float tE = -1.0;
  float discE = bq * bq - (eyeLen2 - 1.0);
  if (discE > 0.0) tE = -bq - sqrt(discE);
  float tLimit = tE > 0.0 ? tE : shellT1;

  // 纬度范围粗判（3 点：两端 + 最近点）。弦上的纬度是单峰的，三点足够做保守包围。
  float latMin = 1e9;
  float latMax = -1e9;
  float tMid = clamp(-bq, shellT0, shellT1);
  for (int i = 0; i < 3; i++) {
    float tt = i == 0 ? shellT0 : (i == 1 ? shellT1 : tMid);
    vec3 loc = toAuroraLocal(eye + dir * tt);
    float lat = asin(clamp(loc.y / max(length(loc), 1e-6), -1.0, 1.0));
    latMin = min(latMin, lat);
    latMax = max(latMax, lat);
  }

  vec3 rgb = vec3(0.0);
  float aSum = 0.0;
  float bestW = 0.0;
  float bestAng = 0.0;
  float bestSeed = 0.0;
  float tnow = uTime;

  // 6 条帘幕（参考 GlobeViewport.tsx:557-564）：北 3 条 lat/height/wave/seed
  addCurtain(vec4(70.0, 0.165, 0.048, 0.4), 1.0, eye, dir, bq, eyeLen2,
      tLimit, tnow, latMin, latMax, rgb, aSum, bestW, bestAng, bestSeed);
  addCurtain(vec4(66.8, 0.135, 0.056, 2.3), 1.0, eye, dir, bq, eyeLen2,
      tLimit, tnow, latMin, latMax, rgb, aSum, bestW, bestAng, bestSeed);
  addCurtain(vec4(63.6, 0.105, 0.042, 4.1), 1.0, eye, dir, bq, eyeLen2,
      tLimit, tnow, latMin, latMax, rgb, aSum, bestW, bestAng, bestSeed);
  addCurtain(vec4(-69.5, 0.155, 0.046, 1.7), -1.0, eye, dir, bq, eyeLen2,
      tLimit, tnow, latMin, latMax, rgb, aSum, bestW, bestAng, bestSeed);
  addCurtain(vec4(-66.0, 0.125, 0.052, 3.6), -1.0, eye, dir, bq, eyeLen2,
      tLimit, tnow, latMin, latMax, rgb, aSum, bestW, bestAng, bestSeed);
  addCurtain(vec4(-63.0, 0.095, 0.038, 5.5), -1.0, eye, dir, bq, eyeLen2,
      tLimit, tnow, latMin, latMax, rgb, aSum, bestW, bestAng, bestSeed);

  if (aSum < 1e-4) {
    fragColor = vec4(0.0);
    return;
  }

  // 每像素一次的细丝 / 亚暴 / 弧段（参考是按片元算；这里用主命中的角度）
  vec3 circ = vec3(cos(bestAng), sin(bestAng), bestSeed * 0.45);
  float warp = fbm3(circ * 2.5 + vec3(uTime * 0.11, -uTime * 0.08, 0.0));
  float fineRays =
      fbm3(vec3(cos(bestAng) * 14.0, sin(bestAng) * 14.0,
                uTime * 0.18 + warp * 3.1));
  float microRays =
      vnoise3(vec3(cos(bestAng) * 32.0, sin(bestAng) * 32.0,
                   uTime * 0.26 + warp * 2.0));
  float streaks =
      smoothstep(0.24, 0.78, fineRays) * (0.62 + 0.38 * microRays);
  float arcMask = smoothstep(
      0.22, 0.76, fbm3(circ * 1.5 + vec3(0.0, uTime * 0.045, 1.3)));

  float gate = (0.28 + 0.95 * streaks) * arcMask * uOpacity * OPACITY_BASE;
  float a = min(aSum * gate, 0.92);
  if (a < 0.004) {
    fragColor = vec4(0.0);
    return;
  }
  vec3 colLin = rgb / max(aSum, 1e-5);

  // 参考在 OutputPass 里对「alpha 已乘进线性色」的值做 ACES；先编码再乘 alpha 会把
  // 低 alpha 的帘幕压暗 3–4 倍（这正是改造前帘幕只剩轮廓、没有面的根因之一）。
  vec3 lit = colLin * a;
  if (uGlowOnly > 0.5) {
    // 只让亮核发光（参考 UnrealBloom 阈值 0.90 的近似）
    float hot = pow(smoothstep(0.42, 0.90, a), 1.4);
    fragColor = vec4(encode(lit) * hot * 0.40, hot * 0.45);
    return;
  }
  // 加色层：rgb 已是「编码后的显示值」，alpha=1 保证预乘语义（BlendMode.plus 直接相加）
  fragColor = vec4(encode(lit), 1.0);
}
