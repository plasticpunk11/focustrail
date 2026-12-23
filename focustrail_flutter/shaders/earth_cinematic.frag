// FocusTrail 探索页写实地球球面着色器（B1a 球体 POC）
// 真源：参考项目 shaders.ts:93-350 EARTH_SHADE_BODY_GLSL + tileLayer.ts:232-243 NE2 覆盖
// 差异：3D fbm 噪声改为离线烘焙 noise_1k 采样；海色替换/极冠在片元内完成；无 UBO/多 pass。
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
out vec4 fragColor;

const float PI = 3.14159265359;
// THREE.Color(hex) 在 ColorManagement 下会转 linear，与 tileLayer.ts:240-242 一致
const vec3 SEA_DEEP = vec3(0.0666, 0.4017, 0.6458);   // #4aa8d1 linear
const vec3 SEA_MID = vec3(0.1443, 0.5497, 0.7523);    // #69c2e0 linear
const vec3 SEA_SHELF = vec3(0.7755, 0.9153, 0.9315);  // #e3f5f7 linear

uniform vec2 uCenter;
uniform float uRadius;
uniform vec3 uCamRight;
uniform vec3 uCamUp;
uniform vec3 uCamForward;
uniform vec3 uSunDir;
uniform float uTime;
uniform float uCloudsEnabled;
uniform float uAuroraEnabled;
uniform float uTerminatorEnabled;
uniform float uNightWeight;

uniform vec3 uNightOcean;
uniform vec3 uNightLand;
uniform vec3 uCityLightCore;
uniform vec3 uCityLightWarm;
uniform vec3 uTwilightWarm;
uniform vec3 uTwilightRose;
uniform vec3 uTwilightColor;
uniform vec3 uAtmoInner;
uniform vec3 uAuroraLow;
uniform vec3 uAuroraHigh;
uniform vec3 uSunColor;
uniform vec3 uAmbientCool;

uniform float uCityLightIntensity;
uniform float uAlbedoSaturation;
uniform float uAlbedoContrast;
uniform float uAlbedoBrightness;
uniform float uReliefStrength;
uniform float uSunIntensity;
uniform float uExposure;

uniform sampler2D uDayMap;
uniform sampler2D uNightMap;
uniform sampler2D uNormalMap;
uniform sampler2D uDataMap;
uniform sampler2D uDarkMap;
uniform sampler2D uCloudMap;
uniform sampler2D uNoiseMap;

