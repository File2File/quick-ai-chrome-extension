// Interval Fasting — PWA logic. Mirrors the SwiftUI app's domain model.
'use strict';

const HOUR = 3600 * 1000; // ms

// ---- Protocols -------------------------------------------------------------
const PRESETS = [
  { name: '14:10', desc: 'Gentle start — 14h fast, 10h eating', hours: 14 },
  { name: '16:8',  desc: 'Most popular — 16h fast, 8h eating', hours: 16 },
  { name: '18:6',  desc: '18h fast, 6h eating window', hours: 18 },
  { name: '20:4',  desc: 'Warrior diet — 20h fast, 4h eating', hours: 20 },
  { name: 'OMAD',  desc: 'One meal a day — 23h fast', hours: 23 },
];

function customProtocol(hours) {
  const h = Math.min(Math.max(Math.round(hours), 1), 23);
  return { name: `${h}:${24 - h}`, desc: `Custom — ${h}h fast`, hours: h };
}

// ---- Fasting stages --------------------------------------------------------
const STAGES = [
  { title: 'Fed state', detail: 'Blood sugar rises as the last meal is digested.', startHour: 0 },
  { title: 'Blood sugar settles', detail: 'Insulin drops as your body finishes absorbing nutrients.', startHour: 4 },
  { title: 'Fat burning begins', detail: 'Glycogen stores deplete and fat becomes the main fuel.', startHour: 12 },
  { title: 'Ketosis', detail: 'The liver produces ketones for steady energy.', startHour: 16 },
  { title: 'Autophagy ramps up', detail: 'Cells recycle damaged components and repair.', startHour: 18 },
  { title: 'Deep autophagy', detail: 'Growth hormone rises and cellular cleanup peaks.', startHour: 24 },
];

function stageFor(hours) {
  let current = STAGES[0];
  let next = STAGES[1] || null;
  STAGES.forEach((s, i) => {
    if (hours >= s.startHour) {
      current = s;
      next = STAGES[i + 1] || null;
    }
  });
  return { current, next };
}

// ---- Formatting ------------------------------------------------------------
function pad(n) { return String(n).padStart(2, '0'); }

function clock(ms) {
  const t = Math.floor(Math.max(0, ms) / 1000);
  return `${pad(Math.floor(t / 3600))}:${pad(Math.floor((t % 3600) / 60))}:${pad(t % 60)}`;
}

function compact(ms) {
  const t = Math.floor(Math.max(0, ms) / 1000);
  const h = Math.floor(t / 3600);
  const m = Math.floor((t % 3600) / 60);
  return h > 0 ? `${h}h ${m}m` : `${m}m`;
}

function timeStr(date) {
  return new Date(date).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
}

