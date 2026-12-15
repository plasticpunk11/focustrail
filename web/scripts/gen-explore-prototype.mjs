// 探索页信息架构原型（C 档 v3）——消除缩放闪动：minzoom 分档 + circle 起点 + 仅选中时更新数据。
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const webRoot = resolve(__dirname, '..');
const repoRoot = resolve(webRoot, '..');

const routesMap = JSON.parse(readFileSync(resolve(webRoot, 'public', 'data', 'routes-map.json'), 'utf8'));
const meta = JSON.parse(readFileSync(resolve(webRoot, 'public', 'data', 'map-meta.json'), 'utf8'));
let tilesUrl = 'https://tiles.openfreemap.org/planet/20261122_124456_pt/{z}/{x}/{y}.pbf';
try { const p = JSON.parse(readFileSync(resolve(webRoot, 'lib', 'data', 'planet-tiles.json'), 'utf8')); if (p.tiles && p.tiles[0]) tilesUrl = p.tiles[0]; } catch {}

const routes = routesMap.map((r) => ({
  id: r.id, name: r.name, region: r.region, country: r.country,
  difficulty: r.difficulty, distanceKm: r.distanceKm,
  label: (meta.shortLabels && meta.shortLabels[r.id]) || r.name,
  coords: r.coords,
}));
const DATA = { routes };
const maplibreCss = '../web/node_modules/maplibre-gl/dist/maplibre-gl.css';
const maplibreEsm = '../web/node_modules/maplibre-gl/dist/maplibre-gl.mjs';

