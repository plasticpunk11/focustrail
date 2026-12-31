import * as THREE from 'three';
import type { MoodPreset, StylePalette } from './styles';

// Shared 3D seamless value noise GLSL snippet for clouds, aurora, Milky Way & shimmer
const NOISE_3D_GLSL = /* glsl */ `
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
        mix(hash31(i + vec3(0,0,0)), hash31(i + vec3(1,0,0)), f.x),
        mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x),
        f.y
      ),
      mix(
        mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
        mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x),
        f.y
      ),
      f.z
    );
  }

  float fbm3(vec3 p) {
    float v = 0.0;
    float a = 0.52;
    mat3 m = mat3(
       0.00,  0.80,  0.60,
      -0.80,  0.36, -0.48,
      -0.60, -0.48,  0.64
    );
    for (int i = 0; i < 4; i++) {
      v += a * vnoise3(p);
      p = m * p * 2.06;
      a *= 0.49;
    }
    return v;
  }

  // Domain-warped swirling cumulus deck sampled on unit-sphere direction (zero pole pinching!)
  float sampleClouds(vec3 dir, float t) {
    vec3 drift = vec3(t * 0.011, 0.0, t * 0.0042);
    vec3 p = vec3(dir.x * 2.7, dir.y * 3.5, dir.z * 2.7) + drift;
    vec3 q = vec3(
      fbm3(p + vec3(1.7, 9.2, 3.1)),
      fbm3(p + vec3(8.3, 2.8, 5.4)),
      fbm3(p + vec3(4.1, 6.5, 1.2))
    );
    float c = fbm3(p + q * 1.45);
    // Slightly fuller mid-latitude storm belts and ITCZ equatorial ribbons
    float latBand = 0.86 + 0.22 * sin(abs(dir.y) * 5.6) + 0.08 * exp(-dir.y * dir.y * 28.0);
    return smoothstep(0.50, 0.80, c * latBand);
  }

  // High-altitude wispy cirrus streaks drifting faster along upper-level jet streams
  float sampleCirrus(vec3 dir, float t) {
    vec3 drift = vec3(t * 0.018, 0.0, -t * 0.006);
    vec3 p = vec3(dir.x * 4.4, dir.y * 9.5, dir.z * 4.4) + drift;
    float swirl = fbm3(dir * 2.2 + vec3(t * 0.008, 3.4, -t * 0.005));
    float wisp = fbm3(p + vec3(swirl * 2.1, 0.0, swirl * 1.4));
    return smoothstep(0.56, 0.84, wisp) * (0.45 + 0.55 * abs(dir.y));
  }
`;

// Shared Earth umbra + penumbra shadow cone computation for rings, dust motes & guide arcs
const PLANET_SHADOW_GLSL = /* glsl */ `
  // Returns vec2(shadowFactor [0=umbra, 1=sunlit], penumbraRefraction [0..1 amber rim])
  vec2 computeEarthShadow(vec3 worldPos, vec3 sunDir, float radius) {
    vec3 L = normalize(sunDir);
    float proj = dot(worldPos, L);
    if (proj >= 0.0) return vec2(1.0, 0.0);
    float distToAxis = length(worldPos - L * proj);
    // Slight soft cone widening with distance downstream from planet
    float coneExpand = (-proj) * 0.018;
    float umbraEdge = radius * 0.965 + coneExpand * 0.4;
    float penumbraEdge = radius * 1.075 + coneExpand;
    float shadow = smoothstep(umbraEdge, penumbraEdge, distToAxis);
    float refractLip = exp(-pow((distToAxis - (umbraEdge + penumbraEdge) * 0.5) / (radius * 0.045), 2.0));
    return vec2(shadow, refractLip * (1.0 - shadow * 0.65));
  }
`;