function dateTimeStr(date) {
  return new Date(date).toLocaleString([], { month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit' });
}

// ---- Persistent store ------------------------------------------------------
const KEY = { active: 'fasting.active', history: 'fasting.history', proto: 'fasting.protocol' };

const store = {
  load(key, fallback) {
    try { const v = localStorage.getItem(key); return v ? JSON.parse(v) : fallback; }
    catch { return fallback; }
  },
  save(key, value) {
    if (value === null || value === undefined) localStorage.removeItem(key);
    else localStorage.setItem(key, JSON.stringify(value));
  },
};

let state = {
  proto: store.load(KEY.proto, PRESETS[1]),
  active: store.load(KEY.active, null), // { protocolName, goalDuration(ms), startDate(iso) }
  history: store.load(KEY.history, []),
};

// ---- Session helpers -------------------------------------------------------
function elapsed(session, now = Date.now()) {
  const end = session.endDate ? new Date(session.endDate).getTime() : now;
  return Math.max(0, end - new Date(session.startDate).getTime());
}
function progress(session, now = Date.now()) {
  return session.goalDuration > 0 ? Math.min(1, elapsed(session, now) / session.goalDuration) : 0;
}
function reachedGoal(session, now = Date.now()) {
  return elapsed(session, now) >= session.goalDuration;
}
function goalDate(session) {
  return new Date(new Date(session.startDate).getTime() + session.goalDuration);
}

// ---- Stats -----------------------------------------------------------------
function startOfDay(ms) { const d = new Date(ms); d.setHours(0, 0, 0, 0); return d.getTime(); }

function currentStreak() {
  const days = new Set(
    state.history.filter(reachedGoal).map(s => startOfDay(new Date(s.endDate || s.startDate).getTime()))
  );
  if (!days.size) return 0;
  let streak = 0;
  let day = startOfDay(Date.now());
  if (!days.has(day)) {
    day -= 24 * HOUR;
    if (!days.has(day)) return 0;
  }
  while (days.has(day)) { streak++; day -= 24 * HOUR; }
  return streak;
}

function totalCompleted() { return state.history.filter(reachedGoal).length; }
function longestFast() { return state.history.reduce((m, s) => Math.max(m, elapsed(s)), 0); }
function averageFast() {
  if (!state.history.length) return 0;
  return state.history.reduce((sum, s) => sum + elapsed(s), 0) / state.history.length;
}

// ---- Actions ---------------------------------------------------------------
function startFast(at = Date.now()) {
  if (state.active) return;
  state.active = {
    protocolName: state.proto.name,
    goalDuration: state.proto.hours * HOUR,
    startDate: new Date(at).toISOString(),
    endDate: null,
  };
  store.save(KEY.active, state.active);
  scheduleNotification();
}

function endFast(at = Date.now()) {
  if (!state.active) return;
  const end = Math.max(at, new Date(state.active.startDate).getTime());
  state.history.unshift({ ...state.active, endDate: new Date(end).toISOString() });
  state.active = null;
  store.save(KEY.active, null);
  store.save(KEY.history, state.history);
  clearNotification();
}

function adjustStart(at) {
  if (!state.active || at > Date.now()) return;
  state.active.startDate = new Date(at).toISOString();
  store.save(KEY.active, state.active);
  scheduleNotification();
}

function selectProtocol(p) {
  state.proto = p;
  store.save(KEY.proto, p);
  render();
}

// ---- Notifications (best effort on iOS) ------------------------------------
let notifyTimer = null;
function scheduleNotification() {
  clearNotification();
  if (!('Notification' in window) || Notification.permission !== 'granted' || !state.active) return;
  const ms = goalDate(state.active).getTime() - Date.now();
  if (ms <= 0) return;
  notifyTimer = setTimeout(() => {
    new Notification('Goal reached! 🎉', { body: `You've completed your ${state.active.protocolName} fast.`, icon: 'icons/icon-192.png' });
  }, ms);
}
function clearNotification() { if (notifyTimer) { clearTimeout(notifyTimer); notifyTimer = null; } }

// ---- Rendering -------------------------------------------------------------
const $ = id => document.getElementById(id);
const RING_CIRC = 2 * Math.PI * 96; // matches r=96 in the SVG

function renderTimer() {
  $('protocolName').textContent = state.proto.name;
  $('protocolDesc').textContent = state.proto.desc;
  $('protocolChevron').classList.toggle('hidden', !!state.active);

  const ring = $('ringProgress');
  const sub = $('ringSub');

  if (state.active) {
    const e = elapsed(state.active);
    const p = progress(state.active);
    const done = reachedGoal(state.active);
    const remaining = state.active.goalDuration - e;

    $('ringLabel').textContent = 'Elapsed';
    $('ringTime').textContent = clock(e);
    ring.style.strokeDashoffset = RING_CIRC * (1 - p);
    ring.classList.toggle('done', done);
    sub.textContent = done ? 'Goal reached 🎉' : `${compact(remaining)} to goal`;
    sub.classList.toggle('done', done);

    $('windowSummary').classList.remove('hidden');
    $('startTime').textContent = timeStr(state.active.startDate);
    $('goalTime').textContent = timeStr(goalDate(state.active));

    const { current, next } = stageFor(e / HOUR);
    $('stageCard').classList.remove('hidden');
    $('stageTitle').textContent = current.title;
    $('stageDetail').textContent = current.detail;
    $('stageNext').textContent = next
      ? `Next: ${next.title} in ${compact(Math.max(0, next.startHour * HOUR - e))}` : '';

    const btn = $('actionBtn');
    btn.textContent = 'End Fast';
    btn.classList.add('danger');
  } else {
    $('ringLabel').textContent = 'Ready to fast';
    $('ringTime').textContent = '00:00:00';
    ring.style.strokeDashoffset = RING_CIRC;
    ring.classList.remove('done');
    sub.textContent = '';
    $('windowSummary').classList.add('hidden');
    $('stageCard').classList.add('hidden');
    const btn = $('actionBtn');
    btn.textContent = 'Start Fast';
    btn.classList.remove('danger');
  }
}

function renderHistory() {
  const list = $('historyList');
  list.innerHTML = '';
  $('historyEmpty').classList.toggle('hidden', state.history.length > 0);
  $('clearHistoryBtn').classList.toggle('hidden', state.history.length === 0);

  state.history.forEach((s, i) => {
    const done = reachedGoal(s);
    const row = document.createElement('div');
    row.className = 'hist-row';
    row.innerHTML = `
      <div class="hist-seal">${done ? '✅' : '⭕️'}</div>
      <div class="hist-main">
        <div class="hist-dur">${compact(elapsed(s))}</div>
        <div class="hist-meta">${s.protocolName} • ${dateTimeStr(s.startDate)}</div>
      </div>
      <div class="hist-pct" style="color:${done ? 'var(--green)' : 'var(--orange)'}">${Math.round(progress(s) * 100)}%</div>
      <button class="hist-del" data-i="${i}" type="button">✕</button>`;
    list.appendChild(row);
  });
  list.querySelectorAll('.hist-del').forEach(b => b.addEventListener('click', () => {
    state.history.splice(Number(b.dataset.i), 1);
    store.save(KEY.history, state.history);
    render();
  }));
}

function renderStats() {
  const streak = currentStreak();
  $('statStreak').textContent = streak;
  $('statCompleted').textContent = totalCompleted();
  $('statLongest').textContent = compact(longestFast());
  $('statAverage').textContent = compact(averageFast());
}

function render() { renderTimer(); renderHistory(); renderStats(); }

// ---- Wiring ----------------------------------------------------------------
function switchTab(name) {
  ['timer', 'history', 'stats'].forEach(t => $(`tab-${t}`).classList.toggle('hidden', t !== name));
  document.querySelectorAll('.tabbtn').forEach(b => b.classList.toggle('active', b.dataset.tab === name));
}

function openSheet(id) { $(id).classList.remove('hidden'); }
function closeSheet(id) { $(id).classList.add('hidden'); }

function buildProtocolList() {
  const list = $('protocolList');
  list.innerHTML = '';
  PRESETS.forEach(p => {
    const el = document.createElement('div');
    el.className = 'proto-item';
    el.innerHTML = `<div><div class="pn">${p.name}</div><div class="pd">${p.desc}</div></div>
      ${p.name === state.proto.name ? '<div class="proto-check">✓</div>' : ''}`;
    el.addEventListener('click', () => { selectProtocol(p); closeSheet('protocolSheet'); });
    list.appendChild(el);
  });
}

function init() {
  // Tabs
  document.querySelectorAll('.tabbtn').forEach(b =>
    b.addEventListener('click', () => switchTab(b.dataset.tab)));

  // Start / end fast
  $('actionBtn').addEventListener('click', async () => {
    if (state.active) {
      endFast();
    } else {
      if ('Notification' in window && Notification.permission === 'default') {
        try { await Notification.requestPermission(); } catch {}
      }
      startFast();
    }
    render();
  });

  // Protocol picker
  $('protocolBanner').addEventListener('click', () => {
    if (state.active) return;
    buildProtocolList();
    openSheet('protocolSheet');
  });
  $('closeProtocol').addEventListener('click', () => closeSheet('protocolSheet'));
  $('customSlider').addEventListener('input', e => {
    const h = Number(e.target.value);
    $('customLabel').textContent = `${h}h`;
    $('customApply').textContent = `Use ${h}:${24 - h}`;
  });
  $('customApply').addEventListener('click', () => {
    selectProtocol(customProtocol(Number($('customSlider').value)));
    closeSheet('protocolSheet');
  });

  // Edit start time
  $('editStartBtn').addEventListener('click', () => {
    if (!state.active) return;
    const d = new Date(state.active.startDate);
    d.setMinutes(d.getMinutes() - d.getTimezoneOffset());
    $('editStartInput').value = d.toISOString().slice(0, 16);
    openSheet('editSheet');
  });
  $('closeEdit').addEventListener('click', () => closeSheet('editSheet'));
  $('saveStart').addEventListener('click', () => {
    const val = $('editStartInput').value;
    if (val) { adjustStart(new Date(val).getTime()); render(); }
    closeSheet('editSheet');
  });

  // History
  $('clearHistoryBtn').addEventListener('click', () => {
    if (confirm('Clear all history?')) {
      state.history = [];
      store.save(KEY.history, state.history);
      render();
    }
  });

  // Backdrop tap closes sheets
  ['protocolSheet', 'editSheet'].forEach(id =>
    $(id).addEventListener('click', e => { if (e.target.id === id) closeSheet(id); }));

  render();
  if (state.active) scheduleNotification();
  setInterval(() => { if (state.active) renderTimer(); }, 1000);

  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.register('service-worker.js').catch(() => {});
  }
}

document.addEventListener('DOMContentLoaded', init);
