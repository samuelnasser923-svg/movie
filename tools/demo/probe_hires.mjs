// Probe high-res screencast on a Chrome instance launched with --window-size=1170,2532 --force-device-scale-factor=3
import { writeFileSync, mkdirSync } from 'node:fs';
import { connect, sleep } from './cdp.mjs';
import { tap, swipe } from './input.mjs';

const outDir = process.argv[2];
mkdirSync(outDir, { recursive: true });
const cdp = await connect(Number(process.argv[3] || 9334));
await cdp.send('Page.enable');
await cdp.send('Runtime.enable');
let info = await cdp.send('Runtime.evaluate', { expression: 'JSON.stringify({w:innerWidth,h:innerHeight,dpr:devicePixelRatio})', returnByValue: true });
console.log('viewport:', info.result.value);
await cdp.send('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 1 });
await cdp.send('Page.navigate', { url: 'http://127.0.0.1:8765/' });
await sleep(7000);
info = await cdp.send('Runtime.evaluate', { expression: 'JSON.stringify({w:innerWidth,h:innerHeight,dpr:devicePixelRatio})', returnByValue: true });
console.log('after load viewport:', info.result.value);

const frames = [];
cdp.on('Page.screencastFrame', async (p) => {
  frames.push({ t: performance.now(), data: p.data });
  try { await cdp.send('Page.screencastFrameAck', { sessionId: p.sessionId }); } catch {}
});
await cdp.send('Page.startScreencast', { format: 'png', everyNthFrame: 1 });
await sleep(600);
await cdp.send('Page.stopScreencast');
console.log('frames:', frames.length);
if (frames.length) writeFileSync(`${outDir}/hires.png`, Buffer.from(frames[frames.length - 1].data, 'base64'));
// also a direct screenshot for comparison
const s = await cdp.send('Page.captureScreenshot', { format: 'png' });
writeFileSync(`${outDir}/hires_shot.png`, Buffer.from(s.data, 'base64'));
cdp.close();