// Shared Earth surface fragment shading logic used by BOTH base sphere AND curved Mercator tile patches
// so streamed tiles blend seamlessly with zero visible lighting seams!
const EARTH_SHADE_BODY_GLSL = /* glsl */ `
  vec3 Ngeom = normalize(vWorldNormal);
  vec3 V = normalize(cameraPosition - vWorldPos);
  vec3 L = normalize(uSunDir);

  // Sample global SRTM relief, land mask & real NASA Black Marble using equirectangular coordinates
  vec3 surfData = texture2D(uDataMap, vEqUv).rgb;
  float rough = surfData.r;
  float land = surfData.g;
  float elev = surfData.b;
  vec3 cityRaw = texture2D(uNightMap, vEqUv).rgb;

  // Apply saturation/contrast/brightness in perceptual sRGB space, then convert back to linear!
  vec3 srgb = pow(max(albedo, vec3(0.0)), vec3(1.0 / 2.2));
  float effSat = uTileSat > 0.0 ? uTileSat : uAlbedoSaturation;
  float effCon = uTileCon > 0.0 ? uTileCon : uAlbedoContrast;
  float effBri = uTileBri > 0.0 ? uTileBri : uAlbedoBrightness;
  float effPivot = uTilePivot > 0.0 ? uTilePivot : 0.5;
  float luma = dot(srgb, vec3(0.2126, 0.7152, 0.0722));
  srgb = mix(vec3(luma), srgb, effSat);
  srgb = clamp(((srgb - effPivot) * effCon + effPivot) * effBri, 0.0, 1.0);

  // Replace pure-white no-water oceans on Natural Earth raster tiles with sunlit cerulean + creamy coastal shelf
  if (uReplaceWhiteOcean > 0.5) {
    float maxC = max(albedo.r, max(albedo.g, albedo.b));
    float minC = min(albedo.r, min(albedo.g, albedo.b));
    vec3 rawSrgb = pow(max(albedo, vec3(0.0)), vec3(1.0 / 2.2));
    float rawMin = min(rawSrgb.r, min(rawSrgb.g, rawSrgb.b));
    float rawSpread = max(rawSrgb.r, max(rawSrgb.g, rawSrgb.b)) - rawMin;
    float isWhiteBg = smoothstep(0.84, 0.96, rawMin) * (1.0 - smoothstep(0.04, 0.12, rawSpread));
    float oceanMask = clamp(max(1.0 - smoothstep(0.22, 0.62, land), isWhiteBg * (1.0 - smoothstep(0.75, 0.94, land))), 0.0, 1.0);
    // Preserve genuine inland snow/glaciers (Antarctica, Greenland, Himalayas)
    oceanMask *= 1.0 - smoothstep(0.85, 0.98, land) * (1.0 - step(maxC - minC, 0.02));
    float coastalShelf = smoothstep(0.03, 0.50, land) * (1.0 - smoothstep(0.50, 0.85, land));
    float oceanGrad = 0.5 + 0.5 * (1.0 - abs(vLocalDir.y));
    vec3 seaCol = mix(uSeaDeep, uSeaMid, oceanGrad);
    seaCol = mix(seaCol, uSeaShelf, coastalShelf * 0.72);
    seaCol *= 0.95 + 0.10 * elev;
    srgb = mix(srgb, seaCol, oceanMask);
  }

  vec3 dayCol = pow(max(srgb, vec3(0.0)), vec3(2.2));

  // Seamless 3D spherical pole caps eliminate the ±85.05° Web Mercator hole & UV radial pinching
  float absPoleY = abs(vLocalDir.y);
  float poleCapW = smoothstep(0.985, 0.9945, absPoleY); // ~80° -> 84°
  if (poleCapW > 0.001 && uReplaceWhiteOcean < 0.5) {
    float n3d = fbm3(vLocalDir * 15.0);
    if (vLocalDir.y > 0.0) {
      // North Pole (Arctic Ocean): matches tileLayer's exact ocean shading curve & color
      float oceanGradP = 0.5 + 0.5 * (1.0 - absPoleY);
      vec3 arcticSrgb = mix(uSeaDeep, uSeaMid, oceanGradP) * (0.94 + 0.04 * n3d);
      vec3 arcticLin = pow(max(arcticSrgb, vec3(0.0)), vec3(2.2));
      dayCol = mix(dayCol, arcticLin, poleCapW);
      land = mix(land, 0.0, poleCapW);
      rough = mix(rough, 0.28, poleCapW);
      elev = mix(elev, 0.0, poleCapW);
    } else {
      // South Pole (Antarctica): smooth matte snowfield using seamless 3D noise (zero radial spokes)
      vec3 antSrgb = mix(vec3(0.79, 0.83, 0.87), vec3(0.87, 0.90, 0.93), n3d);
      vec3 antLin = pow(max(antSrgb, vec3(0.0)), vec3(2.2));
      dayCol = mix(dayCol, antLin, poleCapW);
      land = mix(land, 1.0, poleCapW);
      rough = mix(rough, 0.72, poleCapW);
      elev = mix(elev, 0.58 + 0.06 * n3d, poleCapW);
    }
  }

  // Analytic sphere tangent frame (exact, seam-free East/North axes)
  vec3 T = cross(vec3(0.0, 1.0, 0.0), Ngeom);
  float tLen = length(T);
  T = tLen > 0.001 ? T / tLen : vec3(1.0, 0.0, 0.0);
  vec3 B = normalize(cross(Ngeom, T));

  // Smoothly fade equirectangular normal perturbation near poles to eliminate radial pinwheel spokes!
  float poleNormalFade = 1.0 - smoothstep(0.955, 0.992, absPoleY);
  vec3 nMap = texture2D(uNormalMap, vEqUv).rgb * 2.0 - 1.0;
  nMap.xy *= uReliefStrength * (0.45 + land * 0.90) * poleNormalFade;
  vec3 N = normalize(T * nMap.x + B * nMap.y + Ngeom * nMap.z);

  float ndlGeom = dot(Ngeom, L);
  float ndlRelief = dot(N, L);
  float ndv = max(dot(Ngeom, V), 0.0);

  // Physical Sunrise (朝阳, Sun in East: dot(T,L) > 0) vs Sunset (夕阳, Sun in West: dot(T,L) < 0)
  // Smoothly neutralizes right at the poles where East/West tangent collapses
  float eastSun = dot(T, L) * smoothstep(0.05, 0.35, tLen);
  float sunriseW = smoothstep(-0.32, 0.32, eastSun);
  float sunsetW = 1.0 - sunriseW;

  // High mountain peaks catch grazing sunlight slightly longer (Alpine Glow / 余晖延迟)
  float ndlAlpen = ndlGeom + elev * land * 0.075;

  // Cloud density directly overhead & shadow projection toward the Sun
  float cloudClear = 1.0 - smoothstep(0.04, 0.16, acos(clamp(dot(normalize(vLocalDir), uFocusDir), -1.0, 1.0))) * uFocusWeight;
  float cloudOver = sampleClouds(vLocalDir, uTime) * uCloudsEnabled * cloudClear;
  vec3 shadowDir = normalize(vLocalDir + L * 0.026);
  float cShadow = sampleClouds(shadowDir, uTime) * uCloudsEnabled * cloudClear * 0.18;

  // Asymmetric sunrise (clean apricot-peach & Venus belt) vs sunset (rich molten amber-crimson & royal indigo)
  vec3 sunRiseWarm = mix(uTwilightWarm, vec3(0.98, 0.78, 0.62), 0.45);
  vec3 sunSetWarm  = mix(uTwilightWarm, vec3(0.96, 0.46, 0.24), 0.48);
  vec3 twiWarmCol  = mix(sunSetWarm, sunRiseWarm, sunriseW);

  vec3 sunRiseRose = mix(uTwilightRose, vec3(0.86, 0.60, 0.68), 0.40);
  vec3 sunSetRose  = mix(uTwilightRose, vec3(0.78, 0.26, 0.42), 0.46);
  vec3 twiRoseCol  = mix(sunSetRose, sunRiseRose, sunriseW);

  vec3 sunRiseBlue = mix(uTwilightColor, vec3(0.24, 0.42, 0.76), 0.45);
  vec3 sunSetBlue  = mix(uTwilightColor, vec3(0.15, 0.22, 0.56), 0.50);
  vec3 twiBlueCol  = mix(sunSetBlue, sunRiseBlue, sunriseW);

  // Relief shading with rich daylight fidelity & warm-key vs cool-indigo shadow contrast along terminator
  float reliefWrap = clamp((ndlRelief + 0.22) / 1.22, 0.0, 1.0);
  float shadowSide = 1.0 - smoothstep(-0.22, 0.34, ndlRelief);

  float sunLowWarm = exp(-pow((ndlAlpen - 0.10) * 4.4, 2.0)) * uTerminatorEnabled;
  vec3 effSunColor = mix(uSunColor, twiWarmCol * 1.18, sunLowWarm * (0.44 + 0.18 * sunsetW));

  vec3 dayDirect = effSunColor * (0.32 + 0.66 * smoothstep(0.0, 1.0, reliefWrap)) * min(uSunIntensity, 1.08);
  vec3 shadowFillTint = mix(uAmbientCool, twiBlueCol * 1.35, sunLowWarm * 0.48);
  vec3 dayFill = shadowFillTint * (0.14 * shadowSide);
  vec3 litDayTerm = dayCol * (dayDirect + dayFill) * (1.0 - cShadow * smoothstep(-0.10, 0.36, ndlGeom));
  // Soft ACES-friendly highlight shoulder prevents desert/snow clipping while preserving hue saturation
  litDayTerm = litDayTerm / (1.0 + max(litDayTerm - vec3(0.68), vec3(0.0)) * 0.52);

  // Bright crisp daylight when terminator is OFF
  float reliefShade = mix(1.0, 0.84 + 0.28 * smoothstep(0.0, 1.0, reliefWrap), min(1.0, uReliefStrength * 0.92));
  vec3 litDayClear = dayCol * mix(vec3(1.0), uSunColor, 0.16) * reliefShade * (1.0 - cShadow * 0.36);

  vec3 litDay = mix(litDayClear, litDayTerm, uTerminatorEnabled);

  // Physically plausible Schlick Fresnel ocean sun glint -> turns warm liquid gold at sunrise/sunset!
  float waveA = vnoise3(vLocalDir * 190.0 + vec3(uTime * 0.18, 0.0, -uTime * 0.12)) - 0.5;
  float waveB = vnoise3(vLocalDir * 340.0 + vec3(-uTime * 0.12, uTime * 0.16, 0.0)) - 0.5;
  vec3 Nwater = normalize(N + (T * (waveA * 0.022) + B * (waveB * 0.022)) * poleNormalFade);
  vec3 H = normalize(L + V);
  float schlick = 0.03 + 0.97 * pow(1.0 - ndv, 4.2);
  float specPow = mix(96.0, 28.0, rough);
  float oceanMaskSpec = (1.0 - smoothstep(0.15, 0.55, land)) * uOceanShininess;
  float glintBroad = pow(max(dot(Nwater, H), 0.0), specPow * 0.45) * 0.34;
  float glintTight = pow(max(dot(Nwater, H), 0.0), specPow * 1.45) * 0.92;
  float oceanSpec = (glintBroad + glintTight) * (0.45 + 0.55 * schlick) * oceanMaskSpec;
  vec3 glitterColor = mix(effSunColor, twiWarmCol * 1.28, sunLowWarm * 0.72);
  litDay += glitterColor * oceanSpec * smoothstep(-0.08, 0.32, ndlGeom) * mix(0.42, 0.88, uTerminatorEnabled);

  // --- REALISTIC HDR-CALIBRATED NASA BLACK MARBLE CITY LIGHTS ---
  // Lift JPEG perceptually ONLY to subtract the compression haze floor cleanly, keeping deserts/oceans pitch dark!
  vec3 cityPercep = pow(max(cityRaw, vec3(0.0)), vec3(1.0 / 2.2));
  float rawCityLum = dot(cityPercep, vec3(0.30, 0.52, 0.18));
  float cleanLum = max(rawCityLum - 0.12, 0.0) / 0.88;
  // Strictly keep uninhabited oceans dark (tiny coastal island bleed stays faint)
  float landClip = mix(0.05, 1.0, smoothstep(0.08, 0.46, land));

  // Extreme true-to-life population dynamic range (quiet countryside -> fine highway webs -> jewel metro cores)
  float townWeb = pow(smoothstep(0.02, 0.36, cleanLum), 1.65) * 0.30;
  float urbanCluster = pow(smoothstep(0.16, 0.68, cleanLum), 1.45) * 0.58;
  float metroCore = pow(smoothstep(0.48, 0.96, cleanLum), 1.85) * 1.08;

  // High-frequency 3D spherical street/neighborhood sparkle breaks up "flat bitmap" texture blur!
  float microA = vnoise3(vLocalDir * 240.0 + vec3(1.7, 3.2, 5.1));
  float microB = vnoise3(vLocalDir * 520.0 - vec3(4.3, 1.9, 2.7));
  float microSpark = smoothstep(0.28, 0.84, microA * 0.62 + microB * 0.38);
  // Sparse towns & suburbs carve into crisp twinkling pinpoints; dense downtown cores remain luminous
  float carveDetail = mix(mix(0.20, 1.52, microSpark), 1.04, smoothstep(0.44, 0.86, cleanLum));
  float cityMask = (townWeb + urbanCluster + metroCore) * carveDetail * landClip;

  // Subtle slow asynchronous twinkle (stronger on tiny scattered towns, calm on big metros)
  float twinkleSeed = vnoise3(vLocalDir * 135.0 + vec3(3.1, 7.4, 2.2));
  float twinkleAmp = mix(0.16, 0.04, smoothstep(0.35, 0.80, cleanLum));
  float twinkle = 1.0 + twinkleAmp * sin(uTime * (1.1 + twinkleSeed * 1.6) + twinkleSeed * 6.28318);
  cityMask *= twinkle;

  // Real color temperature stratification: deep sodium amber (2200K) -> honey gold -> modern CBD warm-white (4800K)
  vec3 sodiumAmber = uCityLightWarm * vec3(0.84, 0.64, 0.42);
  vec3 cityColor = mix(sodiumAmber, uCityLightWarm * 1.06, smoothstep(0.10, 0.42, cleanLum));
  vec3 metroWhite = mix(uCityLightCore, vec3(0.95, 0.96, 1.0), 0.16);
  cityColor = mix(cityColor, metroWhite, smoothstep(0.46, 0.88, cleanLum));

  // Real atmospheric limb extinction: near horizon, lights soften & warm through thicker air column
  float limbWarm = pow(1.0 - ndv, 2.2);
  float limbAtten = mix(1.0, 0.48, limbWarm);
  cityColor = mix(cityColor, sodiumAmber * 1.1, limbWarm * 0.42);

  // Real cloud occlusion & diffused beneath-cloud warm bounce (creates true 3D depth!)
  float cloudAtten = 1.0 - smoothstep(0.08, 0.88, cloudOver) * 0.72;
  vec3 cloudCityDiffuse = uCityLightWarm * smoothstep(0.14, 0.78, cleanLum) * cloudOver * 0.18 * landClip;

  // Cities emerge quietly during civil/nautical blue hour (never blasting in bright daylight!)
  float nightVisTerm = smoothstep(0.05, -0.19, ndlGeom);
  float nightVis = mix(mix(uAlwaysCityLights * 0.92, nightVisTerm, 1.0), 1.0, uNightWeight);
  float cityVisWeight = mix(uAlwaysCityLights * 0.7, nightVis, uTerminatorEnabled);
  vec3 cityGlow = (cityColor * cityMask * cloudAtten + cloudCityDiffuse) * uCityLightIntensity * uCityBoost * cityVisWeight * limbAtten;

  // --- DEEP VELVETY NIGHT HEMISPHERE (true dark wilderness so populated corridors sparkle!) ---
  vec3 darkBaseRaw = texture2D(uDarkMap, vEqUv).rgb;
  vec3 nightBase = mix(uNightOcean, uNightLand, smoothstep(0.15, 0.65, land));
  vec3 nightRelief = mix(nightBase, nightBase * (0.74 + 0.56 * elev), 0.65 * land);
  vec3 nightDarkCanvas = mix(nightRelief, darkBaseRaw * 0.18 + nightRelief * 0.86, 0.28);
  // Whisper of moonlight on high mountain crests & polar ice sheets only
  float iceCapHint = smoothstep(0.76, 0.96, abs(vLocalDir.y)) * land;
  nightDarkCanvas += dayCol * (0.014 + 0.028 * elev * elev + 0.036 * iceCapHint);
  // Tight, restrained local ground glow only around true dense metro cores (never broad flat blotches)
  vec3 cityGroundBounce = uCityLightWarm * pow(smoothstep(0.28, 0.82, cleanLum), 1.9) * 0.055 * landClip * uCityBoost * cityVisWeight;

  // Synchronized polar aurora ground & ice bounce glow
  float absLat = abs(vLocalDir.y);
  float auroraZone = exp(-pow((absLat - 0.90) / 0.105, 2.0));
  float auroraWave = 0.55 + 0.45 * sin(atan(vLocalDir.z, vLocalDir.x) * 3.0 + uTime * 0.32);
  float auroraFlicker = 0.72 + 0.28 * vnoise3(vLocalDir * 6.5 + vec3(uTime * 0.22, 0.0, -uTime * 0.16));
  vec3 polarBounceCol = mix(uAuroraLow, uAuroraHigh, smoothstep(0.92, 0.985, absLat) * 0.55);
  vec3 polarGlow = polarBounceCol * auroraZone * auroraWave * auroraFlicker * 0.26 * uAuroraEnabled * uAuroraBoost * (0.48 + 0.55 * elev + 0.32 * iceCapHint) * nightVis;

  vec3 nightCol = nightDarkCanvas + cityGroundBounce + cityGlow + polarGlow;

  // Smooth blend across Day (uTerm=0,uNight=0), Day/Night Fusion (uTerm=1,uNight=0), and Full Night (uNight=1)
  float dayFactor = smoothstep(-0.16, 0.14, ndlAlpen);
  float effDay = mix(mix(1.0, dayFactor, uTerminatorEnabled), 0.0, uNightWeight);
  vec3 col = mix(nightCol, litDay, effDay);

  // Subtle peak-only twilight city twinkle right at late dusk (no double-counting!)
  float lateDusk = smoothstep(0.02, -0.10, ndlGeom) * smoothstep(-0.22, -0.06, ndlGeom) * uTerminatorEnabled * (1.0 - uNightWeight);
  col += cityColor * metroCore * cloudAtten * uCityLightIntensity * uCityBoost * lateDusk * 0.28 * effDay * limbAtten;

  // --- PHYSICAL ASYMMETRIC SUNRISE / SUNSET TERMINATOR SPECTRUM ---
  // Golden sunlit lip (delayed on high peaks!) -> Rose-coral afterglow -> Nautical cobalt blue hour
  float twiMask = uTerminatorEnabled * (1.0 - uNightWeight);
  float twiGoldWidth = mix(7.2, 8.6, sunriseW);
  float twiGold = exp(-pow((ndlAlpen - 0.075) * twiGoldWidth, 2.0)) * twiMask;
  float twiRose = exp(-pow((ndlAlpen + 0.012) * mix(8.2, 9.8, sunriseW), 2.0)) * twiMask;
  float twiBlue = exp(-pow((ndlGeom + 0.115) * 6.2, 2.0)) * twiMask;
  float sunsetRichness = mix(1.22, 0.90, sunriseW);
  vec3 twiScatter = (
    twiWarmCol * twiGold * 0.25 * sunsetRichness +
    twiRoseCol * twiRose * 0.23 * sunsetRichness +
    twiBlueCol * twiBlue * 0.29
  ) * (0.56 + 0.48 * elev + 0.14 * (1.0 - land));
  // Subtle alpine glow kiss on sunlit snow & high ridges right along the twilight line
  float alpineKiss = exp(-pow((ndlAlpen - 0.01) * 11.0, 2.0)) * smoothstep(0.32, 0.85, elev) * land * twiMask;
  col += twiScatter + mix(twiWarmCol, twiRoseCol, 0.45) * alpineKiss * 0.22 * sunsetRichness;

  // Subtle Rayleigh + Mie Fresnel horizon grazing veil (keeps continents crisp, glows golden at dusk!)
  float fresnel = pow(1.0 - ndv, 4.4);
  float rimDay = mix(smoothstep(-0.32, 0.55, ndlGeom), 0.16, uNightWeight);
  vec3 rimCol = mix(twiBlueCol * 1.15, uAtmoInner, rimDay);
  rimCol = mix(rimCol, twiWarmCol * 1.12, twiGold * 0.72);
  rimCol = mix(rimCol, twiRoseCol * 1.15, twiRose * 0.52);
  float rimSunBias = mix(mix(0.85, 0.36 + 0.64 * rimDay, uTerminatorEnabled), 0.58, uNightWeight);
  col = mix(col, rimCol, fresnel * 0.38 * uAtmoStrength * rimSunBias);

  // Subtle exposure multiplier from user tuning drawer
  col *= uExposure;

  if (uDirectOutput > 0.5) {
    col = (col * (2.51 * col + 0.03)) / (col * (2.43 * col + 0.59) + 0.14);
    col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
  }
`;

