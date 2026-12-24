// Probe interactions: tap Explore Now, swipe carousel, scroll, swipe action row.
import { writeFileSync, mkdirSync } from 'node:fs';
import { connect, sleep } from './cdp.mjs';
import { tap, swipe } from './input.mjs';

const outDir = process.argv[2];
const port = Number(process.argv[3] || 9333);
mkdirSync(outDir, { recursive: true });
const shot = async (cdp, name) => {
  const s = await cdp.send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`${outDir}/${name}.png`, Buffer.from(s.data, 'base64'));
  console.log('saved', name);
};

const cdp = await connect(port);
await cdp.send('Page.enable');
await cdp.send('Runtime.enable');
await cdp.send('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 2, mobile: true, screenWidth: 390, screenHeight: 844 });
await cdp.send('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 1 });
await cdp.send('Page.navigate', { url: 'http://127.0.0.1:8765/' });
await sleep(7000);
await shot(cdp, 'i0_onboarding');

await tap(cdp, 195, 790);
await sleep(1200);
await shot(cdp, 'i1_home');

await swipe(cdp, 330, 300, 60, 300, 450);
await sleep(900);
await shot(cdp, 'i2_carousel_left');

await swipe(cdp, 60, 300, 330, 300, 450);
await sleep(900);
await shot(cdp, 'i3_carousel_right');

await swipe(cdp, 195, 760, 195, 340, 500);
await sleep(900);
await shot(cdp, 'i4_scrolled');

await swipe(cdp, 340, 620, 60, 620, 450);
await sleep(900);
await shot(cdp, 'i5_action_swipe');

cdp.close();
