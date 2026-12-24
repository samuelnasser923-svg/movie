// Touch input helpers over CDP (Input.dispatchTouchEvent).
import { sleep } from './cdp.mjs';

const easeInOut = (t) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);

export async function tap(cdp, x, y, holdMs = 70) {
  await cdp.send('Input.dispatchTouchEvent', {
    type: 'touchStart',
    touchPoints: [{ x, y, id: 1, radiusX: 8, radiusY: 8, force: 1 }],
  });
  await sleep(holdMs);
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
}

/**
 * Drag from (x1,y1) to (x2,y2) over durationMs with an eased velocity profile.
 * Returns the actual timeline of points for recording overlays.
 */
export async function swipe(cdp, x1, y1, x2, y2, durationMs = 500, { steps = 36, holdAtEndMs = 0 } = {}) {
  const t0 = performance.now();
  const pointAt = (t) => {
    const p = easeInOut(Math.min(1, Math.max(0, t)));
    return { x: x1 + (x2 - x1) * p, y: y1 + (y2 - y1) * p };
  };
  const start = pointAt(0);
  await cdp.send('Input.dispatchTouchEvent', {
    type: 'touchStart',
    touchPoints: [{ x: start.x, y: start.y, id: 1, radiusX: 10, radiusY: 10, force: 1 }],
  });
  const timeline = [{ t: 0, x: start.x, y: start.y }];
  for (let i = 1; i <= steps; i++) {
    const target = (i / steps) * durationMs;
    const wait = target - (performance.now() - t0);
    if (wait > 0) await sleep(wait);
    const pt = pointAt((performance.now() - t0) / durationMs);
    timeline.push({ t: performance.now() - t0, x: pt.x, y: pt.y });
    await cdp.send('Input.dispatchTouchEvent', {
      type: 'touchMove',
      touchPoints: [{ x: pt.x, y: pt.y, id: 1, radiusX: 10, radiusY: 10, force: 1 }],
    });
  }
  if (holdAtEndMs > 0) {
    await sleep(holdAtEndMs);
  }
  const endT = performance.now() - t0;
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  timeline.push({ t: endT, x: x2, y: y2 });
  return timeline;
}
