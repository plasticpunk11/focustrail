#!/usr/bin/env node
/** 读三条样例草案，生成可视化验收页 tools/.cache/new-routes/preview.html */
import fs from 'node:fs';
import path from 'node:path';
const ROOT = process.cwd();
const DIR = path.join(ROOT, 'tools/.cache/new-routes');
const ids = ['kumano-nakahechi', 'laugavegur', 'south-kaibab'];
const data = ids.map((id) => {
  const r = JSON.parse(fs.readFileSync(path.join(DIR, id + '.json'), 'utf8'));
  let gain = 0;
  for (let i = 1; i < r.coordinates.length; i++) { const d = r.coordinates[i].ele - r.coordinates[i - 1].ele; if (d > 0) gain += d; }
  return {
    id, name: r.name, englishName: r.englishName, region: r.region,
    distanceKm: r.distanceKm, elevationGainM: r.elevationGainM, daysSuggested: r.daysSuggested,
    difficulty: r.difficulty, source: r.distanceSource, distanceNote: r.distanceNote,
    themes: r.themes, intro: r.intro, bestSeason: r.bestSeason,
    souvenir: r.souvenir, milestones: r.milestones,
    coordinates: r.coordinates.map((p) => [p.lat, p.lng, p.ele]),
  };
});
const html = `<!doctype html>
<html lang="zh"><head><meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>路线样例验收 · 熊野 / 冰岛 / 大峡谷</title>
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<style>
*{box-sizing:border-box;margin:0;padding:0}
body{font-family:-apple-system,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif;background:#f4f4f2;color:#1a1a1a;padding:20px}
h1{font-size:20px;font-weight:600;margin-bottom:4px}
.sub{font-size:12px;color:#888;margin-bottom:16px}
.tabs{display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap}
.tab{padding:8px 16px;border-radius:999px;border:1px solid #ddd;background:#fff;cursor:pointer;font-size:13px}
.tab.active{background:#1a1a1a;color:#fff;border-color:#1a1a1a}
.card{background:#fff;border-radius:16px;padding:16px;box-shadow:0 1px 3px rgba(0,0,0,.06);margin-bottom:14px}
.summary{display:flex;gap:20px;flex-wrap:wrap;font-size:13px}
.summary b{font-size:18px}
.kv{display:flex;flex-direction:column;gap:2px}
.kv .lbl{font-size:11px;color:#999}
#map{height:420px;border-radius:12px;overflow:hidden}
.profile{width:100%;height:120px;margin-top:10px}
.mslist{display:flex;flex-direction:column;gap:8px;margin-top:12px}
.ms{display:flex;align-items:center;gap:10px;font-size:13px;border-left:2px solid #1a1a1a;padding-left:10px}
.ms .km{font-family:monospace;color:#666;min-width:56px}
.ms .ic{font-size:11px;background:#eee;border-radius:6px;padding:2px 6px;color:#555}
.intro{font-size:13px;line-height:1.7;color:#444;margin-top:10px}
.note{font-size:11px;color:#999;margin-top:6px}
.legend{font-size:12px;color:#666;margin-top:8px}
</style></head><body>
<h1>路线样例验收 · 3 条</h1>
<div class="sub">relation 几何优先 / BRouter 锚点补充 · 高程 Open-Meteo · 仅草案，未写入 routes.json</div>
<div class="tabs" id="tabs"></div>
<div id="content"></div>
<script>
const DATA = ${JSON.stringify(data)};
let map, layer, cur = (parseInt((location.hash || '#0').slice(1)) || 0);
const tabsEl = document.getElementById('tabs');
DATA.forEach((d,i)=>{const b=document.createElement('div');b.className='tab'+(i===0?' active':'');b.textContent=d.name;b.onclick=()=>{cur=i;render();};tabsEl.appendChild(b);});
function render(){
  [...tabsEl.children].forEach((c,i)=>c.classList.toggle('active',i===cur));
  const d = DATA[cur];
  const c = d.coordinates;
  const eles = c.map(p=>p[2]);
  const minE = Math.min(...eles), maxE = Math.max(...eles);
  document.getElementById('content').innerHTML = \`
  <div class="card">
    <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px">
      <div><div style="font-size:15px;font-weight:600">\${d.name} <span style="color:#999;font-weight:400;font-size:12px">\${d.englishName}</span></div>
      <div style="font-size:12px;color:#888">\${d.region} · \${d.themes.join(' / ')}</div></div>
      <div class="summary">
        <div class="kv"><span class="lbl">距离</span><b>\${d.distanceKm} km</b></div>
        <div class="kv"><span class="lbl">累计爬升</span><b>\${d.elevationGainM} m</b></div>
        <div class="kv"><span class="lbl">海拔范围</span><b>\${minE}–\${maxE} m</b></div>
        <div class="kv"><span class="lbl">建议天数</span><b>\${d.daysSuggested}</b></div>
        <div class="kv"><span class="lbl">难度</span><b>\${d.difficulty}/5</b></div>
        <div class="kv"><span class="lbl">几何来源</span><b style="font-size:13px">\${d.source}</b></div>
      </div>
    </div>
    <div class="intro">\${d.intro}</div>
    <div class="note">\${d.distanceNote} · 最佳季节：\${d.bestSeason}</div>
  </div>
  <div class="card"><div id="map"></div>
    <div class="legend">● 起点 ▲ 终点 · 白点=途经里程碑 · 底图 OpenTopoMap（真实地形）</div>
  </div>
  <div class="card"><div style="font-size:13px;font-weight:600;margin-bottom:4px">高程剖面（横轴=累计里程，纵轴=海拔）</div><svg class="profile" id="prof" viewBox="0 0 1000 120" preserveAspectRatio="none"></svg></div>
  <div class="card"><div style="font-size:13px;font-weight:600">里程碑</div><div class="mslist">
    \${d.milestones.map(m=>\`<div class="ms"><span class="km">\${m.km} km</span><span class="ic">\${m.icon}</span><span>\${m.name} — \${m.note}\${m.isFinish?' 🏁':''}</span></div>\`).join('')}
  </div></div>\`;
  drawMap(d); drawProfile(d);
}
function drawMap(d){
  if(map){map.remove();}
  map = L.map('map');
  const topo = L.tileLayer('https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png',{maxZoom:16,attribution:'OpenTopoMap · OSM'});
  const osm = L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{maxZoom:18,attribution:'OSM'});
  topo.addTo(map); topo.on('tileerror',()=>{});
  const c = d.coordinates; const latlngs = c.map(p=>[p[0],p[1]]);
  L.polyline(latlngs,{color:'#c0392b',weight:4,opacity:.9}).addTo(map);
  // milestone markers by projecting nearest coord
  d.milestones.forEach(m=>{
    let bi=0,bd=1e9;
    c.forEach((p,i)=>{const dd=Math.hypot(p[0],p[1]);});
    // find coord nearest to proportional index fallback
    const idx = Math.min(c.length-1, Math.round((m.km/d.distanceKm)*(c.length-1)));
    const p=c[idx];
    L.circleMarker([p[0],p[1]],{radius:5,color:'#fff',weight:2,fillColor:'#1a1a1a',fillOpacity:1}).bindTooltip(m.km+'km '+m.name).addTo(map);
  });
  L.circleMarker(latlngs[0],{radius:9,color:'#2ecc71',weight:3,fillColor:'#2ecc71',fillOpacity:.4}).bindTooltip('起点').addTo(map);
  L.circleMarker(latlngs[latlngs.length-1],{radius:9,color:'#111',weight:3,fillColor:'#111',fillOpacity:.4}).bindTooltip('终点').addTo(map);
  map.fitBounds(latlngs,{padding:[20,20]});
  setTimeout(()=>map.invalidateSize(),100);
}
function drawProfile(d){
  const svg=document.getElementById('prof');
  const c=d.coordinates; const eles=c.map(p=>p[2]);
  const minE=Math.min(...eles),maxE=Math.max(...eles); const rng=maxE-minE||1;
  let acc=0; const cum=[0]; for(let i=1;i<c.length;i++){const R=6371000,rad=x=>x*Math.PI/180;const dLat=rad(c[i][0]-c[i-1][0]),dLng=rad(c[i][1]-c[i-1][1]);const h=Math.sin(dLat/2)**2+Math.cos(rad(c[i-1][0]))*Math.cos(rad(c[i][0]))*Math.sin(dLng/2)**2;acc+=2*R*Math.asin(Math.min(1,Math.sqrt(h)));cum.push(acc);}
  const total=cum[cum.length-1]||1;
  let pts=c.map((p,i)=>[ (cum[i]/total)*1000, 115-((p[2]-minE)/rng)*105 ]);
  let dpath='M'+pts.map(p=>p[0].toFixed(1)+' '+p[1].toFixed(1)).join(' L');
  dpath+=' L1000 120 L0 120 Z';
  let marks=d.milestones.map(m=>{const x=(m.km/d.distanceKm)*1000;return \`<line x1="\${x}" y1="0" x2="\${x}" y2="120" stroke="#bbb" stroke-dasharray="3 3"/><text x="\${x+3}" y="10" font-size="9" fill="#666">\${m.km}km</text>\`;}).join('');
  svg.innerHTML=\`<path d="\${dpath}" fill="#e8e8e4" stroke="#1a1a1a" stroke-width="1.2"/>\${marks}<text x="5" y="12" font-size="9" fill="#999">\${maxE}m</text><text x="5" y="115" font-size="9" fill="#999">\${minE}m</text>\`;
}
render();
</script></body></html>`;
fs.writeFileSync(path.join(DIR, 'preview.html'), html);
console.log('written', path.join(DIR, 'preview.html'), 'bytes', html.length);