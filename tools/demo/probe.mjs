// Quick probe: load the app in a mobile viewport, screenshot, report console logs.
import { writeFileSync, mkdirSync } from 'node:fs';
import { connect, sleep } from './cdp.mjs';

const outDir = process.argv[2];
const port = Number(process.argv[3] || 9333);
mkdirSync(outDir, { recursive: true });

const cdp = await connect(port);
const logs = [];
cdp.on('Runtime.consoleAPICalled', (p) =>
  logs.push(`[${p.type}] ${p.args.map((a) => a.value ?? a.description ?? '').join(' ')}`),
);
cdp.on('Runtime.exceptionThrown', (p) =>
  logs.push(`[exception] ${p.exceptionDetails.text} ${p.exceptionDetails.exception?.description ?? ''}`),
);

await cdp.send('Page.enable');
await cdp.send('Runtime.enable');
await cdp.send('Log.enable');
await cdp.send('Emulation.setDeviceMetricsOverride', {
  width: 390,
  height: 844,
  deviceScaleFactor: 2,
  mobile: true,
  screenWidth: 390,
  screenHeight: 844,
});
await cdp.send('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 1 });
await cdp.send('Page.navigate', { url: 'http://127.0.0.1:8765/' });

let ready = false;
for (let i = 0; i < 60; i++) {
  await sleep(500);
  const res = await cdp.send('Runtime.evaluate', {
    expression: `(() => { const g = document.querySelector('flutter-view') || document.querySelector('flt-glass-pane'); return !!g; })()`,
    returnByValue: true,
  });
  if (res.result.value) {
    ready = true;
    break;
  }
}
console.log('flutter view ready:', ready);
await sleep(2500);

const info = await cdp.send('Runtime.evaluate', {
  expression: `JSON.stringify({ title: document.title, dpr: devicePixelRatio, w: innerWidth, h: innerHeight, body: document.body.innerHTML.slice(0, 1500) })`,
  returnByValue: true,
});
console.log(info.result.value);
console.log('LOGS:\n' + logs.join('\n'));

const shot = await cdp.send('Page.captureScreenshot', { format: 'png' });
writeFileSync(`${outDir}/probe_onboarding.png`, Buffer.from(shot.data, 'base64'));
console.log('saved probe_onboarding.png');
cdp.close();