export interface SharedEarthUniforms {
  uNormalMap: { value: THREE.DataTexture };
  uDataMap: { value: THREE.DataTexture };
  uNightMap: { value: THREE.Texture };
  uDarkMap: { value: THREE.Texture };
  uSunDir: { value: THREE.Vector3 };
  uTime: { value: number };
  uTerminatorEnabled: { value: number };
  uNightWeight: { value: number };
  uCloudsEnabled: { value: number };
  uAuroraEnabled: { value: number };
  uCityBoost: { value: number };
  uAuroraBoost: { value: number };
  uExposure: { value: number };
  uFocusDir: { value: THREE.Vector3 };
  uFocusWeight: { value: number };
  uNightOcean: { value: THREE.Color };
  uNightLand: { value: THREE.Color };
  uCityLightCore: { value: THREE.Color };
  uCityLightWarm: { value: THREE.Color };
  uCityLightIntensity: { value: number };
  uAlwaysCityLights: { value: number };
  uTwilightColor: { value: THREE.Color };
  uTwilightRose: { value: THREE.Color };
  uTwilightWarm: { value: THREE.Color };
  uAtmoInner: { value: THREE.Color };
  uAtmoStrength: { value: number };
  uAuroraLow: { value: THREE.Color };
  uAuroraHigh: { value: THREE.Color };
  uOceanShininess: { value: number };
  uReliefStrength: { value: number };
  uSunIntensity: { value: number };
  uSunColor: { value: THREE.Color };
  uAmbientCool: { value: THREE.Color };
  uAlbedoSaturation: { value: number };
  uAlbedoContrast: { value: number };
  uAlbedoBrightness: { value: number };
  uTileSat: { value: number };
  uTileCon: { value: number };
  uTileBri: { value: number };
  uTilePivot: { value: number };
  uReplaceWhiteOcean: { value: number };
  uSeaDeep: { value: THREE.Color };
  uSeaMid: { value: THREE.Color };
  uSeaShelf: { value: THREE.Color };
  uDirectOutput: { value: number };
}

export function createSharedEarthUniforms(
  palette: StylePalette,
  mood: MoodPreset,
  normalMap: THREE.DataTexture,
  dataMap: THREE.DataTexture,
  nightMap: THREE.Texture,
  darkMap: THREE.Texture,
  sunDir: THREE.Vector3
): SharedEarthUniforms {
  return {
    uNormalMap: { value: normalMap },
    uDataMap: { value: dataMap },
    uNightMap: { value: nightMap },
    uDarkMap: { value: darkMap },
    uSunDir: { value: sunDir.clone().normalize() },
    uTime: { value: 0 },
    uTerminatorEnabled: { value: palette.defaultTerminator ? 1.0 : 0.0 },
    uNightWeight: { value: 0.0 },
    uCloudsEnabled: { value: 1.0 },
    uAuroraEnabled: { value: palette.defaultAurora ? 1.0 : 0.0 },
    uCityBoost: { value: 1.0 },
    uAuroraBoost: { value: 1.0 },
    uExposure: { value: 1.0 },
    uFocusDir: { value: new THREE.Vector3(0, 1, 0) },
    uFocusWeight: { value: 0.0 },
    uNightOcean: { value: new THREE.Color(mood.nightOcean) },
    uNightLand: { value: new THREE.Color(mood.nightLand) },
    uCityLightCore: { value: new THREE.Color(mood.cityLightCore) },
    uCityLightWarm: { value: new THREE.Color(mood.cityLightWarm) },
    uCityLightIntensity: { value: mood.cityLightIntensity },
    uAlwaysCityLights: { value: palette.alwaysShowCityLights ? 1.0 : 0.0 },
    uTwilightColor: { value: new THREE.Color(mood.twilightColor) },
    uTwilightRose: { value: new THREE.Color(mood.twilightRose) },
    uTwilightWarm: { value: new THREE.Color(mood.twilightWarm) },
    uAtmoInner: { value: new THREE.Color(mood.atmosphereInner) },
    uAtmoStrength: { value: mood.atmosphereStrength },
    uAuroraLow: { value: new THREE.Color(mood.auroraColorLow) },
    uAuroraHigh: { value: new THREE.Color(mood.auroraColorHigh) },
    uOceanShininess: { value: palette.oceanShininess },
    uReliefStrength: { value: palette.reliefStrength },
    uSunIntensity: { value: palette.sunIntensity },
    uSunColor: { value: new THREE.Color(palette.sunColor) },
    uAmbientCool: { value: new THREE.Color(palette.ambientCool) },
    uAlbedoSaturation: { value: palette.albedoSaturation },
    uAlbedoContrast: { value: palette.albedoContrast },
    uAlbedoBrightness: { value: palette.albedoBrightness },
    uTileSat: { value: 0.0 },
    uTileCon: { value: 0.0 },
    uTileBri: { value: 0.0 },
    uTilePivot: { value: 0.0 },
    uReplaceWhiteOcean: { value: 0.0 },
    uSeaDeep: { value: new THREE.Color('#4aa8d1') },
    uSeaMid: { value: new THREE.Color('#69c2e0') },
    uSeaShelf: { value: new THREE.Color('#e3f5f7') },
    uDirectOutput: { value: 0.0 },
  };
}

// 1. Base Earth Sphere Shader
export function createEarthMaterial(
  palette: StylePalette,
  mood: MoodPreset,
  dayMap: THREE.Texture,
  normalMap: THREE.DataTexture,
  dataMap: THREE.DataTexture,
  nightMap: THREE.Texture,
  darkMap: THREE.Texture,
  sunDir: THREE.Vector3
): THREE.ShaderMaterial {
  const shared = createSharedEarthUniforms(palette, mood, normalMap, dataMap, nightMap, darkMap, sunDir);
  return new THREE.ShaderMaterial({
    uniforms: {
      ...shared,
      uDayMap: { value: dayMap },
    },
    vertexShader: /* glsl */ `
      varying vec2 vEqUv;
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;
      varying vec3 vLocalDir;

      void main() {
        vEqUv = uv;
        vLocalDir = normalize(position);
        vec4 worldPosition = modelMatrix * vec4(position, 1.0);
        vWorldPos = worldPosition.xyz;
        vWorldNormal = normalize(mat3(modelMatrix) * normal);
        gl_Position = projectionMatrix * viewMatrix * worldPosition;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform sampler2D uDayMap;
      uniform sampler2D uNormalMap;
      uniform sampler2D uDataMap;
      uniform sampler2D uNightMap;
      uniform sampler2D uDarkMap;
      uniform vec3 uSunDir;
      uniform float uTime;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;
      uniform float uCloudsEnabled;
      uniform float uAuroraEnabled;
      uniform float uCityBoost;
      uniform float uAuroraBoost;
      uniform float uExposure;
      uniform vec3 uFocusDir;
      uniform float uFocusWeight;
      uniform vec3 uNightOcean;
      uniform vec3 uNightLand;
      uniform vec3 uCityLightCore;
      uniform vec3 uCityLightWarm;
      uniform float uCityLightIntensity;
      uniform float uAlwaysCityLights;
      uniform vec3 uTwilightColor;
      uniform vec3 uTwilightRose;
      uniform vec3 uTwilightWarm;
      uniform vec3 uAtmoInner;
      uniform float uAtmoStrength;
      uniform vec3 uAuroraLow;
      uniform vec3 uAuroraHigh;
      uniform float uOceanShininess;
      uniform float uReliefStrength;
      uniform float uSunIntensity;
      uniform vec3 uSunColor;
      uniform vec3 uAmbientCool;
      uniform float uAlbedoSaturation;
      uniform float uAlbedoContrast;
      uniform float uAlbedoBrightness;
      uniform float uTileSat;
      uniform float uTileCon;
      uniform float uTileBri;
      uniform float uTilePivot;
      uniform float uReplaceWhiteOcean;
      uniform vec3 uSeaDeep;
      uniform vec3 uSeaMid;
      uniform vec3 uSeaShelf;
      uniform float uDirectOutput;

      varying vec2 vEqUv;
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;
      varying vec3 vLocalDir;

      ${NOISE_3D_GLSL}

      void main() {
        vec3 albedo = texture2D(uDayMap, vEqUv).rgb;
        ${EARTH_SHADE_BODY_GLSL}
        gl_FragColor = vec4(col, 1.0);
      }
    `,
  });
}

export interface TileShadeOverrides {
  sat?: number;
  con?: number;
  bri?: number;
  pivot?: number;
  replaceWhiteOcean?: boolean;
  seaDeep?: string;
  seaMid?: string;
  seaShelf?: string;
}

