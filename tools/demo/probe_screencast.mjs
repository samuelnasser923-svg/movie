// Probe screencast capture: frames emitted, resolution and timing during a swipe.
import { writeFileSync, mkdirSync } from 'node:fs';
import { connect, sleep } from './cdp.mjs';
import { tap, swipe } from './input.mjs';

const outDir = process.argv[2];
const dpr = Number(process.argv[3] || 2);
mkdirSync(outDir, { recursive: true });

const cdp = await connect(9333);
await cdp.send('Page.enable');
await cdp.send('Runtime.enable');
await cdp.send('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: dpr, mobile: true, screenWidth: 390, screenHeight: 844 });
await cdp.send('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 1 });
await cdp.send('Page.navigate', { url: 'http://127.0.0.1:8765/' });
await sleep(7000);
await tap(cdp, 195, 790);
await sleep(1500);

const frames = [];
const t0 = performance.now();
cdp.on('Page.screencastFrame', async (p) => {
  const t = performance.now() - t0;
  frames.push({ t, ts: p.metadata.timestamp, data: p.data });
  try {
    await cdp.send('Page.screencastFrameAck', { sessionId: p.sessionId });
  } catch {}
});

await cdp.send('Page.startScreencast', { format: 'jpeg', quality: 95, everyNthFrame: 1 });
await sleep(500);
await swipe(cdp, 330, 300, 60, 300, 500);
await sleep(900);
await swipe(cdp, 195, 730, 195, 300, 600);
await sleep(1200);
await cdp.send('Page.stopScreencast');

console.log('frames:', frames.length, 'over', ((performance.now() - t0) / 1000).toFixed(2), 's');
let prev = 0;
const times = frames.map((f) => f.t);
console.log('timestamps(ms):', times.map((x) => x.toFixed(0)).join(', '));
for (let i = 0; i < Math.min(frames.length, 400); i++) {
  const name = `f_${String(i).padStart(3, '0')}.jpg`;
  writeFileSync(`${outDir}/${name}`, Buffer.from(frames[i].data, 'base64'));
}
if (frames.length) {
  const buf = Buffer.from(frames[Math.floor(frames.length / 2)].data, 'base64');
  // Write metadata JSON
  writeFileSync(`${outDir}/timing.json`, JSON.stringify(times));
  console.log('mid frame bytes:', buf.length, 'jpeg size:', buf.readUInt32BE?.(0));
}
cdp.close();
