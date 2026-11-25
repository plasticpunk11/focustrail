#!/usr/bin/env node
/**
 * 通过 Chrome DevTools Protocol 打开一个 URL，等待指定时间后截图并输出控制台/网络错误。
 * 仅用于本地验收（Web 地图与字体渲染）。
 *
 * 用法：node tools/web_probe.mjs <url> <screenshot.png> [waitMs=20000] [port=9222]
 */

import { writeFile } from 'node:fs/promises';

const url = process.argv[2] ?? 'http://localhost:8090/';
const screenshotPath = process.argv[3] ?? 'build/probe.png';
const waitMs = Number(process.argv[4] ?? 20000);
const port = Number(process.argv[5] ?? 9222);

const targets = await (await fetch(`http://127.0.0.1:${port}/json`)).json();
const page = targets.find((target) => target.type === 'page');
if (!page) {
  throw new Error('no page target; start Chrome with --remote-debugging-port');
}

const socket = new WebSocket(page.webSocketDebuggerUrl);
let id = 0;
const pending = new Map();
const events = [];

socket.addEventListener('message', (event) => {
  const message = JSON.parse(event.data);
  if (message.id !== undefined && pending.has(message.id)) {
    const { resolve, reject } = pending.get(message.id);
    pending.delete(message.id);
    if (message.error) reject(new Error(message.error.message));
    else resolve(message.result);
    return;
  }
  events.push(message);
});

await new Promise((resolve, reject) => {
  socket.addEventListener('open', resolve, { once: true });
  socket.addEventListener('error', reject, { once: true });
});

function send(method, params = {}) {
  id += 1;
  return new Promise((resolve, reject) => {
    pending.set(id, { resolve, reject });
    socket.send(JSON.stringify({ id, method, params }));
  });
}

await send('Page.enable');
await send('Runtime.enable');
await send('Network.enable');
await send('Log.enable');
await send('Emulation.setDeviceMetricsOverride', {
  width: 430,
  height: 932,
  deviceScaleFactor: 2,
  mobile: true,
});
await send('Page.navigate', { url });
await new Promise((resolve) => setTimeout(resolve, waitMs));

const evaluated = await send('Runtime.evaluate', {
  expression: `JSON.stringify({
    canvases: document.querySelectorAll('canvas').length,
    maplibreContainers: document.querySelectorAll('.maplibregl-map').length,
    title: document.title,
    bodyText: document.body.innerText.slice(0, 300)
  })`,
  returnByValue: true,
});
const shot = await send('Page.captureScreenshot', { format: 'png' });
await writeFile(screenshotPath, Buffer.from(shot.data, 'base64'));

const interesting = events.filter((event) =>
  ['Runtime.consoleAPICalled', 'Runtime.exceptionThrown', 'Log.entryAdded', 'Network.loadingFailed'].includes(event.method)
);
for (const event of interesting.slice(-40)) {
  if (event.method === 'Runtime.consoleAPICalled') {
    const text = (event.params.args ?? []).map((arg) => arg.value ?? arg.description ?? '').join(' ');
    console.log(`[console.${event.params.type}] ${text}`);
  } else if (event.method === 'Runtime.exceptionThrown') {
    console.log(`[exception] ${event.params.exceptionDetails.text} ${event.params.exceptionDetails.exception?.description ?? ''}`);
  } else if (event.method === 'Log.entryAdded') {
    console.log(`[log.${event.params.entry.level}] ${event.params.entry.text}`);
  } else {
    console.log(`[network-failed] ${event.params.errorText} ${event.params.blockedReason ?? ''} ${event.params.type} ${event.params.requestId}`);
  }
}
console.log(`[probe] ${evaluated.result.value}`);
console.log(`[probe] screenshot -> ${screenshotPath}`);
socket.close();