float wrapU(float u) {
  return u - floor(u);
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uCenter) / uRadius;
  p.y = -p.y; // 屏幕 y 向下 → 球面 y 向上
  float r2 = dot(p, p);
  if (r2 > 1.0) {
    fragColor = vec4(0.0);
    return;
  }
  float pz = sqrt(max(0.0, 1.0 - r2));
  vec3 Ngeom = normalize(uCamRight * p.x + uCamUp * p.y + uCamForward * pz);
  vec3 V = normalize(uCamRight * (p.x * 0.28) + uCamUp * (p.y * 0.28) + uCamForward);
  vec3 L = normalize(uSunDir);

  float lat = asin(clamp(Ngeom.y, -1.0, 1.0));
  float lon = atan(-Ngeom.z, Ngeom.x);
  vec2 eqUv = vec2(wrapU((lon + PI) / (2.0 * PI)), 0.5 - lat / PI);
  vec3 noise = texture(uNoiseMap, eqUv).rgb;

  vec3 surfData = texture(uDataMap, eqUv).rgb;
  float rough = surfData.r;
  float land = surfData.g;
  float elev = surfData.b;
  vec3 cityRaw = texture(uNightMap, eqUv).rgb;
  vec3 albedo = texture(uDayMap, eqUv).rgb;

  // 感知域调色（对应 ne2 tile override: sat 1.55, con 1.55, bri 0.88, pivot 0.78）
  // ui.Image 采样已是 sRGB，无需再做 pow(1/2.2)（Three.js 侧是 SRGBColorSpace 自动转 linear 后才 pow 回 sRGB）
  vec3 srgb = max(albedo, vec3(0.0));
  float luma = dot(srgb, vec3(0.2126, 0.7152, 0.0722));
  srgb = mix(vec3(luma), srgb, uAlbedoSaturation);
  srgb = clamp(((srgb - 0.78) * uAlbedoContrast + 0.78) * uAlbedoBrightness, 0.0, 1.0);

  // NE2 瓦片海洋留白 → 参考 tileLayer 的湛蓝海 + 奶油陆架
  float maxC = max(albedo.r, max(albedo.g, albedo.b));
  float minC = min(albedo.r, min(albedo.g, albedo.b));
  vec3 rawSrgb = max(albedo, vec3(0.0));
  float rawMin = min(rawSrgb.r, min(rawSrgb.g, rawSrgb.b));
  float rawSpread = max(rawSrgb.r, max(rawSrgb.g, rawSrgb.b)) - rawMin;
  // 以 NASA water mask 的平滑陆地概率主导海陆边界，白底检测只兜底；
  // 原先只用白底阈值会在 2K 海岸线上产生 1px 蓝色锯齿描边。
  float waterMask = 1.0 - smoothstep(0.32, 0.64, land);
  float isWhiteBg = smoothstep(0.86, 1.0, rawMin) * (1.0 - smoothstep(0.03, 0.16, rawSpread));
  float oceanMask = clamp(max(waterMask, isWhiteBg * (1.0 - smoothstep(0.70, 0.95, land))), 0.0, 1.0);
  oceanMask *= 1.0 - smoothstep(0.82, 0.97, land) * (1.0 - step(maxC - minC, 0.02));
  float coastalShelf = smoothstep(0.03, 0.50, land) * (1.0 - smoothstep(0.50, 0.85, land));
  float oceanGrad = 0.5 + 0.5 * (1.0 - abs(Ngeom.y));
  vec3 seaCol = mix(SEA_DEEP, SEA_MID, oceanGrad);
  seaCol = mix(seaCol, SEA_SHELF, coastalShelf * 0.72);
  seaCol *= 0.95 + 0.10 * elev;
  srgb = mix(srgb, seaCol, oceanMask);

  vec3 dayCol = pow(max(srgb, vec3(0.0)), vec3(2.2));

  // 极冠去极点放射条纹（噪声来自离线烘焙）
  float absPoleY = abs(Ngeom.y);
  // 离线 Mercator→等距柱状重投影在 >70° 有拉伸，扩大极冠覆盖范围消除放射条纹
  float poleCapW = smoothstep(0.915, 0.970, absPoleY);
  if (poleCapW > 0.001) {
    if (Ngeom.y > 0.0) {
      float oceanGradP = 0.5 + 0.5 * (1.0 - absPoleY);
      vec3 arcticSrgb = mix(SEA_DEEP, SEA_MID, oceanGradP) * (0.94 + 0.04 * noise.r);
      dayCol = mix(dayCol, pow(max(arcticSrgb, vec3(0.0)), vec3(2.2)), poleCapW);
      land = mix(land, 0.0, poleCapW);
      rough = mix(rough, 0.28, poleCapW);
      elev = mix(elev, 0.0, poleCapW);
    } else {
      vec3 antSrgb = mix(vec3(0.79, 0.83, 0.87), vec3(0.87, 0.90, 0.93), noise.r);
      dayCol = mix(dayCol, pow(max(antSrgb, vec3(0.0)), vec3(2.2)), poleCapW);
      land = mix(land, 1.0, poleCapW);
      rough = mix(rough, 0.72, poleCapW);
      elev = mix(elev, 0.58 + 0.06 * noise.r, poleCapW);
    }
  }

  // 解析球切线帧（无反经线接缝）+ 极点法线淡出
  vec3 T = cross(vec3(0.0, 1.0, 0.0), Ngeom);
  float tLen = length(T);
  T = tLen > 0.001 ? T / tLen : vec3(1.0, 0.0, 0.0);
  vec3 B = normalize(cross(Ngeom, T));
  float poleNormalFade = 1.0 - smoothstep(0.900, 0.965, absPoleY);
  vec3 nMap = texture(uNormalMap, eqUv).rgb * 2.0 - 1.0;
  nMap.xy *= uReliefStrength * (0.45 + land * 0.90) * poleNormalFade;
  vec3 N = normalize(T * nMap.x + B * nMap.y + Ngeom * nMap.z);

  float ndlGeom = dot(Ngeom, L);
  float ndlRelief = dot(N, L);
  float ndv = max(dot(Ngeom, V), 0.0);

  float eastSun = dot(T, L) * smoothstep(0.05, 0.35, tLen);
  float sunriseW = smoothstep(-0.32, 0.32, eastSun);
  float sunsetW = 1.0 - sunriseW;
  float ndlAlpen = ndlGeom + elev * land * 0.075;

  // 云与云影（运行时相位偏移采样离线烘焙云图）
  vec2 cloudUv = vec2(wrapU(eqUv.x + uTime * 0.0008), eqUv.y);
  float cloudOver = smoothstep(0.02, 0.78, texture(uCloudMap, cloudUv).a) * uCloudsEnabled;
  cloudOver *= 1.0 - smoothstep(0.94, 0.995, abs(Ngeom.y));
  float cShadow = texture(uCloudMap, vec2(wrapU(cloudUv.x + L.x * 0.004), clamp(cloudUv.y - L.y * 0.004, 0.0, 1.0))).a * uCloudsEnabled * 0.18;

  vec3 twiWarmCol = mix(mix(uTwilightWarm, vec3(0.96, 0.46, 0.24), 0.48),
                        mix(uTwilightWarm, vec3(0.98, 0.78, 0.62), 0.45), sunriseW);
  vec3 twiRoseCol = mix(mix(uTwilightRose, vec3(0.78, 0.26, 0.42), 0.46),
                        mix(uTwilightRose, vec3(0.86, 0.60, 0.68), 0.40), sunriseW);
  vec3 twiBlueCol = mix(mix(uTwilightColor, vec3(0.15, 0.22, 0.56), 0.50),
                        mix(uTwilightColor, vec3(0.24, 0.42, 0.76), 0.45), sunriseW);

  float reliefWrap = clamp((ndlRelief + 0.22) / 1.22, 0.0, 1.0);
  float shadowSide = 1.0 - smoothstep(-0.22, 0.34, ndlRelief);
  float sunLowWarm = exp(-pow((ndlAlpen - 0.10) * 4.4, 2.0)) * uTerminatorEnabled;
  vec3 effSunColor = mix(uSunColor, twiWarmCol * 1.18, sunLowWarm * (0.44 + 0.18 * sunsetW));
  vec3 dayDirect = effSunColor * (0.32 + 0.66 * smoothstep(0.0, 1.0, reliefWrap)) * min(uSunIntensity, 1.08);
  vec3 shadowFillTint = mix(uAmbientCool, twiBlueCol * 1.35, sunLowWarm * 0.48);
  vec3 dayFill = shadowFillTint * (0.14 * shadowSide);
  vec3 litDayTerm = dayCol * (dayDirect + dayFill) * (1.0 - cShadow * smoothstep(-0.10, 0.36, ndlGeom));
  litDayTerm = litDayTerm / (1.0 + max(litDayTerm - vec3(0.68), vec3(0.0)) * 0.52);
  // uTerminatorEnabled=0（day 模式）走参考的 litDayClear 分支：无晨昏线、无暖边
  float reliefShade = mix(1.0, 0.84 + 0.28 * smoothstep(0.0, 1.0, reliefWrap), min(1.0, uReliefStrength * 0.92));
  vec3 litDayClear = dayCol * mix(vec3(1.0), uSunColor, 0.16) * reliefShade * (1.0 - cShadow * 0.36);
  vec3 litDay = mix(litDayClear, litDayTerm, uTerminatorEnabled);

  // Schlick 海面高光
  float schlick = 0.03 + 0.97 * pow(1.0 - ndv, 4.2);
  float specPow = mix(96.0, 28.0, rough);
  float oceanMaskSpec = (1.0 - smoothstep(0.15, 0.55, land)) * 0.26;
  vec3 Nwater = normalize(N + (T * (noise.g - 0.5) + B * (noise.b - 0.5)) * 0.022 * poleNormalFade);
  vec3 H = normalize(L + V);
  float oceanSpec = (pow(max(dot(Nwater, H), 0.0), specPow * 0.45) * 0.34 +
                     pow(max(dot(Nwater, H), 0.0), specPow * 1.45) * 0.92) * (0.45 + 0.55 * schlick) * oceanMaskSpec;
  vec3 glitterColor = mix(effSunColor, twiWarmCol * 1.28, sunLowWarm * 0.72);
  litDay += glitterColor * oceanSpec * smoothstep(-0.08, 0.32, ndlGeom) * mix(0.42, 0.88, uTerminatorEnabled);

  // NASA Black Marble 城市灯（夜间细密网点）
  vec3 cityPercep = max(cityRaw, vec3(0.0));
  float rawCityLum = dot(cityPercep, vec3(0.30, 0.52, 0.18));
  float cleanLum = max(rawCityLum - 0.12, 0.0) / 0.88;
  float landClip = mix(0.05, 1.0, smoothstep(0.08, 0.46, land));
  float townWeb = pow(smoothstep(0.02, 0.36, cleanLum), 1.65) * 0.30;
  float urbanCluster = pow(smoothstep(0.16, 0.68, cleanLum), 1.45) * 0.58;
  float metroCore = pow(smoothstep(0.48, 0.96, cleanLum), 1.85) * 1.08;
  float microSpark = smoothstep(0.28, 0.84, noise.g * 0.62 + noise.b * 0.38);
  float carveDetail = mix(mix(0.20, 1.52, microSpark), 1.04, smoothstep(0.44, 0.86, cleanLum));
  float cityMask = (townWeb + urbanCluster + metroCore) * carveDetail * landClip;
  vec3 sodiumAmber = uCityLightWarm * vec3(0.84, 0.64, 0.42);
  vec3 cityColor = mix(sodiumAmber, uCityLightWarm * 1.06, smoothstep(0.10, 0.42, cleanLum));
  cityColor = mix(cityColor, mix(uCityLightCore, vec3(0.95, 0.96, 1.0), 0.16), smoothstep(0.46, 0.88, cleanLum));
  float limbWarm = pow(1.0 - ndv, 2.2);
  cityColor = mix(cityColor, sodiumAmber * 1.1, limbWarm * 0.42);
  float cloudAtten = 1.0 - smoothstep(0.08, 0.88, cloudOver) * 0.72;
  vec3 cloudCityDiffuse = uCityLightWarm * smoothstep(0.14, 0.78, cleanLum) * cloudOver * 0.18 * landClip;
  float nightVis = mix(1.0 - smoothstep(-0.24, 0.10, ndlGeom), 1.0, uNightWeight);
  float cityVisWeight = mix(0.0, nightVis, uTerminatorEnabled);
  vec3 cityGlow = (cityColor * cityMask * cloudAtten + cloudCityDiffuse) * uCityLightIntensity * 1.35 * cityVisWeight * mix(1.0, 0.48, limbWarm);

  vec3 darkBaseRaw = texture(uDarkMap, eqUv).rgb;
  vec3 nightBase = mix(uNightOcean, uNightLand, smoothstep(0.15, 0.65, land));
  vec3 nightRelief = mix(nightBase, nightBase * (0.74 + 0.56 * elev), 0.65 * land);
  vec3 nightDarkCanvas = mix(nightRelief, pow(max(darkBaseRaw, vec3(0.0)), vec3(2.2)) * 0.18 + nightRelief * 0.86, 0.28);
  float iceCapHint = smoothstep(0.76, 0.96, absPoleY) * land;
  nightDarkCanvas += dayCol * (0.014 + 0.028 * elev * elev + 0.036 * iceCapHint);
  vec3 cityGroundBounce = uCityLightWarm * pow(smoothstep(0.28, 0.82, cleanLum), 1.9) * 0.055 * landClip * cityVisWeight;

  float auroraZone = exp(-pow((absPoleY - 0.90) / 0.105, 2.0));
  float auroraWave = 0.55 + 0.45 * sin(lon * 3.0 + uTime * 0.32);
  vec3 polarBounceCol = mix(uAuroraLow, uAuroraHigh, smoothstep(0.92, 0.985, absPoleY) * 0.55);
  vec3 polarGlow = polarBounceCol * auroraZone * auroraWave * 0.26 * uAuroraEnabled * (0.48 + 0.55 * elev + 0.32 * iceCapHint) * nightVis;

  vec3 nightCol = nightDarkCanvas + cityGroundBounce + cityGlow + polarGlow;
  float dayFactor = smoothstep(-0.16, 0.14, ndlAlpen);
  float effDay = mix(mix(1.0, dayFactor, uTerminatorEnabled), 0.0, uNightWeight);
  vec3 col = mix(nightCol, litDay, effDay);

  float lateDusk = (1.0 - smoothstep(-0.10, 0.02, ndlGeom)) * smoothstep(-0.22, -0.06, ndlGeom) * uTerminatorEnabled * (1.0 - uNightWeight);
  col += cityColor * metroCore * cloudAtten * uCityLightIntensity * lateDusk * 0.28 * effDay * mix(1.0, 0.48, limbWarm);

  // 非对称晨昏三带：金橙 → 玫瑰 → 钴蓝
  float twiMask = uTerminatorEnabled * (1.0 - uNightWeight);
  float twiGoldWidth = mix(10.5, 12.0, sunriseW);
  float twiGold = exp(-pow((ndlAlpen - 0.075) * twiGoldWidth, 2.0)) * twiMask;
  float twiRose = exp(-pow((ndlAlpen + 0.012) * mix(11.0, 12.6, sunriseW), 2.0)) * twiMask;
  float twiBlue = exp(-pow((ndlGeom + 0.115) * 8.6, 2.0)) * twiMask;
  float sunsetRichness = mix(1.22, 0.90, sunriseW);
  vec3 twiScatter = (twiWarmCol * twiGold * 0.30 * sunsetRichness +
                     twiRoseCol * twiRose * 0.14 * sunsetRichness +
                     twiBlueCol * twiBlue * 0.20) * (0.56 + 0.48 * elev + 0.14 * (1.0 - land));
  float alpineKiss = exp(-pow((ndlAlpen - 0.01) * 11.0, 2.0)) * smoothstep(0.32, 0.85, elev) * land * twiMask;
  col += twiScatter + mix(twiWarmCol, twiRoseCol, 0.45) * alpineKiss * 0.22 * sunsetRichness;

  // 云层 daytime 覆盖（轻量，避免夜间全白）
  float cloudLit = smoothstep(-0.10, 0.28, ndlGeom);
  col = mix(col, vec3(0.92, 0.94, 0.96) * (0.42 + 0.58 * cloudLit), cloudOver * 0.32 * cloudLit);

  // 大气内缘 Fresnel 散射
  float fresnel = pow(1.0 - ndv, 6.2);
  float rimDay = mix(smoothstep(-0.32, 0.55, ndlGeom), 0.16, uNightWeight);
  vec3 rimCol = mix(twiBlueCol * 1.15, uAtmoInner, rimDay);
  rimCol = mix(rimCol, twiWarmCol * 1.12, twiGold * 0.72);
  rimCol = mix(rimCol, twiRoseCol * 1.15, twiRose * 0.52);
  float rimSunBias = mix(mix(0.85, 0.36 + 0.64 * rimDay, uTerminatorEnabled), 0.58, uNightWeight);
  col = mix(col, rimCol, fresnel * 0.34 * rimSunBias);

  col *= uExposure;
  // ACES 近似 + gamma（参考 uDirectOutput=1 路径；B0 对拍校准后保留，
  // 精确 ACESFilmic 拟合会把白天压暗约 20%，与基线亮度不符）。
  col = (col * (2.51 * col + 0.03)) / (col * (2.43 * col + 0.59) + 0.14);
  col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
  float edgeAlpha = 1.0 - smoothstep(0.996, 1.0, r2);
  // Flutter 要求预乘 alpha
  fragColor = vec4(col * edgeAlpha, edgeAlpha);
}
