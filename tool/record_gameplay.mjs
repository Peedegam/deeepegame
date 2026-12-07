// Records Harbor Lights gameplay for the Play Store preview video.
// Needs: a web build of the game served at http://localhost:8766/ with
// SemanticsBinding.instance.ensureSemantics() enabled (preview build only),
// `npm i playwright` + `npx playwright install ffmpeg`, and Microsoft Edge.
// Output: clipA/ and clipB/ .webm files + marks.json; edit with ffmpeg
// (see store/STORE_LISTING.md → Preview video).

import { chromium } from 'playwright';
import fs from 'fs';
const URL = 'http://localhost:8766/';
const VP = { width: 540, height: 960 };
const wait = (p, ms) => p.waitForTimeout(ms);
const btn = (p, name) => p.getByRole('button', { name }).first();
async function tap(p, name, after = 900) { await btn(p, name).click({ timeout: 8000 }); await wait(p, after); }

const browser = await chromium.launch({ channel: 'msedge' });
const marks = {};

// ---------- Clip A: a new player ----------
{
  fs.rmSync('clipA', { recursive: true, force: true });
  const ctx = await browser.newContext({ viewport: VP, recordVideo: { dir: 'clipA', size: VP } });
  const t0 = Date.now();
  const p = await ctx.newPage();
  await p.goto(URL);
  await p.getByText('Calm the harbour, one lamp at a time').first().waitFor({ timeout: 30000 });
  marks.A_start = (Date.now() - t0) / 1000 - 0.3;
  await btn(p, 'Light the first lamp').waitFor({ timeout: 15000 });
  await wait(p, 1600);
  await tap(p, 'Light the first lamp', 1500);
  await tap(p, /suggested tap/, 3800);             // board 1 → result
  await tap(p, 'Next board', 1400);
  for (const c of ['Row 1, column 1', 'Row 3, column 3']) await tap(p, new RegExp('^' + c + ':'), 700);
  await wait(p, 3200);
  await tap(p, 'Next board', 1400);
  for (const c of ['Row 1, column 1', 'Row 1, column 3', 'Row 3, column 2']) await tap(p, new RegExp('^' + c + ':'), 650);
  await wait(p, 3300);
  marks.A_end = (Date.now() - t0) / 1000;
  await ctx.close();
}

// ---------- Clip B: mid-game tour ----------
{
  fs.rmSync('clipB', { recursive: true, force: true });
  const ctx = await browser.newContext({ viewport: VP, recordVideo: { dir: 'clipB', size: VP } });
  await ctx.addInitScript(() => {
    if (localStorage.getItem('flutter.seeded')) return;
    const stars = {};
    for (let i = 1; i <= 15; i++) stars['pier-' + i] = i % 4 === 0 ? 2 : 3;
    for (let i = 1; i <= 15; i++) stars['market-' + i] = i % 3 === 0 ? 2 : 3;
    for (let i = 1; i <= 9; i++) stars['oldtown-' + i] = i % 2 === 0 ? 2 : 3;
    const days = [];
    for (let k = 0; k < 9; k++) { const d = new Date(); d.setDate(d.getDate() - k - 1); days.push(d.toISOString().slice(0, 10)); }
    const set = (k, v) => localStorage.setItem('flutter.' + k, JSON.stringify(v));
    set('stars_v2', JSON.stringify(stars)); set('shells', 342); set('oil', 7); set('nightBest', 12);
    set('dailySolved', days);
    set('owned', ['deco:boat', 'deco:bunting', 'deco:gulls', 'deco:moon', 'color:amber', 'style:flame']);
    set('equipped', JSON.stringify({ color: 'color:amber' }));
    set('seenIntro', ['pier', 'market', 'oldtown', 'shipyard', 'lighthouse']);
    set('achievements', ['first_light', 'ten_boards', 'par_10', 'steady_hand', 'pier_lit', 'market_lit', 'daily_1', 'daily_streak_7']);
    set('stats', JSON.stringify({ solved: 41, parSolves: 28, noUndoSolves: 22, taps: 260, hintsUsed: 3, shellsEarned: 1100, bestDailyStreak: 9 }));
    localStorage.setItem('flutter.seeded', '1');
  });
  const t0 = Date.now();
  const p = await ctx.newPage();
  await p.goto(URL);
  await btn(p, 'Settings').waitFor({ timeout: 30000 });
  await wait(p, 2500); // let emoji font + harbour settle
  marks.B_start = (Date.now() - t0) / 1000 - 0.1;
  await wait(p, 1500);
  // Pan the harbour panorama
  await p.mouse.move(270, 400);
  for (let i = 0; i < 14; i++) { await p.mouse.wheel(60, 0); await wait(p, 70); }
  await wait(p, 900);
  for (let i = 0; i < 14; i++) { await p.mouse.wheel(-60, 0); await wait(p, 50); }
  await wait(p, 500);
  // Old Town → a lens board with hints
  await tap(p, /^Old Town/, 1500);
  await tap(p, /Weaver's Lane/, 1500);
  for (let i = 0; i < 3; i++) {
    await tap(p, /^Hint/, 700);
    await tap(p, /suggested tap/, 900);
  }
  await tap(p, 'Back', 700);
  await tap(p, 'Back', 1000);
  // Daily Lamp
  await tap(p, /Daily Lamp/, 2200);
  await tap(p, 'Back', 900);
  // Night Watch
  await tap(p, /Night Watch/, 1400);
  await tap(p, 'Begin the watch', 1200);
  const lamps = p.getByRole('button', { name: /^Row \d+, column \d+:/ });
  const n = await lamps.count();
  for (let i = 0; i < 5 && i < n; i++) { await lamps.nth((i * 7) % n).click(); await wait(p, 450); }
  await tap(p, 'Pause', 900);
  await tap(p, 'End the watch', 2000);
  await tap(p, 'Back to the harbour', 1000);
  // Lamp Shop: buy a style
  await tap(p, 'Lamp Shop', 1200);
  await p.getByRole('tab', { name: 'Lamps' }).click(); await wait(p, 900);
  await tap(p, /^Star Lamp/, 900);
  await tap(p, 'Trade', 1300);
  await tap(p, 'Back', 900);
  // Keeper's Log
  await tap(p, 'Keeper’s Log', 1400);
  await p.mouse.move(270, 600);
  for (let i = 0; i < 6; i++) { await p.mouse.wheel(0, 120); await wait(p, 120); }
  await wait(p, 700);
  for (let i = 0; i < 6; i++) { await p.mouse.wheel(0, -200); await wait(p, 60); }
  await wait(p, 400);
  await tap(p, 'Back', 900);
  // How to Play
  await tap(p, 'How to Play', 1100);
  for (let i = 0; i < 12; i++) { await p.mouse.wheel(0, 160); await wait(p, 130); }
  await wait(p, 800);
  for (let i = 0; i < 12; i++) { await p.mouse.wheel(0, -400); await wait(p, 40); }
  await wait(p, 400);
  await tap(p, 'Back', 900);
  // Settings
  await tap(p, 'Settings', 1500);
  await tap(p, 'Back', 1800);
  marks.B_end = (Date.now() - t0) / 1000;
  await ctx.close();
}
await browser.close();
fs.writeFileSync('marks.json', JSON.stringify(marks));
console.log(marks);
