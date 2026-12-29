precision highp float;

// 参考 `src/globe/shaders.ts` §9 VignettePostShader：
//   uv = (vUv - 0.5) * uOffset(1.06)
//   vig = clamp(1 - dot(uv, uv) * uDarkness(0.18), 0, 1)
//   rgb *= mix(0.66, 1.0, vig)
// 参考在 EffectComposer 里位于 Bloom 之后、OutputPass(ACES + sRGB) 之前，
// 因此这里用 PostInsertion.beforeTonemap，输入输出都是线性 HDR。

uniform sampler2D input_color;
in vec2 v_uv;
out vec4 frag_color;

const float kDarkness = 0.18;
const float kOffset = 1.06;

void main() {
  vec4 texel = texture(input_color, v_uv);
  vec2 uv = (v_uv - vec2(0.5)) * kOffset;
  float vig = clamp(1.0 - dot(uv, uv) * kDarkness, 0.0, 1.0);
  frag_color = vec4(texel.rgb * mix(0.66, 1.0, vig), texel.a);
}