const html = `<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>探索页信息架构原型 · C 档 v3</title>
<link rel="stylesheet" href="${maplibreCss}" />
<style>
  :root{--canvas:#f4f4f2;--ink:#0b0b0c;--ink2:#58585c;--ink3:#9c9c9f;--hair:rgba(11,11,12,.10);--r:14px;
    --sans:-apple-system,'Segoe UI','PingFang SC','Microsoft YaHei',sans-serif;--mono:'JetBrains Mono',ui-monospace,monospace;}
  *{box-sizing:border-box;margin:0;padding:0}
  html,body{height:100%;font-family:var(--sans);color:var(--ink);background:var(--canvas)}
  #map{position:absolute;inset:0}
  .bar{position:absolute;top:14px;left:14px;right:14px;z-index:5;display:flex;gap:10px;align-items:center;pointer-events:none}
  .pill{pointer-events:auto;background:rgba(255,255,255,.92);backdrop-filter:blur(14px);border:1px solid var(--hair);border-radius:999px;height:44px;display:flex;align-items:center;gap:8px;padding:0 16px;box-shadow:0 6px 18px rgba(0,0,0,.10);font-size:13px;color:var(--ink3);flex:1;min-width:0}
  .pill svg{width:16px;height:16px;flex:0 0 auto}
  .mode{pointer-events:auto;background:var(--ink);color:#fff;border-radius:999px;height:44px;display:flex;align-items:center;padding:0 16px;font-size:12.5px;font-weight:700;white-space:nowrap;box-shadow:0 6px 18px rgba(0,0,0,.18)}
  .legend{position:absolute;left:14px;bottom:14px;z-index:5;background:rgba(255,255,255,.92);backdrop-filter:blur(14px);border:1px solid var(--hair);border-radius:var(--r);padding:12px 14px;font-size:12px;color:var(--ink2);line-height:1.9;box-shadow:0 8px 24px rgba(0,0,0,.10);max-width:268px}
  .legend b{color:var(--ink);font-weight:700}
  .legend .row{display:flex;align-items:center;gap:8px}
  .ln{width:20px;height:0;border-top:2px solid #6f6f74;flex:0 0 auto}
  .ln.sel{border-top:3px solid var(--ink)}
  .bubble{position:absolute;left:50%;bottom:24px;transform:translateX(-50%) translateY(10px);z-index:6;background:var(--ink);color:#fff;border-radius:16px;padding:12px 18px;min-width:220px;box-shadow:0 16px 40px rgba(0,0,0,.28);opacity:0;pointer-events:none;transition:opacity .2s,transform .2s}
  .bubble.on{opacity:1;transform:translateX(-50%) translateY(0);pointer-events:auto}
  .bubble .rg{font-family:var(--mono);font-size:10px;letter-spacing:.14em;text-transform:uppercase;opacity:.7}
  .bubble .nm{font-size:17px;font-weight:750;margin-top:3px}
  .bubble .mt{font-size:12px;opacity:.75;margin-top:4px;font-family:var(--mono)}
  .bubble .lp{display:inline-block;margin-top:6px;font-size:10px;border:1px solid rgba(255,255,255,.4);border-radius:6px;padding:1px 6px}
  .hint{position:absolute;right:14px;bottom:14px;z-index:5;font-size:11px;color:var(--ink3);background:rgba(255,255,255,.8);padding:6px 10px;border-radius:8px;border:1px solid var(--hair)}
  .cap{display:inline-flex;align-items:center;gap:6px;background:rgba(255,255,255,.95);backdrop-filter:blur(10px);border:1px solid rgba(11,11,12,.12);border-radius:999px;height:30px;padding:0 9px 0 12px;font-family:var(--sans);font-size:12.5px;font-weight:650;color:var(--ink);box-shadow:0 4px 14px rgba(0,0,0,.12);cursor:pointer;white-space:nowrap;transition:transform .12s,background .12s}
  .cap:hover{background:#fff;transform:translateY(-1px)}
  .cap i{font-style:normal;font-family:var(--mono);font-size:10.5px;background:var(--ink);color:#fff;border-radius:999px;min-width:16px;height:16px;display:inline-flex;align-items:center;justify-content:center;padding:0 4px}
  .globe{position:absolute;right:14px;bottom:120px;z-index:6;background:rgba(255,255,255,.95);border:1px solid var(--hair);border-radius:10px;height:34px;padding:0 12px;font-size:12px;font-weight:650;color:var(--ink);box-shadow:0 6px 18px rgba(0,0,0,.12);cursor:pointer}
  @media (max-width:640px){.legend{display:none}}
</style>
</head>
<body>
<div id="map"></div>
<div class="bar">
  <div class="pill"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/></svg><span>搜索路线、山脉或地区...</span></div>
  <div class="mode" id="mode">—</div>
</div>
<div class="legend">
  <div style="margin-bottom:6px"><b>缩放分级（v4 · 地区入口）</b></div>
  <div class="row"><span style="width:14px;height:22px;border-radius:999px;border:1px solid rgba(11,11,12,.12);background:#fff;flex:0 0 auto"></span><span>Z0 全球：地区入口胶囊（点击下钻）</span></div>
  <div class="row"><span class="ln"></span><span>Z1 区域：缩略线 + 起点</span></div>
  <div class="row"><svg width="12" height="12" viewBox="0 0 24 24"><circle cx="12" cy="12" r="6" fill="#0b0b0c" stroke="#fff" stroke-width="2"/></svg><span>起点 = 黑点（白晕）</span></div>
  <div class="row"><svg width="11" height="14" viewBox="0 0 24 28"><path d="M5 2v24" stroke="#0b0b0c" stroke-width="1.8" stroke-linecap="round"/><path d="M5 3l15 5-15 5z" fill="#0b0b0c" stroke="#fff" stroke-width="1"/></svg><span>终点 = 小旗（仅近景）</span></div>
  <div class="row"><svg width="14" height="14" viewBox="0 0 24 24"><path d="M6 12a6 6 0 1 1 2 4.5" fill="none" stroke="#0b0b0c" stroke-width="1.8" stroke-linecap="round"/><path d="M4 16l0-4 4 0" fill="none" stroke="#0b0b0c" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="12" cy="12" r="2.4" fill="#0b0b0c"/></svg><span>环线：单点「起止合一」</span></div>
  <div class="row"><span class="ln sel"></span><span>选中：加粗 + 其余淡化</span></div>
  <div class="hint" style="position:static;margin-top:8px">缩放只做尺寸插值 → 不闪</div>
</div>
<div class="bubble" id="bubble">
  <div class="rg" id="b-rg"></div>
  <div class="nm" id="b-nm"></div>
  <div class="mt" id="b-mt"></div>
  <div id="b-lp"></div>
</div>
<div class="hint" id="zoomhint">zoom —</div>
<button class="globe" id="globe">全球</button>

<script type="module">
import * as maplibregl from '${maplibreEsm}';
const DATA = __DATA__;
const routes = DATA.routes;
const routeById = {};
routes.forEach(function(r){ routeById[r.id]=r; });
let selectedId = null;
window.__dbg = { stage:'boot' };

function distanceMeters(a,b){
  const kx = Math.cos(((a[1]+b[1])/2)*Math.PI/180)*111320;
  const dx=(a[0]-b[0])*kx, dy=(a[1]-b[1])*110540;
  return Math.sqrt(dx*dx+dy*dy);
}
routes.forEach(function(r){
  if(r.coords.length<2){ r.loop=false; return; }
  const ends=distanceMeters(r.coords[0], r.coords[r.coords.length-1]);
  r.loop = ends < Math.max(250, r.distanceKm*1000*0.03);
});
const nonLoop = routes.filter(function(r){return !r.loop && r.coords.length;});
const loopRoutes = routes.filter(function(r){return r.loop && r.coords.length;});

const GROUP_DEF = { '中国':'中国','日本':'日本','美国':'北美','意大利':'欧洲','法国':'欧洲','英国':'欧洲','西班牙':'欧洲','冰岛':'欧洲','澳大利亚':'大洋洲','新西兰':'大洋洲','秘鲁':'南美','智利':'南美','阿根廷':'南美','坦桑尼亚':'非洲','南非':'非洲','摩洛哥':'非洲','尼泊尔':'喜马拉雅' };
const groups = {};
routes.forEach(function(r){
  if(!r.coords.length) return;
  const g = GROUP_DEF[r.country] || r.country;
  if(!groups[g]) groups[g] = { name:g, count:0, minLng:180, maxLng:-180, minLat:90, maxLat:-90 };
  const G = groups[g]; G.count += 1;
  r.coords.forEach(function(c){ if(c[0]<G.minLng)G.minLng=c[0]; if(c[0]>G.maxLng)G.maxLng=c[0]; if(c[1]<G.minLat)G.minLat=c[1]; if(c[1]>G.maxLat)G.maxLat=c[1]; });
});
const groupList = Object.keys(groups).map(function(k){ return groups[k]; });

function linesFC(){
  return { type:'FeatureCollection', features: routes.filter(function(r){return r.coords.length>=2;}).map(function(r){
    const sel=r.id===selectedId;
    return { type:'Feature', properties:{ id:r.id, name:r.name, selected:sel, dim: !!selectedId && !sel },
      geometry:{ type:'LineString', coordinates:r.coords } };
  }) };
}
function startsFC(){
  return { type:'FeatureCollection', features: nonLoop.map(function(r){
    return { type:'Feature', properties:{ id:r.id, selected: r.id===selectedId }, geometry:{ type:'Point', coordinates:r.coords[0] } };
  }) };
}
function loopsFC(){
  return { type:'FeatureCollection', features: loopRoutes.map(function(r){
    return { type:'Feature', properties:{ id:r.id, selected: r.id===selectedId }, geometry:{ type:'Point', coordinates:r.coords[0] } };
  }) };
}
function endsFC(){
  return { type:'FeatureCollection', features: nonLoop.map(function(r){
    return { type:'Feature', properties:{ id:r.id, selected: r.id===selectedId }, geometry:{ type:'Point', coordinates:r.coords[r.coords.length-1] } };
  }) };
}
// 固定地理网格聚合（不随 zoom 重算 → 不闪）
function clustersGeo(){
  const step=8; const cells={};
  routes.forEach(function(r){
    if(!r.coords.length) return;
    const m=r.coords[Math.floor(r.coords.length/2)];
    const k=Math.floor((m[0]+180)/step)+':'+Math.floor((m[1]+90)/step);
    if(!cells[k]) cells[k]={lng:0,lat:0,n:0};
    const c=cells[k]; c.lng+=m[0]; c.lat+=m[1]; c.n++;
  });
  return { type:'FeatureCollection', features:Object.keys(cells).map(function(k){
    const c=cells[k]; return { type:'Feature', properties:{count:c.n}, geometry:{type:'Point',coordinates:[c.lng/c.n,c.lat/c.n]} };
  }) };
}
function iconFinish(){
  const s=44,c=document.createElement('canvas'); c.width=s;c.height=s; const x=c.getContext('2d');
  x.lineCap='round';
  x.strokeStyle='rgba(255,255,255,0.96)'; x.lineWidth=6; x.beginPath(); x.moveTo(13,7); x.lineTo(13,37); x.stroke();
  x.strokeStyle='#0b0b0c'; x.lineWidth=2; x.beginPath(); x.moveTo(13,7); x.lineTo(13,37); x.stroke();
  x.beginPath(); x.moveTo(13,7); x.lineTo(33,13); x.lineTo(13,19); x.closePath(); x.fillStyle='#0b0b0c'; x.fill(); x.lineWidth=1.6; x.strokeStyle='#ffffff'; x.stroke();
  return {width:s,height:s,data:x.getImageData(0,0,s,s).data};
}
function iconLoop(){
  const s=44,c=document.createElement('canvas'); c.width=s;c.height=s; const x=c.getContext('2d');
  x.beginPath(); x.arc(22,22,16,0,7); x.fillStyle='rgba(255,255,255,0.96)'; x.fill();
  x.beginPath(); x.arc(22,22,15,0,7); x.lineWidth=1.4; x.strokeStyle='rgba(11,11,12,0.5)'; x.stroke();
  x.strokeStyle='#0b0b0c'; x.lineWidth=2; x.lineCap='round';
  x.beginPath(); x.arc(22,22,10,Math.PI*0.15,Math.PI*1.75); x.stroke();
  const ax=22+10*Math.cos(Math.PI*0.15), ay=22+10*Math.sin(Math.PI*0.15);
  x.beginPath(); x.moveTo(ax+3,ay); x.lineTo(ax-2,ay-3); x.lineTo(ax-2,ay+3); x.closePath(); x.fillStyle='#0b0b0c'; x.fill();
  x.beginPath(); x.arc(22,22,3.2,0,7); x.fillStyle='#0b0b0c'; x.fill();
  return {width:s,height:s,data:x.getImageData(0,0,s,s).data};
}

const STYLE = {
  version: 8,
  glyphs:'https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf',
  sources:{ openmaptiles:{ type:'vector', tiles:[__TILES__], minzoom:0, maxzoom:14, attribution:'© OpenFreeMap · © OpenStreetMap contributors' } },
  layers:[
    { id:'bg', type:'background', paint:{ 'background-color':'#eef1ec' } },
    { id:'water', type:'fill', source:'openmaptiles', 'source-layer':'water', paint:{ 'fill-color':'#cfe1e8' } },
    { id:'landcover', type:'fill', source:'openmaptiles', 'source-layer':'landcover', paint:{ 'fill-color':'#e6ecdf','fill-opacity':0.6 } },
    { id:'transportation', type:'line', source:'openmaptiles', 'source-layer':'transportation', minzoom:6, layout:{ 'line-cap':'round' }, paint:{ 'line-color':'#d7d7d0','line-width':['interpolate',['linear'],['zoom'],6,0.5,12,1.6] } },
    { id:'boundary', type:'line', source:'openmaptiles', 'source-layer':'boundary', paint:{ 'line-color':'#c9c9c2','line-width':0.8 } }
  ]
};

const map = new maplibregl.Map({ container:'map', style:STYLE, center:[110,28], zoom:2, attributionControl:true });
map.addControl(new maplibregl.NavigationControl({ showCompass:false }), 'bottom-right');
map.on('error', function(e){ try{ (window.__dbg.styleErr||(window.__dbg.styleErr=[])).push(String((e&&e.error&&e.error.message)||(e&&e.message)||e)); }catch(_){} });

let inited=false;
function safeAdd(name, layer){ try{ if(!map.getLayer(name)) map.addLayer(layer); }catch(e){ (window.__dbg.layerErr||(window.__dbg.layerErr={}))[name]=String((e&&e.message)||e); } }

function ensureLayers(){
  if(inited) return;
  try{
    if(!map.getStyle()){ window.__dbg.stage='no-style'; return; }
    if(!map.hasImage('ft-finish')) map.addImage('ft-finish', iconFinish(), { pixelRatio:2 });
    if(!map.hasImage('ft-loop')) map.addImage('ft-loop', iconLoop(), { pixelRatio:2 });

    if(!map.getSource('routes')) map.addSource('routes', { type:'geojson', data: linesFC() });
    safeAdd('routes-line', { id:'routes-line', type:'line', source:'routes', minzoom:5,
      layout:{ 'line-cap':'round','line-join':'round' },
      paint:{ 'line-color':['case',['get','selected'],'#0b0b0c','#6f6f74'],
        'line-width':['interpolate',['linear'],['zoom'],
          5,['case',['get','selected'],2.2,1.0],
          12,['case',['get','selected'],3.6,2.0]],
        'line-opacity':['case',['get','selected'],1,['case',['get','dim'],0.22,0.62]] } });


    // 起点：circle（不参与碰撞剔除，缩放只做尺寸插值 → 不闪）；白晕 + 黑点
    if(!map.getSource('starts')) map.addSource('starts', { type:'geojson', data: startsFC() });
    safeAdd('starts-halo', { id:'starts-halo', type:'circle', source:'starts', minzoom:5,
      paint:{ 'circle-radius':['interpolate',['linear'],['zoom'],
          5,['case',['get','selected'],7,5.4],
          12,['case',['get','selected'],11,8]],
        'circle-color':'#ffffff','circle-opacity':0.95 } });
    safeAdd('starts', { id:'starts', type:'circle', source:'starts', minzoom:5,
      paint:{ 'circle-radius':['interpolate',['linear'],['zoom'],
          5,['case',['get','selected'],5,3.6],
          12,['case',['get','selected'],8,5.6]],
        'circle-color':'#0b0b0c' } });

    // 环线：单点环标（allow-overlap 不因避让而闪）
    if(!map.getSource('loops')) map.addSource('loops', { type:'geojson', data: loopsFC() });
    safeAdd('loops', { id:'loops', type:'symbol', source:'loops', minzoom:5,
      layout:{ 'icon-image':'ft-loop','icon-size':['case',['get','selected'],1.15,0.9],'icon-allow-overlap':true,'icon-ignore-placement':true } });

    // 终点旗：仅近景，allow-overlap 不避让（数量少不闪）
    if(!map.getSource('ends')) map.addSource('ends', { type:'geojson', data: endsFC() });
    safeAdd('ends', { id:'ends', type:'symbol', source:'ends', minzoom:8,
      layout:{ 'icon-image':'ft-finish','icon-size':['interpolate',['linear'],['zoom'],8,0.85,12,1.1],
        'icon-anchor':'bottom','icon-allow-overlap':true,'icon-ignore-placement':true } });

    inited=true; window.__dbg.stage='inited';
    if(!window.__fitted){
      window.__fitted = true;
      const all = []; routes.forEach(function(r){ r.coords.forEach(function(c){ all.push(c); }); });
      if(all.length) map.fitBounds(boundsOf(all), { padding:80, duration:0 });
      window.__groups = groupList.map(function(g){
        const el = document.createElement('button'); el.type='button'; el.className='cap';
        el.innerHTML = '<span>'+g.name+'</span><i>'+g.count+'</i>';
        el.addEventListener('click', function(){
          map.fitBounds([[g.minLng,g.minLat],[g.maxLng,g.maxLat]], { padding:{top:96,left:56,right:56,bottom:120}, duration:800, maxZoom:10 });
        });
        return new maplibregl.Marker({ element:el, anchor:'center' }).setLngLat([(g.minLng+g.maxLng)/2,(g.minLat+g.maxLat)/2]).addTo(map);
      });
      const gb = document.getElementById('globe');
      if(gb) gb.addEventListener('click', function(){ map.fitBounds(boundsOf(all), { padding:80, duration:600 }); });
    }
    updateMode();
  }catch(e){ window.__dbg.stage='error'; window.__dbg.err=String((e&&e.stack)||e); }
}
map.on('load', ensureLayers); map.on('style.load', ensureLayers); map.on('idle', ensureLayers);
let tries=0; const iv=setInterval(function(){ tries+=1; ensureLayers(); if(inited||tries>40) clearInterval(iv); }, 300);

function updateData(){
  if(map.getSource('routes')) map.getSource('routes').setData(linesFC());
  if(map.getSource('starts')) map.getSource('starts').setData(startsFC());
  if(map.getSource('loops')) map.getSource('loops').setData(loopsFC());
  if(map.getSource('ends')) map.getSource('ends').setData(endsFC());
}
function updateMode(){
  const z=map.getZoom();
  const mode = z<5 ? 'Z0 · 全球（地区入口）' : z<8 ? 'Z1 · 区域（缩略线+起点）' : selectedId ? 'Z3 · 选中路线' : 'Z2 · 近景（起点+旗）';
  const el=document.getElementById('mode'); if(el) el.textContent=mode;
  const zh=document.getElementById('zoomhint'); if(zh) zh.textContent='zoom '+z.toFixed(1);
  const showCaps = z < 5.0;
  if(window.__groups) window.__groups.forEach(function(m){ const e=m.getElement(); if(e) e.style.display = showCaps ? '' : 'none'; });
}
map.on('zoom', updateMode);
map.on('moveend', updateMode);

function boundsOf(coords){
  let a=180,b=-180,c=90,d=-90;
  coords.forEach(function(p){ if(p[0]<a)a=p[0]; if(p[0]>b)b=p[0]; if(p[1]<c)c=p[1]; if(p[1]>d)d=p[1]; });
  return [[a,c],[b,d]];
}
map.on('click', function(e){
  const hit=map.queryRenderedFeatures(e.point, { layers:['routes-line','starts','ends','loops'] });
  if(hit && hit.length){ select(hit[0].properties.id); } else { deselect(); }
});
function select(id){
  const r=routeById[id]; if(!r) return;
  selectedId=id;
  updateData();
  map.fitBounds(boundsOf(r.coords), { padding:{top:120,right:70,bottom:180,left:70}, duration:800, maxZoom:13 });
  const set=function(e,v){ const el=document.getElementById(e); if(el) el.textContent=v; };
  set('b-rg',(r.region||'')+(r.country?(' · '+r.country):''));
  set('b-nm',r.name);
  set('b-mt', r.distanceKm+' km · 难度 '+r.difficulty+' · '+r.label);
  const lp=document.getElementById('b-lp'); if(lp) lp.innerHTML = r.loop ? '<span class="lp">环线 · 起止同一地点</span>' : '';
  const b=document.getElementById('bubble'); if(b) b.classList.add('on');
  updateMode();
}
function deselect(){ selectedId=null; updateData(); const b=document.getElementById('bubble'); if(b) b.classList.remove('on'); updateMode(); }
window.__map=map; window.__select=select; window.__deselect=deselect;
<\/script>
</body>
</html>`;

const outPath = resolve(repoRoot, 'design-demo', 'explore-ia-prototype.html');
const out = html.replace('__DATA__', JSON.stringify(DATA)).replace('__TILES__', JSON.stringify(tilesUrl));
writeFileSync(outPath, out);
console.log('[prototype] written ->', outPath);
console.log('[prototype] routes:', routes.length, 'maplibre:', existsSync(resolve(webRoot, 'node_modules/maplibre-gl/dist/maplibre-gl.mjs')));