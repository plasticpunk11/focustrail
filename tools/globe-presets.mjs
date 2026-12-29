/**
 * B0 视觉对拍 6 组预设（参考项目与 Flutter POC 共用同一组参数）。
 *
 * 参考项目没有「朝阳/日落/正午/极夜」独立相机预设，因此沿用其现有相机预设
 * （1=global、2=terminator、3=aurora），只通过日照滑杆/localStorage 改太阳方向；
 * Flutter POC 直接按同一组 lat/lon/dist/sun/sunLat 渲染。
 */
export const GLOBE_PRESETS = {
  default: {
    label: '默认',
    lat: 26, lon: 74, dist: 3.68, sun: 34, sunLat: 16,
    lighting: 'fusion', clouds: 1, aurora: 1, rings: 1, borders: 1, labels: 1, bloom: 1, time: 0,
    refKey: '1', refSun: 34,
  },
  sunrise: {
    label: '朝阳',
    lat: 22, lon: 108, dist: 3.05, sun: 178, sunLat: 16,
    lighting: 'fusion', clouds: 1, aurora: 1, rings: 1, borders: 1, labels: 1, bloom: 1, time: 0,
    refKey: '2', refSun: 178,
  },
  sunset: {
    label: '日落',
    lat: 22, lon: 108, dist: 3.05, sun: 38, sunLat: 16,
    lighting: 'fusion', clouds: 1, aurora: 1, rings: 1, borders: 1, labels: 1, bloom: 1, time: 0,
    refKey: '2', refSun: 38,
  },
  noon: {
    label: '正午',
    lat: 26, lon: 74, dist: 3.68, sun: 74, sunLat: 16,
    lighting: 'fusion', clouds: 1, aurora: 1, rings: 1, borders: 1, labels: 1, bloom: 1, time: 0,
    refKey: '1', refSun: 74,
  },
  polarNight: {
    label: '极夜',
    lat: 68, lon: 18, dist: 2.38, sun: -162, sunLat: -14,
    lighting: 'fusion', clouds: 1, aurora: 1, rings: 1, borders: 1, labels: 1, bloom: 1, time: 0,
    refKey: '3', refSun: -162,
  },
  auroraCloseup: {
    label: '极光特写',
    lat: 68, lon: 18, dist: 2.38, sun: -135, sunLat: -14,
    lighting: 'fusion', clouds: 1, aurora: 1, rings: 1, borders: 1, labels: 1, bloom: 1, time: 0,
    refKey: '3', refSun: -135,
  },
};

export const GLOBE_PRESET_NAMES = Object.keys(GLOBE_PRESETS);