// 1b. Curved Spherical Slippy Map Tile Patch Shader (shares EVERY lighting uniform object!)
export function createTilePatchMaterial(
  baseUniforms: SharedEarthUniforms,
  tileTexture: THREE.Texture,
  overrides?: TileShadeOverrides
): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    uniforms: {
      uTileMap: { value: tileTexture },
      uOpacity: { value: 0.0 },
      uNormalMap: baseUniforms.uNormalMap,
      uDataMap: baseUniforms.uDataMap,
      uNightMap: baseUniforms.uNightMap,
      uDarkMap: baseUniforms.uDarkMap,
      uSunDir: baseUniforms.uSunDir,
      uTime: baseUniforms.uTime,
      uTerminatorEnabled: baseUniforms.uTerminatorEnabled,
      uNightWeight: baseUniforms.uNightWeight,
      uCloudsEnabled: baseUniforms.uCloudsEnabled,
      uAuroraEnabled: baseUniforms.uAuroraEnabled,
      uCityBoost: baseUniforms.uCityBoost,
      uAuroraBoost: baseUniforms.uAuroraBoost,
      uExposure: baseUniforms.uExposure,
      uFocusDir: baseUniforms.uFocusDir,
      uFocusWeight: baseUniforms.uFocusWeight,
      uNightOcean: baseUniforms.uNightOcean,
      uNightLand: baseUniforms.uNightLand,
      uCityLightCore: baseUniforms.uCityLightCore,
      uCityLightWarm: baseUniforms.uCityLightWarm,
      uCityLightIntensity: baseUniforms.uCityLightIntensity,
      uAlwaysCityLights: baseUniforms.uAlwaysCityLights,
      uTwilightColor: baseUniforms.uTwilightColor,
      uTwilightRose: baseUniforms.uTwilightRose,
      uTwilightWarm: baseUniforms.uTwilightWarm,
      uAtmoInner: baseUniforms.uAtmoInner,
      uAtmoStrength: baseUniforms.uAtmoStrength,
      uAuroraLow: baseUniforms.uAuroraLow,
      uAuroraHigh: baseUniforms.uAuroraHigh,
      uOceanShininess: baseUniforms.uOceanShininess,
      uReliefStrength: baseUniforms.uReliefStrength,
      uSunIntensity: baseUniforms.uSunIntensity,
      uSunColor: baseUniforms.uSunColor,
      uAmbientCool: baseUniforms.uAmbientCool,
      uAlbedoSaturation: baseUniforms.uAlbedoSaturation,
      uAlbedoContrast: baseUniforms.uAlbedoContrast,
      uAlbedoBrightness: baseUniforms.uAlbedoBrightness,
      uTileSat: { value: overrides?.sat ?? 0.0 },
      uTileCon: { value: overrides?.con ?? 0.0 },
      uTileBri: { value: overrides?.bri ?? 0.0 },
      uTilePivot: { value: overrides?.pivot ?? 0.0 },
      uReplaceWhiteOcean: { value: overrides?.replaceWhiteOcean ? 1.0 : 0.0 },
      uSeaDeep: { value: new THREE.Color(overrides?.seaDeep ?? '#4aa8d1') },
      uSeaMid: { value: new THREE.Color(overrides?.seaMid ?? '#69c2e0') },
      uSeaShelf: { value: new THREE.Color(overrides?.seaShelf ?? '#e3f5f7') },
      uDirectOutput: baseUniforms.uDirectOutput,
    },
    vertexShader: /* glsl */ `
      attribute vec2 aEqUv;
      varying vec2 vTileUv;
      varying vec2 vEqUv;
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;
      varying vec3 vLocalDir;

      void main() {
        vTileUv = uv;
        vEqUv = aEqUv;
        vLocalDir = normalize(position);
        vec4 worldPosition = modelMatrix * vec4(position, 1.0);
        vWorldPos = worldPosition.xyz;
        vWorldNormal = normalize(mat3(modelMatrix) * normal);
        gl_Position = projectionMatrix * viewMatrix * worldPosition;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform sampler2D uTileMap;
      uniform float uOpacity;
      uniform sampler2D uNormalMap;
      uniform sampler2D uDataMap;
      uniform sampler2D uNightMap;
      uniform sampler2D uDarkMap;
      uniform vec3 uSunDir;
      uniform float uTime;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;
      uniform float uCloudsEnabled;
      uniform float uAuroraEnabled;
      uniform float uCityBoost;
      uniform float uAuroraBoost;
      uniform float uExposure;
      uniform vec3 uFocusDir;
      uniform float uFocusWeight;
      uniform vec3 uNightOcean;
      uniform vec3 uNightLand;
      uniform vec3 uCityLightCore;
      uniform vec3 uCityLightWarm;
      uniform float uCityLightIntensity;
      uniform float uAlwaysCityLights;
      uniform vec3 uTwilightColor;
      uniform vec3 uTwilightRose;
      uniform vec3 uTwilightWarm;
      uniform vec3 uAtmoInner;
      uniform float uAtmoStrength;
      uniform vec3 uAuroraLow;
      uniform vec3 uAuroraHigh;
      uniform float uOceanShininess;
      uniform float uReliefStrength;
      uniform float uSunIntensity;
      uniform vec3 uSunColor;
      uniform vec3 uAmbientCool;
      uniform float uAlbedoSaturation;
      uniform float uAlbedoContrast;
      uniform float uAlbedoBrightness;
      uniform float uTileSat;
      uniform float uTileCon;
      uniform float uTileBri;
      uniform float uTilePivot;
      uniform float uReplaceWhiteOcean;
      uniform vec3 uSeaDeep;
      uniform vec3 uSeaMid;
      uniform vec3 uSeaShelf;
      uniform float uDirectOutput;

      varying vec2 vTileUv;
      varying vec2 vEqUv;
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;
      varying vec3 vLocalDir;

      ${NOISE_3D_GLSL}

      void main() {
        vec4 tileSample = texture2D(uTileMap, vTileUv);
        vec3 albedo = tileSample.rgb;
        ${EARTH_SHADE_BODY_GLSL}
        // Feather out smoothly from 81.8° -> 85.0° before the Web Mercator cutoff (±85.0511°)
        float mercEdgeFade = 1.0 - smoothstep(0.9895, 0.9960, abs(vLocalDir.y));
        float alpha = uOpacity * tileSample.a * mercEdgeFade;
        if (alpha < 0.01) discard;
        gl_FragColor = vec4(col, alpha);
      }
    `,
    transparent: true,
    depthWrite: false,
    polygonOffset: true,
    polygonOffsetFactor: -1,
    polygonOffsetUnits: -1,
  });
}

// 2. Dual-Deck Volumetric Cloud Layer (swirling cumulus + wispy cirrus + asymmetric sunrise/sunset alpenglow + night city under-glow)
export function createCloudMaterial(
  palette: StylePalette,
  mood: MoodPreset,
  sunDir: THREE.Vector3,
  nightMap: THREE.Texture
): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    uniforms: {
      uSunDir: { value: sunDir.clone().normalize() },
      uNightMap: { value: nightMap },
      uTime: { value: 0 },
      uLayerFade: { value: 1.0 },
      uCloudDensity: { value: 1.0 },
      uTerminatorEnabled: { value: 1.0 },
      uNightWeight: { value: 0.0 },
      uAuroraEnabled: { value: 0.0 },
      uCityBoost: { value: 1.0 },
      uCityLightWarm: { value: new THREE.Color(mood.cityLightWarm) },
      uFocusDir: { value: new THREE.Vector3(0, 1, 0) },
      uFocusWeight: { value: 0.0 },
      uDayColor: { value: new THREE.Color(mood.cloudDayColor) },
      uShadowColor: { value: new THREE.Color(mood.cloudShadowColor) },
      uTwilightColor: { value: new THREE.Color(mood.cloudTwilightColor) },
      uTwilightRose: { value: new THREE.Color(mood.twilightRose) },
      uNightColor: { value: new THREE.Color(mood.cloudNightColor) },
      uAuroraLow: { value: new THREE.Color(mood.auroraColorLow) },
      uOpacity: { value: palette.cloudOpacity },
    },
    vertexShader: /* glsl */ `
      varying vec2 vEqUv;
      varying vec3 vLocalDir;
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;

      void main() {
        vEqUv = uv;
        vLocalDir = normalize(position);
        vec4 worldPos = modelMatrix * vec4(position, 1.0);
        vWorldPos = worldPos.xyz;
        vWorldNormal = normalize(mat3(modelMatrix) * normal);
        gl_Position = projectionMatrix * viewMatrix * worldPos;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform vec3 uSunDir;
      uniform sampler2D uNightMap;
      uniform float uTime;
      uniform float uLayerFade;
      uniform float uCloudDensity;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;
      uniform float uAuroraEnabled;
      uniform float uCityBoost;
      uniform vec3 uCityLightWarm;
      uniform vec3 uFocusDir;
      uniform float uFocusWeight;
      uniform vec3 uDayColor;
      uniform vec3 uShadowColor;
      uniform vec3 uTwilightColor;
      uniform vec3 uTwilightRose;
      uniform vec3 uNightColor;
      uniform vec3 uAuroraLow;
      uniform float uOpacity;

      varying vec2 vEqUv;
      varying vec3 vLocalDir;
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;

      ${NOISE_3D_GLSL}

      void main() {
        vec3 N = normalize(vWorldNormal);
        vec3 V = normalize(cameraPosition - vWorldPos);
        vec3 L = normalize(uSunDir);

        float cumulus = sampleClouds(vLocalDir, uTime);
        float cirrus = sampleCirrus(vLocalDir, uTime) * 0.42;
        float cloud = clamp(cumulus + cirrus * (1.0 - cumulus * 0.65), 0.0, 1.0);
        if (cloud < 0.02) discard;

        // Clear clouds smoothly around zoomed-in hiking destination
        float angDist = acos(clamp(dot(normalize(vLocalDir), normalize(uFocusDir)), -1.0, 1.0));
        float focusClear = mix(1.0, smoothstep(0.08, 0.28, angDist), uFocusWeight);

        // Self-shadow thickness gradient offset slightly toward the Sun
        float cloudTowardSun = sampleClouds(normalize(vLocalDir + L * 0.032), uTime);
        float puffRelief = clamp(0.65 + (cumulus - cloudTowardSun) * 0.85, 0.25, 1.25);

        // East tangent for asymmetric Sunrise (朝阳) vs Sunset (夕阳) cloud coloration
        vec3 T = cross(vec3(0.0, 1.0, 0.0), N);
        float tLen = length(T);
        T = tLen > 0.001 ? T / tLen : vec3(1.0, 0.0, 0.0);
        float sunriseW = smoothstep(-0.32, 0.32, dot(T, L) * smoothstep(0.05, 0.35, tLen));

        vec3 cloudRiseGold = mix(uTwilightColor, vec3(1.0, 0.84, 0.68), 0.48);
        vec3 cloudSetFire  = mix(uTwilightColor, vec3(0.98, 0.48, 0.28), 0.48);
        vec3 twiCloudWarm  = mix(cloudSetFire, cloudRiseGold, sunriseW);
        vec3 twiCloudRose  = mix(mix(uTwilightRose, vec3(0.84, 0.28, 0.44), 0.42), uTwilightRose, sunriseW);

        float ndl = dot(N, L);
        float dayLit = mix(mix(1.0, smoothstep(-0.20, 0.30, ndl), uTerminatorEnabled), 0.0, uNightWeight);
        float twiGold = exp(-pow((ndl - 0.025) * 5.6, 2.0)) * uTerminatorEnabled * (1.0 - uNightWeight);
        float twiRose = exp(-pow((ndl + 0.065) * 6.2, 2.0)) * uTerminatorEnabled * (1.0 - uNightWeight);
        // Backlit thin-cloud silver/gold edge boost along terminator
        float thinEdge = mix(1.0, 1.38, smoothstep(0.65, 0.12, cloud) * twiGold);

        vec3 storyCloud = mix(uShadowColor, uDayColor, clamp(puffRelief * 0.85, 0.0, 1.0));
        // Subtle moonlight, polar aurora bounce, AND warm city-light illumination from below at night!
        float absLat = abs(vLocalDir.y);
        float polBounce = exp(-pow((absLat - 0.90) / 0.12, 2.0)) * uAuroraEnabled * 0.30;
        vec3 cRaw = pow(max(texture2D(uNightMap, vEqUv).rgb, vec3(0.0)), vec3(1.0 / 2.2));
        float cCity = max(dot(cRaw, vec3(0.30, 0.52, 0.18)) - 0.18, 0.0) / 0.82;
        vec3 cityUnderGlow = uCityLightWarm * pow(smoothstep(0.06, 0.85, cCity), 1.45) * 0.34 * uCityBoost * (0.45 + 0.55 * cloud);
        vec3 nightCloud = uNightColor * (0.82 + 0.32 * cirrus) + uAuroraLow * polBounce * (1.0 - dayLit) + cityUnderGlow * (1.0 - dayLit);

        vec3 col = mix(nightCloud, storyCloud, dayLit);
        float sunsetBoost = mix(1.22, 0.92, sunriseW);
        col = mix(col, twiCloudWarm * 1.16 * thinEdge, twiGold * 0.72 * sunsetBoost);
        col = mix(col, twiCloudRose * 1.06, twiRose * 0.48 * sunsetBoost);

        // Crisp translucent silver-lining along planet horizon limb
        float limb = 0.84 + 0.34 * pow(1.0 - max(dot(N, V), 0.0), 2.4);
        float alpha = pow(cloud, 0.88) * focusClear * uOpacity * uCloudDensity * uLayerFade * mix(0.30, 1.0, dayLit * 0.82 + twiGold * 0.58) * limb;
        alpha = min(alpha, 0.58);
        if (alpha < 0.01) discard;

        gl_FragColor = vec4(col, alpha);
      }
    `,
    transparent: true,
    depthWrite: false,
  });
}

