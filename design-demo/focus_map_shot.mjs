const task = await taskSpace("focus-map-verify");
const page = (await task.pages())[0] ?? (await task.adopt((await task.tabs())[0].page));

await page.goto("file:///<repo>/focustrail_flutter/assets/webview/focus_map.html", { timeout: 60000 });

let ready = false;
for (let i = 0; i < 40 && !ready; i++) {
  await page.waitForTimeout(1500);
  try { ready = await page.evaluate("window.__ready === true"); } catch (e) {}
}
await page.waitForTimeout(6000);

let loaded = false, terrain = false, zoom = "";
try { loaded = await page.evaluate("!!(window.__map && window.__map.loaded())"); } catch (e) {}
try { terrain = await page.evaluate("!!(window.__map && window.__map.getTerrain && window.__map.getTerrain())"); } catch (e) {}
try { zoom = await page.evaluate("window.__map ? window.__map.getZoom().toFixed(2) : 'none'"); } catch (e) {}

await page.screenshot({ path: "<repo>/design-demo/focus_map_ego.png" });
console.log("ready=" + ready + " loaded=" + loaded + " terrain=" + terrain + " zoom=" + zoom);