// 3a. Front-Side Inner Atmospheric Scattering Limb Veil (ISS sapphire-cyan air cushion!)
export function createInnerAtmosphereMaterial(
  mood: MoodPreset,
  sunDir: THREE.Vector3
): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    uniforms: {
      uInnerColor: { value: new THREE.Color(mood.atmosphereInner) },
      uTwilightColor: { value: new THREE.Color(mood.atmosphereTwilight) },
      uTwilightRose: { value: new THREE.Color(mood.twilightRose) },
      uStrength: { value: mood.atmosphereStrength },
      uSunDir: { value: sunDir.clone().normalize() },
      uTerminatorEnabled: { value: 1.0 },
      uNightWeight: { value: 0.0 },
    },
    vertexShader: /* glsl */ `
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;
      void main() {
        vec4 worldPos = modelMatrix * vec4(position, 1.0);
        vWorldPos = worldPos.xyz;
        vWorldNormal = normalize(mat3(modelMatrix) * normal);
        gl_Position = projectionMatrix * viewMatrix * worldPos;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform vec3 uInnerColor;
      uniform vec3 uTwilightColor;
      uniform vec3 uTwilightRose;
      uniform float uStrength;
      uniform vec3 uSunDir;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;

      void main() {
        vec3 N = normalize(vWorldNormal);
        vec3 V = normalize(cameraPosition - vWorldPos);
        vec3 L = normalize(uSunDir);

        float ndv = max(dot(N, V), 0.0);
        float limb = pow(1.0 - ndv, 3.6);
        float ndl = dot(N, L);
        vec3 T = cross(vec3(0.0, 1.0, 0.0), N);
        float tLen = length(T);
        T = tLen > 0.001 ? T / tLen : vec3(1.0, 0.0, 0.0);
        float sunriseW = smoothstep(-0.32, 0.32, dot(T, L) * smoothstep(0.05, 0.35, tLen));
        vec3 mieWarm = mix(mix(uTwilightColor, vec3(0.98, 0.48, 0.24), 0.45), mix(uTwilightColor, vec3(0.98, 0.78, 0.60), 0.45), sunriseW);
        vec3 mieRoseCol = mix(mix(uTwilightRose, vec3(0.82, 0.28, 0.44), 0.42), uTwilightRose, sunriseW);

        float dayBias = mix(mix(0.95, 0.22 + 0.78 * smoothstep(-0.34, 0.45, ndl), uTerminatorEnabled), 0.45, uNightWeight);
        float mieGold = exp(-pow((ndl - 0.02) * 4.9, 2.0)) * uTerminatorEnabled * (1.0 - uNightWeight);
        float mieRose = exp(-pow((ndl + 0.08) * 5.8, 2.0)) * uTerminatorEnabled * (1.0 - uNightWeight);

        vec3 col = mix(uInnerColor, mieWarm * 1.18, mieGold * 0.68);
        col = mix(col, mieRoseCol, mieRose * 0.40);

        float alpha = limb * 0.44 * uStrength * dayBias;
        if (alpha < 0.003) discard;
        gl_FragColor = vec4(col, alpha);
      }
    `,
    side: THREE.FrontSide,
    transparent: true,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
  });
}

// 3b. Outer Rayleigh + Mie Atmospheric Halo (BackSide additive corona)
export function createAtmosphereMaterial(
  mood: MoodPreset,
  sunDir: THREE.Vector3
): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    uniforms: {
      uOuterColor: { value: new THREE.Color(mood.atmosphereOuter) },
      uInnerColor: { value: new THREE.Color(mood.atmosphereInner) },
      uTwilightColor: { value: new THREE.Color(mood.atmosphereTwilight) },
      uStrength: { value: mood.atmosphereStrength },
      uSunDir: { value: sunDir.clone().normalize() },
      uTerminatorEnabled: { value: 1.0 },
      uNightWeight: { value: 0.0 },
    },
    vertexShader: /* glsl */ `
      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;

      void main() {
        vec4 worldPos = modelMatrix * vec4(position, 1.0);
        vWorldPos = worldPos.xyz;
        vWorldNormal = normalize(mat3(modelMatrix) * normal);
        gl_Position = projectionMatrix * viewMatrix * worldPos;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform vec3 uOuterColor;
      uniform vec3 uInnerColor;
      uniform vec3 uTwilightColor;
      uniform float uStrength;
      uniform vec3 uSunDir;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;

      varying vec3 vWorldNormal;
      varying vec3 vWorldPos;

      void main() {
        vec3 N = normalize(vWorldNormal);
        vec3 V = normalize(cameraPosition - vWorldPos);
        vec3 L = normalize(uSunDir);

        float rim = clamp(0.62 + dot(N, V), 0.0, 1.0);
        float glow = pow(rim, 4.2);
        float tightRim = pow(rim, 8.5);

        float ndl = dot(N, L);
        vec3 T = cross(vec3(0.0, 1.0, 0.0), N);
        float tLen = length(T);
        T = tLen > 0.001 ? T / tLen : vec3(1.0, 0.0, 0.0);
        float sunriseW = smoothstep(-0.32, 0.32, dot(T, L) * smoothstep(0.05, 0.35, tLen));
        vec3 mieTwiCol = mix(mix(uTwilightColor, vec3(0.98, 0.48, 0.26), 0.45), mix(uTwilightColor, vec3(0.98, 0.76, 0.62), 0.45), sunriseW);

        // Slight Mie forward-scatter brightening when camera looks toward the solar limb
        float forwardScatter = pow(max(dot(-V, L), 0.0), 4.0) * 0.35 * uTerminatorEnabled * (1.0 - uNightWeight);
        float sunBias = mix(mix(1.0, 0.24 + 0.76 * smoothstep(-0.42, 0.58, ndl), uTerminatorEnabled), 0.56, uNightWeight);
        float mieTwi = exp(-pow((ndl + 0.04) * 4.2, 2.0)) * uTerminatorEnabled * (1.0 - uNightWeight);

        vec3 col = mix(uOuterColor, uInnerColor, tightRim * 0.55);
        col = mix(col, mieTwiCol * 1.18, clamp(mieTwi * 0.68 + forwardScatter * 0.35, 0.0, 0.9));
        float alpha = (glow * 0.60 + tightRim * 0.50) * uStrength * (sunBias + forwardScatter * 0.25);
        gl_FragColor = vec4(col, alpha);
      }
    `,
    side: THREE.BackSide,
    transparent: true,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
  });
}

// 4. Physical Multi-Spectrum Folded Polar Aurora Curtain Geometry & Shader
export function createAuroraOvalGeometry(
  baseRadius: number,
  height: number,
  latDeg: number,
  waveAmp: number,
  segments = 224,
  heightSegs = 18,
  phaseOffset = 0
): THREE.BufferGeometry {
  const positions: number[] = [];
  const uvs: number[] = [];
  const indices: number[] = [];

  const latRad = THREE.MathUtils.degToRad(latDeg);

  for (let iy = 0; iy <= heightSegs; iy++) {
    const v = iy / heightSegs;
    const rScale = baseRadius + Math.pow(v, 1.08) * height;
    for (let ix = 0; ix <= segments; ix++) {
      const u = ix / segments;
      const angle = u * Math.PI * 2;
      // Richer folded S-curve aurora drapery folds (non-uniform ribbons!)
      const wobble =
        Math.sin(angle * 2.0 + phaseOffset) * waveAmp +
        Math.cos(angle * 4.0 - phaseOffset * 1.4) * (waveAmp * 0.58) +
        Math.sin(angle * 7.0 + phaseOffset * 2.3) * (waveAmp * 0.34) +
        Math.cos(angle * 11.0 - phaseOffset * 0.9) * (waveAmp * 0.16);
      const effLat = latRad + (latDeg >= 0 ? wobble : -wobble);
      const rLat = Math.cos(effLat);
      const yLat = Math.sin(effLat);

      positions.push(
        rScale * rLat * Math.cos(angle),
        rScale * yLat,
        rScale * rLat * Math.sin(angle)
      );
      uvs.push(u, v);
    }
  }

  const row = segments + 1;
  for (let iy = 0; iy < heightSegs; iy++) {
    for (let ix = 0; ix < segments; ix++) {
      const a = iy * row + ix;
      const b = a + 1;
      const c = a + row;
      const d = c + 1;
      indices.push(a, c, b);
      indices.push(b, c, d);
    }
  }

  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
  geo.setAttribute('uv', new THREE.Float32BufferAttribute(uvs, 2));
  geo.setIndex(indices);
  geo.computeVertexNormals();
  return geo;
}

export function createAuroraMaterial(
  mood: MoodPreset,
  sunDir: THREE.Vector3,
  seed = 0
): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    uniforms: {
      uTime: { value: 0 },
      uOpacity: { value: mood.auroraOpacity },
      uAuroraBoost: { value: 1.0 },
      uLayerFade: { value: 1.0 },
      uSeed: { value: seed },
      uColorEdge: { value: new THREE.Color(mood.auroraColorEdge) },
      uColorLow: { value: new THREE.Color(mood.auroraColorLow) },
      uColorMid: { value: new THREE.Color(mood.auroraColorMid) },
      uColorHigh: { value: new THREE.Color(mood.auroraColorHigh) },
      uSunDir: { value: sunDir.clone().normalize() },
      uTerminatorEnabled: { value: 1.0 },
      uNightWeight: { value: 0.0 },
    },
    vertexShader: /* glsl */ `
      uniform float uTime;
      uniform float uSeed;
      varying vec2 vUv;
      varying vec3 vWorldPos;
      varying vec3 vWorldNormal;

      void main() {
        vUv = uv;
        vec3 pos = position;
        float theta = uv.x * 6.2831853;
        // Dynamic plasma fold billowing
        float drift = sin(theta * 3.0 + uTime * 0.45 + uSeed) * 0.032
                    + sin(theta * 8.0 - uTime * 0.34 + uSeed * 1.9) * 0.016
                    + cos(theta * 14.0 + uTime * 0.24 - uSeed * 0.7) * 0.007;
        vec3 radial = normalize(vec3(pos.x, 0.0, pos.z));
        pos += radial * drift * (0.25 + uv.y * 1.05);

        vec4 worldPos = modelMatrix * vec4(pos, 1.0);
        vWorldPos = worldPos.xyz;
        vWorldNormal = normalize(mat3(modelMatrix) * normal);
        gl_Position = projectionMatrix * viewMatrix * worldPos;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform float uTime;
      uniform float uOpacity;
      uniform float uAuroraBoost;
      uniform float uLayerFade;
      uniform float uSeed;
      uniform vec3 uColorEdge;
      uniform vec3 uColorLow;
      uniform vec3 uColorMid;
      uniform vec3 uColorHigh;
      uniform vec3 uSunDir;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;

      varying vec2 vUv;
      varying vec3 vWorldPos;
      varying vec3 vWorldNormal;

      ${NOISE_3D_GLSL}

      void main() {
        float ang = vUv.x * 6.2831853;
        vec3 circ = vec3(cos(ang), sin(ang), uSeed * 0.45);

        // Domain-warped curtain folds + razor-crisp vertical magnetic field-line ray streaks
        float warp = fbm3(circ * 2.5 + vec3(uTime * 0.11, -uTime * 0.08, 0.0));
        float fineRays = fbm3(vec3(cos(ang) * 14.0, sin(ang) * 14.0, uTime * 0.18 + warp * 3.1));
        float microRays = vnoise3(vec3(cos(ang) * 32.0, sin(ang) * 32.0, uTime * 0.26 + warp * 2.0));
        float curtainStreaks = smoothstep(0.24, 0.78, fineRays) * (0.62 + 0.38 * microRays);

        // Traveling solar-wind substorm wave pulse around the oval
        float substorm = 0.58 + 0.55 * pow(0.5 + 0.5 * sin(ang * 2.0 - uTime * 0.65 + uSeed), 2.8);
        float arcMask = smoothstep(0.22, 0.76, fbm3(circ * 1.5 + vec3(0.0, uTime * 0.045, 1.3)));

        // Crisp luminous lower boundary fading smoothly to gossamer upper plume
        float lowEdge = smoothstep(0.0, 0.09, vUv.y);
        float upperFade = pow(max(1.0 - vUv.y, 0.0), 1.65);
        float vGrad = lowEdge * upperFade;

        // Physically inspired atmospheric emission spectrum:
        // Nitrogen violet-magenta (~95km) -> Emerald O(557.7nm) -> Cyan-mint -> Crimson O(630nm)
        vec3 col = mix(uColorEdge, uColorLow, smoothstep(0.02, 0.17, vUv.y));
        col = mix(col, uColorMid, smoothstep(0.28, 0.56, vUv.y));
        col = mix(col, uColorHigh, smoothstep(0.52, 0.94, vUv.y));

        // Hot incandescent lower curtain edge triggers subtle Selective Bloom glow
        float baseBright = smoothstep(0.03, 0.12, vUv.y) * smoothstep(0.28, 0.10, vUv.y);
        col *= 1.0 + baseBright * 0.85 * substorm;

        float ndl = dot(normalize(vWorldPos), normalize(uSunDir));
        float nightBoost = mix(mix(0.85, mix(1.30, 0.16, smoothstep(-0.18, 0.36, ndl)), uTerminatorEnabled), 1.25, uNightWeight);

        vec3 V = normalize(cameraPosition - vWorldPos);
        float viewDot = abs(dot(normalize(vWorldNormal), V));
        float viewSoft = mix(0.32, 1.0, smoothstep(0.05, 0.58, viewDot));
        float limbBoost = 0.78 + 0.65 * (1.0 - viewDot);

        float alpha = vGrad * (0.28 + 0.95 * curtainStreaks) * arcMask * substorm * nightBoost * viewSoft * limbBoost * uOpacity * uAuroraBoost * uLayerFade * 0.56;
        if (alpha < 0.004) discard;
        gl_FragColor = vec4(col, alpha);
      }
    `,
    side: THREE.DoubleSide,
    transparent: true,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
  });
}

// 5a. Refined Multi-Band Translucent Planetary Dust Ring Belt (with Cassini divisions & Earth shadow!)
export function createPlanetaryRingBelt(
  innerRadius: number,
  outerRadius: number,
  mood: MoodPreset,
  sunDir: THREE.Vector3,
  planetRadius = 1.0
): THREE.Mesh {
  const geo = new THREE.RingGeometry(innerRadius, outerRadius, 240, 2);
  const pos = geo.attributes.position;
  const uv = geo.attributes.uv;
  const v3 = new THREE.Vector3();
  const span = outerRadius - innerRadius;
  for (let i = 0; i < pos.count; i++) {
    v3.fromBufferAttribute(pos, i);
    const angle = Math.atan2(v3.y, v3.x) / (Math.PI * 2) + 0.5;
    const radialT = THREE.MathUtils.clamp((v3.length() - innerRadius) / span, 0, 1);
    uv.setXY(i, radialT, angle);
  }
  geo.rotateX(-Math.PI / 2);

  const mat = new THREE.ShaderMaterial({
    uniforms: {
      uInnerColor: { value: new THREE.Color(mood.ringInnerColor) },
      uOuterColor: { value: new THREE.Color(mood.ringOuterColor) },
      uAccentColor: { value: new THREE.Color(mood.ringAccentColor) },
      uTwilightWarm: { value: new THREE.Color(mood.twilightWarm) },
      uOpacity: { value: mood.ringOpacity },
      uRingDensity: { value: 1.0 },
      uLayerFade: { value: 1.0 },
      uSunDir: { value: sunDir.clone().normalize() },
      uTerminatorEnabled: { value: 1.0 },
      uNightWeight: { value: 0.0 },
      uPlanetRadius: { value: planetRadius },
      uTime: { value: 0 },
    },
    vertexShader: /* glsl */ `
      varying vec2 vUv;
      varying vec3 vWorldPos;
      void main() {
        vUv = uv;
        vec4 worldPos = modelMatrix * vec4(position, 1.0);
        vWorldPos = worldPos.xyz;
        gl_Position = projectionMatrix * viewMatrix * worldPos;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform vec3 uInnerColor;
      uniform vec3 uOuterColor;
      uniform vec3 uAccentColor;
      uniform vec3 uTwilightWarm;
      uniform float uOpacity;
      uniform float uRingDensity;
      uniform float uLayerFade;
      uniform vec3 uSunDir;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;
      uniform float uPlanetRadius;
      uniform float uTime;

      varying vec2 vUv;
      varying vec3 vWorldPos;

      ${PLANET_SHADOW_GLSL}

      void main() {
        float r = vUv.x;
        float theta = vUv.y * 6.2831853;

        // Soft feathered inner & outer boundaries
        float innerFade = smoothstep(0.0, 0.22, r);
        float outerFade = smoothstep(1.0, 0.72, r);

        // Poetic whisper-thin silk veil: 3 airy concentric stardust ribbons (zero heavy Saturn blockiness!)
        float ribbonA = exp(-pow((r - 0.30) / 0.085, 2.0)) * 0.42;
        float ribbonB = exp(-pow((r - 0.54) / 0.068, 2.0)) * 0.78;
        float ribbonC = exp(-pow((r - 0.76) / 0.052, 2.0)) * 0.34;
        float gossamer = smoothstep(0.08, 0.45, r) * (1.0 - smoothstep(0.55, 0.96, r)) * 0.14;

        // Ultra-subtle silk-grain modulation instead of harsh high-contrast stripes
        float fineGrain = 0.86 + 0.10 * sin(r * 72.0) + 0.04 * cos(r * 138.0 + 0.9);
        // Gentle crescent fade so one arc breathes quietly into deep space
        float azimuthBreath = 0.48 + 0.52 * pow(sin(theta + 0.65) * 0.5 + 0.5, 0.85);

        float opticalDepth = (ribbonA + ribbonB + ribbonC + gossamer) * fineGrain * innerFade * outerFade;
        if (opticalDepth < 0.008) discard;

        // Delicate traveling glint needle, restrained so it reads like brushed gold-leaf
        float sparklePhase = abs(fract(vUv.y - uTime * 0.016) - 0.5);
        float glintWave = exp(-sparklePhase * 52.0) * 0.22;

        // Cylindrical Earth umbra + penumbra shadow occlusion with very subtle warm edge
        vec2 sh = computeEarthShadow(vWorldPos, uSunDir, uPlanetRadius);
        float effShadow = mix(mix(1.0, mix(0.22, 1.0, sh.x), uTerminatorEnabled), 0.70, uNightWeight);

        vec3 col = mix(uInnerColor, uOuterColor, smoothstep(0.18, 0.84, r));
        col = mix(col, uAccentColor, glintWave + ribbonB * 0.16);
        col = mix(col, uTwilightWarm * 0.95, sh.y * 0.28 * uTerminatorEnabled * (1.0 - uNightWeight));

        float alpha = opticalDepth * azimuthBreath * (uOpacity * 0.48) * uRingDensity * effShadow * uLayerFade;
        if (alpha < 0.003) discard;
        gl_FragColor = vec4(col, clamp(alpha, 0.0, 0.26));
      }
    `,
    side: THREE.DoubleSide,
    transparent: true,
    depthWrite: false,
    blending: THREE.NormalBlending,
  });

  return new THREE.Mesh(geo, mat);
}

// 5b. GPU Keplerian Dust & Ice Shimmer Particle Belt (single draw call, real differential speed!)
export function createKeplerianDustBelt(
  mood: MoodPreset,
  sunDir: THREE.Vector3,
  innerRadius = 1.24,
  outerRadius = 1.92,
  count = 2200,
  planetRadius = 1.0
): THREE.Points {
  const radii = new Float32Array(count);
  const angles = new Float32Array(count);
  const heights = new Float32Array(count);
  const sizes = new Float32Array(count);
  const phases = new Float32Array(count);
  const tints = new Float32Array(count);
  const positions = new Float32Array(count * 3); // placeholder, overridden in vertex shader

  let s = 419931;
  const rand = () => {
    s = (s * 16807) % 2147483647;
    return (s - 1) / 2147483646;
  };

  for (let i = 0; i < count; i++) {
    // Bias particles subtly into the main B-ring and outer A-ring, leaving a clean Cassini gap
    let t = rand();
    if (t > 0.59 && t < 0.67) {
      t = t < 0.63 ? 0.54 - rand() * 0.18 : 0.70 + rand() * 0.16;
    }
    const r = innerRadius + t * (outerRadius - innerRadius);
    const ang = rand() * Math.PI * 2;
    const h = (rand() - 0.5) * (0.012 + t * 0.022) * (rand() > 0.25 ? 0.6 : 1.0);

    radii[i] = r;
    angles[i] = ang;
    heights[i] = h;
    // Ultra-delicate pinpoint stardust frost instead of chunky glittering confetti
    sizes[i] = 0.72 + Math.pow(rand(), 4.2) * 1.85;
    phases[i] = rand() * Math.PI * 2;
    tints[i] = rand();

    positions[i * 3] = Math.cos(ang) * r;
    positions[i * 3 + 1] = h;
    positions[i * 3 + 2] = Math.sin(ang) * r;
  }

  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(positions, 3));
  geo.setAttribute('aRadius', new THREE.BufferAttribute(radii, 1));
  geo.setAttribute('aAngle', new THREE.BufferAttribute(angles, 1));
  geo.setAttribute('aHeight', new THREE.BufferAttribute(heights, 1));
  geo.setAttribute('aSize', new THREE.BufferAttribute(sizes, 1));
  geo.setAttribute('aPhase', new THREE.BufferAttribute(phases, 1));
  geo.setAttribute('aTint', new THREE.BufferAttribute(tints, 1));

  const mat = new THREE.ShaderMaterial({
    uniforms: {
      uTime: { value: 0 },
      uPixelRatio: { value: Math.min(window.devicePixelRatio || 1, 2) },
      uColorDust: { value: new THREE.Color(mood.ringDustColor) },
      uColorAccent: { value: new THREE.Color(mood.ringAccentColor) },
      uTwilightWarm: { value: new THREE.Color(mood.twilightWarm) },
      uRingDensity: { value: 1.0 },
      uLayerFade: { value: 1.0 },
      uSunDir: { value: sunDir.clone().normalize() },
      uTerminatorEnabled: { value: 1.0 },
      uNightWeight: { value: 0.0 },
      uPlanetRadius: { value: planetRadius },
    },
    vertexShader: /* glsl */ `
      attribute float aRadius;
      attribute float aAngle;
      attribute float aHeight;
      attribute float aSize;
      attribute float aPhase;
      attribute float aTint;

      uniform float uTime;
      uniform float uPixelRatio;
      uniform vec3 uSunDir;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;
      uniform float uPlanetRadius;

      varying float vAlpha;
      varying float vTint;
      varying float vRefract;

      ${PLANET_SHADOW_GLSL}

      void main() {
        // Gentle Keplerian differential drift (slow, meditative rhythm)
        float omega = 0.032 / pow(max(aRadius, 0.5), 1.5);
        float theta = aAngle + uTime * omega;
        vec3 localPos = vec3(cos(theta) * aRadius, aHeight, sin(theta) * aRadius);
        vec4 worldPos = modelMatrix * vec4(localPos, 1.0);
        vec4 mvPosition = viewMatrix * worldPos;
        gl_Position = projectionMatrix * mvPosition;

        vec2 sh = computeEarthShadow(worldPos.xyz, uSunDir, uPlanetRadius);
        float effShadow = mix(mix(1.0, mix(0.22, 1.0, sh.x), uTerminatorEnabled), 0.68, uNightWeight);
        float twinkle = 0.48 + 0.52 * (0.5 + 0.5 * sin(uTime * (0.8 + aTint * 0.9) + aPhase));

        vAlpha = twinkle * effShadow;
        vTint = aTint;
        vRefract = sh.y * uTerminatorEnabled * (1.0 - uNightWeight);
        gl_PointSize = aSize * uPixelRatio * (4.6 / max(-mvPosition.z, 1.0));
      }
    `,
    fragmentShader: /* glsl */ `
      uniform vec3 uColorDust;
      uniform vec3 uColorAccent;
      uniform vec3 uTwilightWarm;
      uniform float uRingDensity;
      uniform float uLayerFade;

      varying float vAlpha;
      varying float vTint;
      varying float vRefract;

      void main() {
        float d = length(gl_PointCoord - vec2(0.5));
        if (d > 0.5) discard;
        float glow = smoothstep(0.5, 0.04, d);
        vec3 col = mix(uColorDust, uColorAccent, smoothstep(0.55, 0.96, vTint));
        col = mix(col, uTwilightWarm, vRefract * 0.35);
        float a = glow * vAlpha * uRingDensity * uLayerFade * 0.26;
        if (a < 0.008) discard;
        gl_FragColor = vec4(col, a);
      }
    `,
    transparent: true,
    depthWrite: false,
    blending: THREE.NormalBlending,
  });

  const pts = new THREE.Points(geo, mat);
  pts.frustumCulled = false;
  return pts;
}

// 5c. Whisper-Thin Engraved Orbital Hairline Guide Arcs
export function createHairlineOrbitRing(
  radius: number,
  width: number,
  colorHex: string,
  accentHex: string,
  opacity: number,
  sunDir: THREE.Vector3,
  dashCount = 0,
  planetRadius = 1.0
): THREE.Mesh {
  const geo = new THREE.RingGeometry(radius - width * 0.5, radius + width * 0.5, 220, 1);
  const pos = geo.attributes.position;
  const uv = geo.attributes.uv;
  const v3 = new THREE.Vector3();
  for (let i = 0; i < pos.count; i++) {
    v3.fromBufferAttribute(pos, i);
    const angle = Math.atan2(v3.y, v3.x) / (Math.PI * 2) + 0.5;
    const radialT = (v3.length() - (radius - width * 0.5)) / width;
    uv.setXY(i, radialT, angle);
  }
  geo.rotateX(-Math.PI / 2);

  const mat = new THREE.ShaderMaterial({
    uniforms: {
      uColor: { value: new THREE.Color(colorHex) },
      uAccent: { value: new THREE.Color(accentHex) },
      uOpacity: { value: opacity },
      uLayerFade: { value: 1.0 },
      uRingDensity: { value: 1.0 },
      uDashCount: { value: dashCount },
      uSunDir: { value: sunDir.clone().normalize() },
      uTerminatorEnabled: { value: 1.0 },
      uNightWeight: { value: 0.0 },
      uPlanetRadius: { value: planetRadius },
      uTime: { value: 0 },
    },
    vertexShader: /* glsl */ `
      varying vec2 vUv;
      varying vec3 vWorldPos;
      void main() {
        vUv = uv;
        vec4 worldPos = modelMatrix * vec4(position, 1.0);
        vWorldPos = worldPos.xyz;
        gl_Position = projectionMatrix * viewMatrix * worldPos;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform vec3 uColor;
      uniform vec3 uAccent;
      uniform float uOpacity;
      uniform float uLayerFade;
      uniform float uRingDensity;
      uniform float uDashCount;
      uniform vec3 uSunDir;
      uniform float uTerminatorEnabled;
      uniform float uNightWeight;
      uniform float uPlanetRadius;
      uniform float uTime;

      varying vec2 vUv;
      varying vec3 vWorldPos;

      ${PLANET_SHADOW_GLSL}

      void main() {
        float line = smoothstep(0.0, 0.35, vUv.x) * smoothstep(1.0, 0.65, vUv.x);

        float dashMask = 1.0;
        if (uDashCount > 0.5) {
          float phase = vUv.y * uDashCount + uTime * 0.008;
          dashMask = smoothstep(0.18, 0.24, fract(phase)) * smoothstep(0.92, 0.86, fract(phase));
        } else {
          dashMask = 0.38 + 0.62 * pow(sin(vUv.y * 6.2831853 + 0.9) * 0.5 + 0.5, 0.72);
        }

        float sparkDist = abs(fract(vUv.y - uTime * 0.022) - 0.5);
        float glint = exp(-sparkDist * 75.0);

        vec2 sh = computeEarthShadow(vWorldPos, uSunDir, uPlanetRadius);
        float effShadow = mix(mix(1.0, mix(0.18, 1.0, sh.x), uTerminatorEnabled), 0.72, uNightWeight);

        vec3 col = mix(uColor, uAccent, glint * 0.65);
        float alpha = line * (dashMask * uOpacity + glint * uOpacity * 1.4) * effShadow * uRingDensity * uLayerFade;
        if (alpha < 0.003) discard;
        gl_FragColor = vec4(col, alpha);
      }
    `,
    side: THREE.DoubleSide,
    transparent: true,
    depthWrite: false,
    blending: THREE.NormalBlending,
  });

  return new THREE.Mesh(geo, mat);
}

// 6. Glowing Animated Geodesic Trail Ribbon Material
export function createTrailRibbonMaterial(
  palette: StylePalette,
  active: boolean
): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    uniforms: {
      uTime: { value: 0 },
      uColorPrimary: { value: new THREE.Color(palette.trailPrimary) },
      uColorGlow: { value: new THREE.Color(palette.trailGlow) },
      uOpacity: { value: active ? 0.96 : 0.3 },
      uActive: { value: active ? 1.0 : 0.0 },
    },
    vertexShader: /* glsl */ `
      varying vec2 vUv;
      void main() {
        vUv = uv;
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
      }
    `,
    fragmentShader: /* glsl */ `
      uniform float uTime;
      uniform vec3 uColorPrimary;
      uniform vec3 uColorGlow;
      uniform float uOpacity;
      uniform float uActive;
      varying vec2 vUv;

      void main() {
        float endFade = smoothstep(0.0, 0.06, vUv.x) * smoothstep(1.0, 0.94, vUv.x);
        float flow = fract(vUv.x * 1.4 - uTime * 0.32);
        float runner = smoothstep(0.18, 0.0, abs(flow - 0.5)) * uActive;
        float dash = mix(smoothstep(0.28, 0.36, fract(vUv.x * 16.0)), 1.0, uActive);

        vec3 col = mix(uColorGlow, uColorPrimary, 0.35 + 0.65 * runner);
        col = mix(col, vec3(1.0, 0.98, 0.92), runner * 0.55 * uActive);

        float alpha = endFade * dash * uOpacity * (0.86 + 0.14 * runner);
        if (alpha < 0.01) discard;
        gl_FragColor = vec4(col, alpha);
      }
    `,
    transparent: true,
    depthWrite: false,
    blending: THREE.NormalBlending,
  });
}

// 7. Deep-Space Galactic Backdrop Dome (Milky Way + dark dust rifts + subtle distant sun corona!)
export function createCosmosBackdropMaterial(mood: MoodPreset, sunDir: THREE.Vector3): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    uniforms: {
      uBg: { value: new THREE.Color(mood.spaceBg) },
      uTintA: { value: new THREE.Color(mood.nebulaTintA) },
      uTintB: { value: new THREE.Color(mood.nebulaTintB) },
      uMilkyWay: { value: new THREE.Color(mood.milkyWayTint) },
      uMilkyWayCore: { value: new THREE.Color(mood.milkyWayCore) },
      uSunGlowColor: { value: new THREE.Color(mood.sunGlowColor) },
      uSunGlowStrength: { value: mood.sunGlowStrength },
      uSunDir: { value: sunDir.clone().normalize() },
      uNightWeight: { value: 0.0 },
      uDirectOutput: { value: 0.0 },
    },
    vertexShader: /* glsl */ `
      varying vec3 vDir;
      void main() {
        vDir = normalize(position);
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
      }
    `,
    fragmentShader: /* glsl */ `
      uniform vec3 uBg;
      uniform vec3 uTintA;
      uniform vec3 uTintB;
      uniform vec3 uMilkyWay;
      uniform vec3 uMilkyWayCore;
      uniform vec3 uSunGlowColor;
      uniform float uSunGlowStrength;
      uniform vec3 uSunDir;
      uniform float uNightWeight;
      uniform float uDirectOutput;
      varying vec3 vDir;

      ${NOISE_3D_GLSL}

      void main() {
        vec3 d = normalize(vDir);

        // Deep nebula clouds
        float band1 = pow(max(0.0, dot(d, normalize(vec3(0.55, 0.30, -0.78)))), 2.8);
        float band2 = pow(max(0.0, dot(d, normalize(vec3(-0.62, -0.22, -0.70)))), 3.2);
        float nebNoise = fbm3(d * 2.8 + vec3(0.4, 2.1, -1.7));

        // Inclined rich Milky Way galactic band with dark molecular dust rifts!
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

        if (uDirectOutput > 0.5) {
          col = (col * (2.51 * col + 0.03)) / (col * (2.43 * col + 0.59) + 0.14);
          col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
        }
        gl_FragColor = vec4(col, 1.0);
      }
    `,
    side: THREE.BackSide,
    depthWrite: false,
  });
}

// 8. 3-Tier Astronomical Blackbody Starfield (galactic concentration + hero Airy diffraction spikes!)
export function createStarfield(count = 4200): THREE.Points {
  const positions = new Float32Array(count * 3);
  const colors = new Float32Array(count * 3);
  const sizes = new Float32Array(count);
  const phases = new Float32Array(count);
  const spikes = new Float32Array(count);

  let s = 88123;
  const rand = () => {
    s = (s * 16807) % 2147483647;
    return (s - 1) / 2147483646;
  };

  // Blackbody temperature ramp (O/B blue -> A white -> F/G ivory -> K amber -> M coral)
  const cO = new THREE.Color('#a8cbff');
  const cA = new THREE.Color('#edf4ff');
  const cG = new THREE.Color('#fff5e4');
  const cK = new THREE.Color('#ffd3a1');
  const cM = new THREE.Color('#ffb58e');
  const tmp = new THREE.Color();

  // Galactic plane basis aligned with backdrop Milky Way normal
  const galN = new THREE.Vector3(0.38, 0.80, -0.46).normalize();
  const galU = new THREE.Vector3(1, 0, 0).cross(galN).normalize();
  const galV = new THREE.Vector3().crossVectors(galN, galU).normalize();
  const dir = new THREE.Vector3();

  for (let i = 0; i < count; i++) {
    const r = 22 + rand() * 32;
    const isGalactic = i < count * 0.44;
    const isHero = i >= count - 65; // bright magnitude 0/1 stars with subtle Airy spikes

    if (isGalactic && !isHero) {
      const ang = rand() * Math.PI * 2;
      // Gaussian scatter around galactic equator
      const spread = (rand() + rand() + rand() - 1.5) * 0.28;
      dir.set(0, 0, 0)
        .addScaledVector(galU, Math.cos(ang))
        .addScaledVector(galV, Math.sin(ang))
        .addScaledVector(galN, spread)
        .normalize();
    } else {
      const u = rand() * 2 - 1;
      const phi = rand() * Math.PI * 2;
      const root = Math.sqrt(1 - u * u);
      dir.set(root * Math.cos(phi), u, root * Math.sin(phi));
    }

    positions[i * 3] = dir.x * r;
    positions[i * 3 + 1] = dir.y * r;
    positions[i * 3 + 2] = dir.z * r;

    const pick = rand();
    if (pick < 0.16) tmp.copy(cO);
    else if (pick < 0.42) tmp.copy(cA);
    else if (pick < 0.72) tmp.copy(cG);
    else if (pick < 0.90) tmp.copy(cK);
    else tmp.copy(cM);

    colors[i * 3] = tmp.r;
    colors[i * 3 + 1] = tmp.g;
    colors[i * 3 + 2] = tmp.b;

    if (isHero) {
      sizes[i] = 8.5 + rand() * 7.5;
      spikes[i] = 1.0;
    } else if (isGalactic) {
      sizes[i] = 0.7 + Math.pow(rand(), 3.8) * 2.3;
      spikes[i] = 0.0;
    } else {
      sizes[i] = 0.8 + Math.pow(rand(), 3.4) * 3.1;
      spikes[i] = 0.0;
    }
    phases[i] = rand() * Math.PI * 2;
  }

  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(positions, 3));
  geo.setAttribute('color', new THREE.BufferAttribute(colors, 3));
  geo.setAttribute('aSize', new THREE.BufferAttribute(sizes, 1));
  geo.setAttribute('aPhase', new THREE.BufferAttribute(phases, 1));
  geo.setAttribute('aSpike', new THREE.BufferAttribute(spikes, 1));

  const mat = new THREE.ShaderMaterial({
    uniforms: {
      uTime: { value: 0 },
      uPixelRatio: { value: Math.min(window.devicePixelRatio || 1, 2) },
      uGlobalOpacity: { value: 0.55 },
      uSpikeBoost: { value: 0.92 },
    },
    vertexShader: /* glsl */ `
      attribute float aSize;
      attribute float aPhase;
      attribute float aSpike;
      uniform float uTime;
      uniform float uPixelRatio;
      varying vec3 vColor;
      varying float vAlpha;
      varying float vSpike;

      void main() {
        vColor = color;
        vSpike = aSpike;
        float speed = mix(0.65, 1.45, fract(aPhase * 1.37));
        vAlpha = mix(0.36, 0.85, aSpike) + (0.48 - 0.16 * aSpike) * (0.5 + 0.5 * sin(uTime * speed + aPhase));
        vec4 mvPosition = modelViewMatrix * vec4(position, 1.0);
        gl_Position = projectionMatrix * mvPosition;
        gl_PointSize = aSize * uPixelRatio;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform float uGlobalOpacity;
      uniform float uSpikeBoost;
      varying vec3 vColor;
      varying float vAlpha;
      varying float vSpike;

      void main() {
        vec2 uv = gl_PointCoord - vec2(0.5);
        float d = length(uv);
        if (d > 0.5) discard;

        float a;
        vec3 col = vColor;
        if (vSpike > 0.5) {
          // Bright Airy core + razor-delicate 4-point photographic diffraction spikes
          float core = exp(-d * d * 95.0);
          float halo = exp(-d * 9.5) * 0.42;
          float sx = exp(-abs(uv.y) * 58.0) * exp(-abs(uv.x) * 4.8);
          float sy = exp(-abs(uv.x) * 58.0) * exp(-abs(uv.y) * 4.8);
          float crossSpike = (sx + sy) * 0.62 * uSpikeBoost;
          col = mix(vColor, vec3(1.0), core * 0.65);
          a = (core * 1.25 + halo + crossSpike) * vAlpha * uGlobalOpacity;
        } else {
          float glow = exp(-d * d * 18.0);
          a = glow * vAlpha * uGlobalOpacity;
        }

        if (a < 0.008) discard;
        gl_FragColor = vec4(col, clamp(a, 0.0, 1.35));
      }
    `,
    vertexColors: true,
    transparent: true,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
  });

  return new THREE.Points(geo, mat);
}

// 8b. Subtle Deep-Space Shooting Meteors System (recycled glowing ribbons)
export interface MeteorSystem {
  group: THREE.Group;
  update: (elapsed: number, opacity: number) => void;
  dispose: () => void;
}

export function createMeteorSystem(count = 4): MeteorSystem {
  const group = new THREE.Group();
  const entries: Array<{
    mesh: THREE.Mesh;
    mat: THREE.ShaderMaterial;
    startPos: THREE.Vector3;
    dir: THREE.Vector3;
    period: number;
    offset: number;
    speed: number;
  }> = [];

  const baseGeo = new THREE.PlaneGeometry(2.8, 0.032, 1, 1);

  const presets = [
    { start: new THREE.Vector3(-18, 12, -26), dir: new THREE.Vector3(0.86, -0.45, 0.14).normalize(), period: 11.5, offset: 1.5, speed: 19 },
    { start: new THREE.Vector3(16, 14, -29), dir: new THREE.Vector3(-0.82, -0.51, 0.18).normalize(), period: 15.0, offset: 6.2, speed: 22 },
    { start: new THREE.Vector3(-12, -6, -24), dir: new THREE.Vector3(0.91, 0.31, -0.10).normalize(), period: 18.5, offset: 10.4, speed: 17 },
    { start: new THREE.Vector3(20, 4, -27), dir: new THREE.Vector3(-0.88, -0.34, 0.22).normalize(), period: 21.0, offset: 3.9, speed: 24 },
  ];

  for (let i = 0; i < Math.min(count, presets.length); i++) {
    const p = presets[i];
    const mat = new THREE.ShaderMaterial({
      uniforms: {
        uAlpha: { value: 0.0 },
        uColor: { value: new THREE.Color('#eaf4ff') },
      },
      vertexShader: /* glsl */ `
        varying vec2 vUv;
        void main() {
          vUv = uv;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uAlpha;
        uniform vec3 uColor;
        varying vec2 vUv;
        void main() {
          float head = pow(max(vUv.x, 0.0), 3.4);
          float across = 1.0 - abs(vUv.y - 0.5) * 2.0;
          float widthGlow = pow(max(across, 0.0), 2.2);
          float a = head * widthGlow * uAlpha;
          if (a < 0.005) discard;
          vec3 col = mix(vec3(0.55, 0.80, 1.0), uColor, head);
          gl_FragColor = vec4(col, a);
        }
      `,
      side: THREE.DoubleSide,
      transparent: true,
      depthWrite: false,
      blending: THREE.AdditiveBlending,
    });

    const mesh = new THREE.Mesh(baseGeo, mat);
    mesh.quaternion.setFromUnitVectors(new THREE.Vector3(1, 0, 0), p.dir);
    mesh.visible = false;
    group.add(mesh);
    entries.push({ mesh, mat, startPos: p.start, dir: p.dir, period: p.period, offset: p.offset, speed: p.speed });
  }

  return {
    group,
    update: (elapsed: number, opacity: number) => {
      if (opacity < 0.02) {
        entries.forEach((e) => { e.mesh.visible = false; });
        return;
      }
      for (let i = 0; i < entries.length; i++) {
        const e = entries[i];
        const phase = (elapsed + e.offset) % e.period;
        const activeDur = 1.15;
        if (phase > activeDur) {
          e.mesh.visible = false;
          continue;
        }
        const t = phase / activeDur;
        const env = Math.sin(t * Math.PI);
        e.mesh.visible = true;
        e.mesh.position.copy(e.startPos).addScaledVector(e.dir, t * e.speed);
        e.mat.uniforms.uAlpha.value = env * env * opacity * 0.85;
      }
    },
    dispose: () => {
      baseGeo.dispose();
      entries.forEach((e) => e.mat.dispose());
    },
  };
}

// 9. Subtle Cinematic Vignette Post-Processing Pass Shader
export const VignettePostShader = {
  uniforms: {
    tDiffuse: { value: null },
    uDarkness: { value: 0.18 },
    uOffset: { value: 1.06 },
  },
  vertexShader: /* glsl */ `
    varying vec2 vUv;
    void main() {
      vUv = uv;
      gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
    }
  `,
  fragmentShader: /* glsl */ `
    uniform sampler2D tDiffuse;
    uniform float uDarkness;
    uniform float uOffset;
    varying vec2 vUv;

    void main() {
      vec4 texel = texture2D(tDiffuse, vUv);
      vec2 uv = (vUv - vec2(0.5)) * vec2(uOffset);
      float vig = clamp(1.0 - dot(uv, uv) * uDarkness, 0.0, 1.0);
      gl_FragColor = vec4(texel.rgb * mix(0.66, 1.0, vig), texel.a);
    }
  `,
};
