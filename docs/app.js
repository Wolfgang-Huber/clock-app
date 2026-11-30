/* Meridian clock. Geometry matches the iOS dial. No dependencies. */
const PALETTES = [
  { id: "white", name: "White", dial: "F4F4F2", edge: "E4E4E1", case: "E6E3DC", marker: "2B2B2B", hand: "2B2B2B", second: "2A2A2A", text: "2B2B2B", accent: "111111" },
  { id: "porcelain", name: "Porcelain", dial: "F4EFE6", edge: "E3D8C6", case: "D5C6B0", marker: "2C2824", hand: "1E3348", second: "A33B32", text: "3A342C", accent: "A07D45" },
  { id: "ivory", name: "Ivory", dial: "F7F5EE", edge: "E6E1D4", case: "D9D3C4", marker: "1C1C1C", hand: "222222", second: "8E2F2F", text: "2A2A2A", accent: "8E8A82" },
  { id: "arctic", name: "Arctic", dial: "F3F6F8", edge: "D5E0E6", case: "C3D0D8", marker: "1A2830", hand: "1A2830", second: "C2453A", text: "24343C", accent: "6E8C9A" },
  { id: "glacier", name: "Glacier", dial: "D7E6F0", edge: "B9D0E0", case: "9BB6C8", marker: "143044", hand: "102838", second: "B23A32", text: "143044", accent: "F4FAFD" },
  { id: "sage", name: "Sage", dial: "CDD6C6", edge: "B3C0AC", case: "96A690", marker: "1E2A20", hand: "1A241C", second: "8C3A2F", text: "1E2A20", accent: "EEF3EA" },
  { id: "pistachio", name: "Pistachio", dial: "E3EDD6", edge: "C9D8B6", case: "AFC498", marker: "243024", hand: "2C3828", second: "A14A38", text: "243024", accent: "6E7F62" },
  { id: "sand", name: "Sand", dial: "E8D5B6", edge: "D4BC96", case: "C2A67C", marker: "3A2A1C", hand: "3A2A1C", second: "8E342C", text: "3A2A1C", accent: "F6E8D0" },
  { id: "amber", name: "Amber", dial: "E8C27A", edge: "D4A85A", case: "C49240", marker: "2E1E10", hand: "2A1810", second: "6E221C", text: "2E1E10", accent: "F8E7C2" },
  { id: "blush", name: "Blush", dial: "F1DCD6", edge: "E4C4BC", case: "D4AAA2", marker: "4A2428", hand: "5A3034", second: "8E2430", text: "4A2428", accent: "F8ECE8" },
  { id: "lavender", name: "Lavender", dial: "DAD6EA", edge: "C6C0DA", case: "B0A8C6", marker: "2A2440", hand: "2A2440", second: "9E2E4A", text: "2A2440", accent: "F2EEF8" },
  { id: "graphite", name: "Graphite", dial: "4A5158", edge: "3A4046", case: "2A3034", marker: "E8EAEC", hand: "F4F6F7", second: "FFB4A8", text: "E4E6E8", accent: "C8CED4" },
  { id: "slate", name: "Slate", dial: "3C4A58", edge: "31404C", case: "24323C", marker: "E6EEF4", hand: "F7FBFD", second: "F3C4B8", text: "E0E8EE", accent: "9BB0C0" },
  { id: "ink", name: "Ink", dial: "14161A", edge: "0C0E12", case: "07080A", marker: "E8E6E1", hand: "F4F1EA", second: "D06050", text: "D8D4CC", accent: "A89060" },
  { id: "navy", name: "Navy", dial: "1B2A44", edge: "121E33", case: "0C1626", marker: "F0E6D2", hand: "F7F1E4", second: "E0A15A", text: "F0E6D2", accent: "C6A15A" },
  { id: "midnight", name: "Midnight", dial: "14182B", edge: "0E1220", case: "080A14", marker: "D6E4F6", hand: "EEF4FC", second: "8FD0FF", text: "D6E4F6", accent: "7E93B0" },
  { id: "espresso", name: "Espresso", dial: "3A2A22", edge: "2C1F19", case: "1E1511", marker: "F3E6D4", hand: "F8F0E4", second: "E08558", text: "F3E6D4", accent: "C4A072" },
  { id: "crimson", name: "Crimson", dial: "6E2430", edge: "561C26", case: "3C121A", marker: "F8E8DC", hand: "FBF4EC", second: "F0C27A", text: "F8E8DC", accent: "E7C27A" },
  { id: "olive", name: "Olive", dial: "4A5332", edge: "3A4226", case: "2A311C", marker: "F0EAD6", hand: "F7F3E6", second: "F6C7A4", text: "F0EAD6", accent: "C6B48A" }
].map(hexPalette);

const LUMES = [
  { id: "c3", name: "C3 Green", core: hex("E9FFD8"), glow: hex("6DFF4A") },
  { id: "bgw9", name: "BGW9", core: hex("E4FFF6"), glow: hex("5CFFD0") },
  { id: "ice", name: "Ice", core: hex("F5FBFF"), glow: hex("C5E6FF") },
  { id: "vintage", name: "Vintage", core: hex("F4E6C2"), glow: hex("E0C888") },
  { id: "amber", name: "Amber", core: hex("FFE8C0"), glow: hex("FFC15A") },
  { id: "pumpkin", name: "Pumpkin", core: hex("FFE0CC"), glow: hex("FF8A3C") },
  { id: "cyan", name: "Cyan", core: hex("E4FAFF"), glow: hex("5CE4FF") },
  { id: "azure", name: "Azure", core: hex("E6EEFF"), glow: hex("7AA6FF") },
  { id: "violet", name: "Violet", core: hex("F2E8FF"), glow: hex("C9A6FF") },
  { id: "magenta", name: "Magenta", core: hex("FFE4F4"), glow: hex("FF7AD4") },
  { id: "candle", name: "Candle", core: hex("FFF6D2"), glow: hex("FFE56A") },
  { id: "teal", name: "Teal", core: hex("E2FFF8"), glow: hex("3EE6C8") },
  { id: "ruby", name: "Ruby", core: hex("FFE4E6"), glow: hex("FF5C6C") },
  { id: "champagne", name: "Champagne", core: hex("FBF4E4"), glow: hex("F0D9A8") }
];

const ROMANS = ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"];

// Cormorant Garamond Bold. Cap 0.24 keeps the outer edge at 0.917. Scale 0.78
// and tracking -0.13em make the stem gap about equal to the stem. Short gaps
// between serifs are filled so each run has one top bar and one bottom bar.
const CLARK = {
  markCenter: 0.962,
  minuteMark: 0.016,
  hourMark: 0.024,
  numeralCap: 0.24,
  numeralCenter: 0.797,
  numeralScale: 0.78,
  numeralTracking: -0.13,
  serifBar: 0.045,
  serifBridge: 0.30,
  capRatio: 0.625,
  hourLength: 0.58,
  minuteLength: 0.80,
  handWidth: 0.086,
  handTail: 0.20,
  nutRadius: 0.024
};

// Fractions of cap height. Both stems and diagonals are bold; serifs are short flat slabs.
const TOWER = {
  stem: 0.19,
  serif: 0.28,
  serifThick: 0.05,
  bracket: 0.02,
  vHalf: 0.26,
  vThick: 0.16,
  vSerif: 0.028,
  xHalf: 0.27,
  xThick: 0.15,
  xSerif: 0.06,
  gap: 0.022
};

const NUMERAL_PARTS = [
  ["X", "I", "I"],
  ["I"],
  ["I", "I"],
  ["I", "I", "I"],
  ["I", "I", "I", "I"],
  ["V"],
  ["V", "I"],
  ["V", "I", "I"],
  ["V", "I", "I", "I"],
  ["I", "X"],
  ["X"],
  ["X", "I"]
];

const DEFAULTS = {
  paletteID: "white",
  lumeID: "c3",
  styleID: "clark",
  showSeconds: false,
  appearance: "system",
  nightStart: "22:00",
  nightEnd: "06:30",
  movement: "mechanical",
  tickSound: false,
  dual: false,
  dualCityID: "london",
  onlyLandscape: false,
  shuffle: false,
  burnIn: true,
  latitude: null,
  longitude: null,
  placeName: null
};

const STORAGE_KEY = "clock.settings.v1";
const stage = document.getElementById("stage");
const clocks = document.getElementById("clocks");
const hint = document.getElementById("hint");
const sheet = document.getElementById("sheet");
const theme = document.querySelector('meta[name="theme-color"]');

let settings = loadSettings();
let roll = settings.shuffle ? rollShuffle() : null;
let audioCtx = null;
let lastBeat = null;
let wakeLock = null;
let layoutKey = "";

function hex(value) {
  const n = parseInt(value, 16);
  return { r: ((n >> 16) & 255) / 255, g: ((n >> 8) & 255) / 255, b: (n & 255) / 255 };
}

function hexPalette(item) {
  const out = { id: item.id, name: item.name };
  for (const key of ["dial", "edge", "case", "marker", "hand", "second", "text", "accent"]) out[key] = hex(item[key]);
  return out;
}

function rgb(color, alpha = 1) {
  const r = Math.round(color.r * 255);
  const g = Math.round(color.g * 255);
  const b = Math.round(color.b * 255);
  return alpha === 1 ? `rgb(${r} ${g} ${b})` : `rgb(${r} ${g} ${b} / ${alpha})`;
}

function mix(a, b, t) {
  const amount = Math.min(1, Math.max(0, t));
  return {
    r: a.r + (b.r - a.r) * amount,
    g: a.g + (b.g - a.g) * amount,
    b: a.b + (b.b - a.b) * amount
  };
}

function luminance(color) {
  const channel = (value) => (value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4);
  return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b);
}

function nightSurfaces(palette) {
  const black = hex("050505");
  const amount = luminance(palette.dial) > 0.45 ? 0.9 : luminance(palette.dial) > 0.12 ? 0.72 : 0.42;
  return {
    dial: mix(palette.dial, black, amount),
    edge: mix(palette.edge, black, Math.min(0.96, amount + 0.03)),
    case: mix(palette.case, black, Math.min(0.96, amount + 0.06))
  };
}

function findPalette(id) {
  return PALETTES.find((item) => item.id === id) || PALETTES[0];
}

function findLume(id) {
  return LUMES.find((item) => item.id === id) || LUMES[0];
}

function findCity(id) {
  return CITIES.find((city) => city.id === id) || CITIES.find((city) => city.id === "london") || CITIES[0];
}

function loadSettings() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY) || "null");
    const next = { ...DEFAULTS, ...(saved || {}) };
    if (!PALETTES.some((item) => item.id === next.paletteID)) next.paletteID = DEFAULTS.paletteID;
    if (!LUMES.some((item) => item.id === next.lumeID)) next.lumeID = DEFAULTS.lumeID;
    if (next.styleID !== "clark" && next.styleID !== "meridian") next.styleID = "clark";
    if (typeof next.showSeconds !== "boolean") next.showSeconds = false;
    if (!CITIES.some((city) => city.id === next.dualCityID)) next.dualCityID = DEFAULTS.dualCityID;
    return next;
  } catch {
    return { ...DEFAULTS };
  }
}

function saveSettings() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(settings));
}

function rollShuffle() {
  const palette = PALETTES[Math.floor(Math.random() * PALETTES.length)];
  const lume = LUMES[Math.floor(Math.random() * LUMES.length)];
  return { paletteID: palette.id, lumeID: lume.id };
}

function activePalette() {
  return findPalette(roll ? roll.paletteID : settings.paletteID);
}

function activeLume() {
  return findLume(roll ? roll.lumeID : settings.lumeID);
}

function prefersDark() {
  return window.matchMedia("(prefers-color-scheme: dark)").matches;
}

function prefersReducedMotion() {
  return window.matchMedia("(prefers-reduced-motion: reduce)").matches;
}

function movement() {
  return prefersReducedMotion() ? "quartz" : settings.movement;
}

function zonedParts(date, timeZone) {
  const fmt = new Intl.DateTimeFormat("en-US", {
    timeZone,
    hourCycle: "h23",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit"
  });
  const parts = Object.fromEntries(fmt.formatToParts(date).map((part) => [part.type, part.value]));
  let hour = Number(parts.hour);
  if (hour === 24) hour = 0;
  return {
    year: Number(parts.year),
    month: Number(parts.month),
    day: Number(parts.day),
    hour,
    minute: Number(parts.minute),
    second: Number(parts.second)
  };
}

function angles(date, timeZone, move) {
  const parts = zonedParts(date, timeZone);
  const fraction = date.getMilliseconds() / 1000;
  let preciseSecond = parts.second;
  if (move === "glide") preciseSecond += fraction;
  if (move === "mechanical") preciseSecond = Math.floor((parts.second + fraction) * 8) / 8;
  const preciseMinute = parts.minute + preciseSecond / 60;
  const preciseHour = (parts.hour % 12) + preciseMinute / 60;
  return {
    hour: (preciseHour / 12) * 360,
    minute: (preciseMinute / 60) * 360,
    second: (preciseSecond / 60) * 360,
    day: parts.day
  };
}

function beatIndex(date, move) {
  const t = date.getTime() / 1000;
  if (move === "mechanical") return Math.floor(t * 8);
  if (move === "quartz") return Math.floor(t);
  return 0;
}

function wrap360(value) {
  const wrapped = value % 360;
  return wrapped < 0 ? wrapped + 360 : wrapped;
}

function julianDay(year, month, day) {
  let y = year;
  let m = month;
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  const a = Math.floor(y / 100);
  const b = 2 - a + Math.floor(a / 4);
  return Math.floor(365.25 * (y + 4716)) + Math.floor(30.6001 * (m + 1)) + day + b - 1524.5;
}

function sunlight(year, month, day, latitude, longitude) {
  const jdate = julianDay(year, month, day);
  const n = Math.ceil(jdate - 2451545.0 + 0.0008);
  const jStar = n - longitude / 360;
  const mDeg = wrap360(357.5291 + 0.98560028 * jStar);
  const m = (mDeg * Math.PI) / 180;
  const c = 1.9148 * Math.sin(m) + 0.02 * Math.sin(2 * m) + 0.0003 * Math.sin(3 * m);
  const lamDeg = wrap360(mDeg + c + 180 + 102.9372);
  const lam = (lamDeg * Math.PI) / 180;
  const jTransit = 2451545.0 + jStar + 0.0053 * Math.sin(m) - 0.0069 * Math.sin(2 * lam);
  const declination = Math.asin(Math.sin(lam) * Math.sin((23.4397 * Math.PI) / 180));
  const lat = (latitude * Math.PI) / 180;
  const denominator = Math.cos(lat) * Math.cos(declination);
  if (Math.abs(denominator) < 1e-7) return { kind: "down" };
  const cosHour = (Math.sin((-0.833 * Math.PI) / 180) - Math.sin(lat) * Math.sin(declination)) / denominator;
  if (cosHour < -1) return { kind: "up" };
  if (cosHour > 1) return { kind: "down" };
  const hourAngle = (Math.acos(cosHour) * 180) / Math.PI;
  const toDate = (jd) => new Date((jd - 2440587.5) * 86400000);
  return { kind: "rises", sunrise: toDate(jTransit - hourAngle / 360), sunset: toDate(jTransit + hourAngle / 360) };
}

function minutesOf(value) {
  const [hour, minute] = value.split(":").map(Number);
  return (hour || 0) * 60 + (minute || 0);
}

function inSchedule(date) {
  const parts = zonedParts(date, Intl.DateTimeFormat().resolvedOptions().timeZone);
  const minute = parts.hour * 60 + parts.minute;
  const start = minutesOf(settings.nightStart);
  const end = minutesOf(settings.nightEnd);
  if (start === end) return false;
  if (start < end) return minute >= start && minute < end;
  return minute >= start || minute < end;
}

function isNight(date) {
  if (settings.appearance === "schedule") return inSchedule(date);
  if (settings.appearance === "solar" && settings.latitude != null && settings.longitude != null) {
    const parts = zonedParts(date, Intl.DateTimeFormat().resolvedOptions().timeZone);
    const sun = sunlight(parts.year, parts.month, parts.day, settings.latitude, settings.longitude);
    if (sun.kind === "up") return false;
    if (sun.kind === "down") return true;
    return date < sun.sunrise || date >= sun.sunset;
  }
  return prefersDark();
}

function inkFor(palette, lume, night) {
  if (!night) {
    return { ...palette, glow: null, minor: 0.55 };
  }
  const surfaces = nightSurfaces(palette);
  return {
    dial: surfaces.dial,
    edge: surfaces.edge,
    case: surfaces.case,
    marker: lume.core,
    hand: lume.core,
    second: lume.core,
    text: lume.core,
    accent: mix(lume.glow, hex("000000"), 0.72),
    glow: lume.glow,
    minor: 0.62
  };
}

function screenCase(palette, night) {
  return night ? nightSurfaces(palette).case : palette.case;
}

function detailFor(diameter) {
  if (diameter >= 220) return "full";
  if (diameter >= 96) return "compact";
  return "minimal";
}

function drawDial(canvas, date, timeZone, palette, lume, night, move, styleID, showSeconds) {
  if (styleID === "meridian") {
    drawMeridian(canvas, date, timeZone, palette, lume, night, move, showSeconds);
  } else {
    drawClark(canvas, date, timeZone, palette, lume, night, move, showSeconds);
  }
}

function drawClark(canvas, date, timeZone, palette, lume, night, move, showSeconds) {
  const css = prepareCanvas(canvas);
  if (!css) return;
  const ctx = canvas.getContext("2d");
  const dpr = Math.min(window.devicePixelRatio || 1, 3);
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  const radius = css * 0.5 * 0.975;
  const center = css / 2;
  const ink = inkFor(palette, lume, night);
  const hand = angles(date, timeZone, move);

  ctx.clearRect(0, 0, css, css);
  ctx.fillStyle = rgb(ink.dial);
  ctx.beginPath();
  ctx.arc(center, center, radius, 0, Math.PI * 2);
  ctx.fill();

  const dotColor = ink.marker;
  if (ink.glow) {
    ctx.save();
    ctx.shadowColor = rgb(ink.glow);
    ctx.shadowBlur = radius * 0.045;
    clarkDots(ctx, center, radius, dotColor);
    clarkNumerals(ctx, center, radius, dotColor);
    ctx.restore();
  }
  clarkDots(ctx, center, radius, dotColor);
  clarkNumerals(ctx, center, radius, dotColor);

  const shadow = { x: radius * 0.016, y: radius * 0.026, blur: radius * 0.02, alpha: night ? 0 : 0.22 };
  // Hour first, then the minute hand on top of it, then the center nut.
  lanceHand(ctx, center, radius, hand.hour, CLARK.hourLength, CLARK.handWidth, CLARK.handTail, ink.hand, ink.glow, shadow);
  lanceHand(ctx, center, radius, hand.minute, CLARK.minuteLength, CLARK.handWidth, CLARK.handTail, ink.hand, ink.glow, shadow);
  if (showSeconds) {
    clarkSecond(ctx, center, radius, hand.second, ink.second, ink.glow);
  }
  clarkNut(ctx, center, radius);
}

function clarkDots(ctx, center, radius, color) {
  ctx.fillStyle = rgb(color);
  for (let index = 0; index < 60; index += 1) {
    const major = index % 5 === 0;
    const angle = (index * 6 * Math.PI) / 180;
    const dist = radius * CLARK.markCenter;
    const side = radius * (major ? CLARK.hourMark : CLARK.minuteMark);
    ctx.save();
    ctx.translate(center, center);
    ctx.rotate(angle);
    ctx.translate(0, -dist);
    ctx.beginPath();
    if (major) {
      ctx.moveTo(0, -side / 2);
      ctx.lineTo(side / 2, 0);
      ctx.lineTo(0, side / 2);
      ctx.lineTo(-side / 2, 0);
      ctx.closePath();
    } else {
      ctx.rect(-side / 2, -side / 2, side, side);
    }
    ctx.fill();
    ctx.restore();
  }
}

function towerGlyph(kind) {
  if (kind === "I") return towerI();
  if (kind === "V") return towerV();
  return towerX();
}

function towerI() {
  const s = TOWER.stem / 2;
  const w = TOWER.serif / 2;
  const t = TOWER.serifThick;
  const b = TOWER.bracket;
  return [
    [-w, 0], [w, 0], [w, t],
    [s, t + b], [s, 1 - (t + b)],
    [w, 1 - t], [w, 1],
    [-w, 1], [-w, 1 - t],
    [-s, 1 - (t + b)], [-s, t + b],
    [-w, t]
  ];
}

function towerOffset(x0, y0, x1, y1, thick) {
  const dx = x1 - x0;
  const dy = y1 - y0;
  const len = Math.hypot(dx, dy) || 1;
  const px = (-dy / len) * (thick / 2);
  const py = (dx / len) * (thick / 2);
  return {
    a: [x0 + px, y0 + py],
    b: [x1 + px, y1 + py],
    c: [x1 - px, y1 - py],
    d: [x0 - px, y0 - py]
  };
}

function towerV() {
  const top = TOWER.vHalf;
  const yTop = 1 - TOWER.serifThick;
  const yBot = 0.02;
  const left = towerOffset(-top, yTop, 0, yBot, TOWER.vThick);
  const right = towerOffset(top, yTop, 0, yBot, TOWER.vThick);
  const serif = TOWER.vSerif;
  // a is the up-right side of each arm, d is the down-left side.
  // Left arm: d outer, a inner. Right arm: a outer, d inner.
  return [
    [left.d[0] - serif, 1],
    [left.d[0] - serif, yTop],
    left.d,
    [0, yBot - TOWER.vThick * 0.15],
    right.a,
    [right.a[0] + serif, yTop],
    [right.a[0] + serif, 1],
    [right.d[0], 1],
    right.d,
    right.c,
    left.b,
    left.a,
    [left.a[0], 1]
  ];
}

function towerBar(x0, y0, x1, y1, thick) {
  const quad = towerOffset(x0, y0, x1, y1, thick);
  return [quad.a, quad.b, quad.c, quad.d];
}

function towerX() {
  const top = TOWER.xHalf;
  const thick = TOWER.xThick;
  const s = TOWER.xSerif;
  const t = TOWER.serifThick;
  const fall = towerBar(-top, 1 - t, top, t, thick);
  const rise = towerBar(-top, t, top, 1 - t, thick);
  const cap = (x, y, dir) => {
    const half = s / 2;
    return [
      [x - half, y],
      [x + half, y],
      [x + half, y + dir * t],
      [x - half, y + dir * t]
    ];
  };
  return [
    null,
    fall,
    rise,
    cap(-top, 1, -1),
    cap(top, 0, 1),
    cap(-top, 0, 1),
    cap(top, 1, -1)
  ];
}

function towerBounds(kind) {
  const glyph = towerGlyph(kind);
  const rings = kind === "X" ? glyph.slice(1) : [glyph];
  let left = Infinity;
  let right = -Infinity;
  rings.forEach((ring) => {
    ring.forEach(([x]) => {
      left = Math.min(left, x);
      right = Math.max(right, x);
    });
  });
  return { left, right };
}

function towerLayout(parts) {
  let cursor = 0;
  const placed = parts.map((kind) => {
    const bounds = towerBounds(kind);
    const shift = cursor - bounds.left;
    cursor += bounds.right - bounds.left + TOWER.gap;
    return { kind, shift };
  });
  const width = cursor - TOWER.gap;
  return placed.map((item) => ({ kind: item.kind, shift: item.shift - width / 2, width }));
}

function towerFill(ctx, ring) {
  ctx.beginPath();
  ring.forEach(([x, y], index) => {
    if (index === 0) ctx.moveTo(x, -y);
    else ctx.lineTo(x, -y);
  });
  ctx.closePath();
  ctx.fill();
}

const clarkPlateCache = new Map();

function clarkPlate(label, capPx, color) {
  const key = `${label}:${capPx}:${color}`;
  const cached = clarkPlateCache.get(key);
  if (cached) return cached;
  const size = capPx / CLARK.capRatio;
  const measure = document.createElement("canvas").getContext("2d");
  measure.font = `700 ${size}px "Cormorant Garamond", "CormorantGaramond-Bold", serif`;
  const advances = [...label].map((ch) => measure.measureText(ch).width);
  const track = CLARK.numeralTracking * size;
  const pad = size * 0.2;
  const src = document.createElement("canvas");
  src.width = Math.ceil(advances.reduce((sum, w) => sum + w, 0) + track * Math.max(0, label.length - 1) + pad * 2);
  src.height = Math.ceil(size * 1.55);
  const pen = src.getContext("2d");
  pen.font = measure.font;
  pen.fillStyle = "#000";
  pen.textBaseline = "alphabetic";
  let cursor = pad;
  const origin = size * 1.12;
  [...label].forEach((ch, index) => {
    pen.fillText(ch, cursor, origin);
    cursor += advances[index] + track;
  });
  const scaled = document.createElement("canvas");
  scaled.width = Math.max(1, Math.round(src.width * CLARK.numeralScale));
  scaled.height = src.height;
  const sg = scaled.getContext("2d");
  sg.imageSmoothingEnabled = true;
  sg.drawImage(src, 0, 0, scaled.width, scaled.height);
  const width = scaled.width;
  const height = scaled.height;
  const pixels = sg.getImageData(0, 0, width, height);
  const data = pixels.data;
  const inkAt = (x, y) => data[(y * width + x) * 4 + 3] > 90;
  let top = height;
  let bottom = 0;
  let left = width;
  let right = 0;
  for (let y = 0; y < height; y += 1) {
    for (let x = 0; x < width; x += 1) {
      if (!inkAt(x, y)) continue;
      top = Math.min(top, y);
      bottom = Math.max(bottom, y);
      left = Math.min(left, x);
      right = Math.max(right, x);
    }
  }
  if (bottom <= top) {
    clarkPlateCache.set(key, scaled);
    return scaled;
  }
  const capSpan = bottom - top + 1;
  const bar = Math.max(2, Math.round(capSpan * CLARK.serifBar));
  const limit = capSpan * CLARK.serifBridge;
  const bridge = (y0, y1) => {
    const column = new Uint8Array(width);
    for (let x = 0; x < width; x += 1) {
      for (let y = y0; y < y1; y += 1) {
        if (inkAt(x, y)) {
          column[x] = 1;
          break;
        }
      }
    }
    const runs = [];
    let start = -1;
    for (let x = 0; x < width; x += 1) {
      if (column[x] && start < 0) start = x;
      if (!column[x] && start >= 0) {
        runs.push([start, x - 1]);
        start = -1;
      }
    }
    if (start >= 0) runs.push([start, width - 1]);
    const solid = runs.filter((run) => run[1] - run[0] > 1);
    for (let index = 0; index < solid.length - 1; index += 1) {
      const gap = solid[index + 1][0] - solid[index][1] - 1;
      if (gap <= 0 || gap >= limit) continue;
      for (let y = y0; y < y1; y += 1) {
        for (let x = solid[index][1] + 1; x < solid[index + 1][0]; x += 1) {
          const offset = (y * width + x) * 4;
          data[offset] = 0;
          data[offset + 1] = 0;
          data[offset + 2] = 0;
          data[offset + 3] = 255;
        }
      }
    }
  };
  bridge(top, Math.min(height, top + bar));
  bridge(Math.max(0, bottom - bar + 1), bottom + 1);
  sg.putImageData(pixels, 0, 0);

  const rOuter = CLARK.numeralCenter + CLARK.numeralCap / 2;
  const rInner = CLARK.numeralCenter - CLARK.numeralCap / 2;
  const rMid = CLARK.numeralCenter;
  const inkWidth = Math.max(1, right - left + 1);
  const wide = Math.ceil(inkWidth * (rOuter / rMid)) + 4;
  const warped = document.createElement("canvas");
  warped.width = wide;
  warped.height = capSpan;
  const wg = warped.getContext("2d");
  for (let y = top; y <= bottom; y += 1) {
    const t = (y - top) / Math.max(1, capSpan - 1);
    const radiusAt = rOuter + (rInner - rOuter) * t;
    const rowScale = radiusAt / rMid;
    const rowWidth = Math.max(1, Math.round(inkWidth * rowScale));
    const ox = Math.round((wide - rowWidth) / 2);
    wg.drawImage(scaled, left, y, inkWidth, 1, ox, y - top, rowWidth, 1);
  }
  const tinted = document.createElement("canvas");
  tinted.width = warped.width;
  tinted.height = warped.height;
  const tg = tinted.getContext("2d");
  tg.drawImage(warped, 0, 0);
  tg.globalCompositeOperation = "source-in";
  tg.fillStyle = color;
  tg.fillRect(0, 0, tinted.width, tinted.height);
  clarkPlateCache.set(key, tinted);
  return tinted;
}

function clarkNumerals(ctx, center, radius, color) {
  const cap = radius * CLARK.numeralCap;
  const baseline = radius * (CLARK.numeralCenter - CLARK.numeralCap / 2);
  const capPx = Math.max(48, Math.round(cap));
  const fill = rgb(color);
  for (let hour = 0; hour < 12; hour += 1) {
    const plate = clarkPlate(ROMANS[hour], capPx, fill);
    const height = cap;
    const width = plate.width * (height / plate.height);
    ctx.save();
    ctx.translate(center, center);
    ctx.rotate((hour * 30 * Math.PI) / 180);
    ctx.translate(0, -baseline);
    ctx.drawImage(plate, -width / 2, -height, width, height);
    ctx.restore();
  }
}

function clarkRectCorners(rc, halfW, halfH, degrees) {
  const theta = (degrees * Math.PI) / 180;
  const ox = Math.sin(theta);
  const oy = -Math.cos(theta);
  const tx = Math.cos(theta);
  const ty = Math.sin(theta);
  const cx = rc * ox;
  const cy = rc * oy;
  return [
    [-halfW, -halfH],
    [halfW, -halfH],
    [halfW, halfH],
    [-halfW, halfH]
  ].map(([sx, sy]) => [cx + sx * tx + sy * ox, cy + sx * ty + sy * oy]);
}

function clarkPolygonsIntersect(a, b) {
  const axes = [...clarkEdgeAxes(a), ...clarkEdgeAxes(b)];
  return axes.every((axis) => {
    const [a1, a2] = clarkProject(a, axis);
    const [b1, b2] = clarkProject(b, axis);
    return a2 > b1 && b2 > a1;
  });
}

function clarkEdgeAxes(points) {
  const axes = [];
  for (let index = 0; index < points.length; index += 1) {
    const [x1, y1] = points[index];
    const [x2, y2] = points[(index + 1) % points.length];
    const dx = x2 - x1;
    const dy = y2 - y1;
    const length = Math.hypot(dx, dy) || 1;
    axes.push([-dy / length, dx / length]);
  }
  return axes;
}

function clarkProject(points, axis) {
  let min = Infinity;
  let max = -Infinity;
  for (const [x, y] of points) {
    const value = x * axis[0] + y * axis[1];
    min = Math.min(min, value);
    max = Math.max(max, value);
  }
  return [min, max];
}

function clarkGeometryReport(radius = 1000) {
  const cap = radius * CLARK.numeralCap;
  const markInner = radius * (CLARK.markCenter - CLARK.hourMark / 2);
  const capPx = Math.max(48, Math.round(cap));
  const boxes = ROMANS.map((label, hour) => {
    const plate = clarkPlate(label, capPx, "#000");
    const width = cap * (plate.width / plate.height);
    const corners = clarkRectCorners(radius * CLARK.numeralCenter, width * 0.46, cap / 2, hour * 30);
    const outer = Math.max(...corners.map(([x, y]) => Math.hypot(x, y)));
    return {
      label,
      width,
      outer,
      corners,
      letterRatio: 1,
      minLetter: 1
    };
  });
  const overlaps = [];
  for (let index = 0; index < boxes.length; index += 1) {
    const next = (index + 1) % boxes.length;
    if (clarkPolygonsIntersect(boxes[index].corners, boxes[next].corners)) {
      overlaps.push([boxes[index].label, boxes[next].label]);
    }
  }
  const ringHits = boxes.filter((box) => box.outer >= markInner).map((box) => box.label);
  const cramped = boxes.filter((box) => box.letterRatio < 0.92 || box.minLetter <= 0).map((box) => box.label);
  const outerEdge = CLARK.numeralCenter + CLARK.numeralCap / 2;
  return {
    ok: overlaps.length === 0 && ringHits.length === 0 && cramped.length === 0 && cap / radius > 0.23 && cap / radius < 0.25,
    cap: cap / radius,
    center: CLARK.numeralCenter,
    outerEdge,
    markCenter: CLARK.markCenter,
    markInner: markInner / radius,
    maxCorner: Math.max(...boxes.map((box) => box.outer)) / radius,
    overlaps,
    ringHits,
    cramped,
    widths: boxes.map((box) => ({ label: box.label, width: box.width / radius, letterRatio: box.letterRatio }))
  };
}

function lanceHand(ctx, center, radius, degrees, length, width, tail, color, glow, shadow) {
  const L = length * radius;
  const W = width * radius;
  const T = tail * radius;
  const theta = (degrees * Math.PI) / 180;
  // Local −x faces screen-left when the hand points at 12. Light comes from the upper left.
  const lightOnLeft = -Math.cos(theta) * -0.55 + -Math.sin(theta) * -0.84 > 0;
  const light = mix(color, hex("FFFFFF"), 0.34);
  const dark = mix(color, hex("000000"), 0.72);
  const ridge = mix(color, hex("FFFFFF"), 0.5);
  const paint = (side, fill, options = {}) => {
    ctx.save();
    ctx.translate(center + (options.dx || 0), center + (options.dy || 0));
    ctx.rotate(theta);
    ctx.globalAlpha = options.alpha ?? 1;
    if (options.blur) ctx.filter = `blur(${options.blur}px)`;
    if (options.gradient && side) {
      const grad = ctx.createLinearGradient(0, 0, side * W * 0.5, 0);
      const lifted = mix(fill, hex("FFFFFF"), 0.18);
      grad.addColorStop(0, rgb(lifted));
      grad.addColorStop(1, rgb(fill));
      ctx.fillStyle = grad;
    } else {
      ctx.fillStyle = rgb(fill);
    }
    if (side) prismHalf(ctx, L, W, T, side);
    else lancePath(ctx, L, W, T);
    ctx.fill();
    ctx.restore();
  };
  if (shadow && shadow.alpha) {
    paint(0, hex("000000"), { dx: shadow.x, dy: shadow.y, blur: shadow.blur, alpha: shadow.alpha });
  }
  if (glow) paint(0, glow, { blur: radius * 0.03, alpha: 0.7 });
  paint(lightOnLeft ? -1 : 1, light, { gradient: true });
  paint(lightOnLeft ? 1 : -1, dark, { gradient: true });
  ctx.save();
  ctx.translate(center, center);
  ctx.rotate(theta);
  ctx.fillStyle = rgb(ridge);
  const ridgeW = W * 0.09;
  ctx.fillRect(-ridgeW / 2, -L, ridgeW, L + T);
  ctx.restore();
}

function prismHalf(ctx, length, width, tail, side) {
  const ease = width * 0.055;
  const tipShift = side > 0 ? ease * 1.4 : ease * 0.35;
  ctx.beginPath();
  ctx.moveTo(0, -length + ease * 0.2);
  ctx.lineTo(side * width / 2, -length + tipShift);
  ctx.lineTo(side * width / 2, tail - ease * 0.2);
  ctx.lineTo(side * width * 0.35, tail);
  ctx.lineTo(0, tail);
  ctx.closePath();
}

function lancePath(ctx, length, width, tail) {
  const ease = width * 0.055;
  ctx.beginPath();
  ctx.moveTo(-width / 2, -length + ease * 0.35);
  ctx.lineTo(width / 2, -length + ease * 1.4);
  ctx.lineTo(width / 2, tail - ease * 0.2);
  ctx.lineTo(width * 0.35, tail);
  ctx.lineTo(-width * 0.35, tail);
  ctx.lineTo(-width / 2, tail - ease * 0.2);
  ctx.closePath();
}

function clarkSecond(ctx, center, radius, degrees, color, glow) {
  ctx.save();
  ctx.translate(center, center);
  ctx.rotate((degrees * Math.PI) / 180);
  if (glow) {
    ctx.shadowColor = rgb(glow);
    ctx.shadowBlur = radius * 0.03;
  }
  ctx.strokeStyle = rgb(color);
  ctx.lineWidth = Math.max(0.8, radius * 0.008);
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.moveTo(0, radius * 0.22);
  ctx.lineTo(0, -radius * 0.78);
  ctx.stroke();
  ctx.restore();
}

function clarkNut(ctx, center, radius) {
  const nut = radius * CLARK.nutRadius;
  ctx.save();
  ctx.translate(center + radius * 0.005, center + radius * 0.008);
  ctx.fillStyle = "rgb(0 0 0 / 0.28)";
  ctx.beginPath();
  ctx.ellipse(0, 0, nut * 0.95, nut * 0.8, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
  const grad = ctx.createRadialGradient(center - nut * 0.35, center - nut * 0.42, nut * 0.08, center, center, nut);
  grad.addColorStop(0, "#FFF4C8");
  grad.addColorStop(0.28, "#E4C56A");
  grad.addColorStop(0.7, "#A8843C");
  grad.addColorStop(1, "#5C4016");
  ctx.fillStyle = grad;
  ctx.beginPath();
  ctx.arc(center, center, nut, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = "#FFF8D8";
  ctx.beginPath();
  ctx.arc(center - nut * 0.32, center - nut * 0.36, nut * 0.28, 0, Math.PI * 2);
  ctx.fill();
  ctx.strokeStyle = "#5A3E16";
  ctx.lineWidth = Math.max(1, nut * 0.16);
  ctx.stroke();
}

function prepareCanvas(canvas) {
  const css = canvas.clientWidth;
  if (css < 8) return 0;
  const dpr = Math.min(window.devicePixelRatio || 1, 3);
  const px = Math.round(css * dpr);
  if (canvas.width !== px) {
    canvas.width = px;
    canvas.height = px;
  }
  return css;
}

function drawMeridian(canvas, date, timeZone, palette, lume, night, move, showSeconds) {
  const css = prepareCanvas(canvas);
  if (!css) return;
  const dpr = Math.min(window.devicePixelRatio || 1, 3);
  const ctx = canvas.getContext("2d");
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  const radius = css * 0.5 * 0.975;
  const center = css / 2;
  const ink = inkFor(palette, lume, night);
  const hand = angles(date, timeZone, move);
  const detail = detailFor(css);

  ctx.clearRect(0, 0, css, css);
  ctx.save();
  ctx.beginPath();
  ctx.arc(center, center, radius, 0, Math.PI * 2);
  ctx.clip();
  const steps = 28;
  for (let index = steps; index >= 1; index -= 1) {
    const t = index / steps;
    const color = mix(ink.dial, ink.edge, t ** 1.15);
    const rad = radius * t;
    const lift = -radius * 0.1 * (1 - t);
    ctx.fillStyle = rgb(color);
    ctx.beginPath();
    ctx.arc(center, center + lift, rad, 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.restore();

  ctx.strokeStyle = "rgb(0 0 0 / 0.35)";
  ctx.lineWidth = Math.max(1, radius * 0.014);
  ctx.beginPath();
  ctx.arc(center, center, radius, 0, Math.PI * 2);
  ctx.stroke();
  ctx.strokeStyle = rgb(ink.accent, night ? 0.6 : 0.7);
  ctx.lineWidth = Math.max(0.6, radius * 0.006);
  ctx.beginPath();
  ctx.arc(center, center, radius - radius * 0.02, 0, Math.PI * 2);
  ctx.stroke();

  ctx.save();
  ctx.beginPath();
  ctx.arc(center, center, radius + 1, 0, Math.PI * 2);
  ctx.clip();
  if (ink.glow) {
    ctx.save();
    ctx.filter = `blur(${radius * 0.02}px)`;
    ctx.globalAlpha = 0.9;
    ticks(ctx, center, radius, detail, ink.glow, ink.glow, 0.8);
    indices(ctx, center, radius, detail, ink.glow);
    ctx.restore();
  }
  const minor = ink.glow ? mix(ink.glow, ink.marker, 0.35) : ink.marker;
  ticks(ctx, center, radius, detail, ink.marker, minor, ink.minor);
  indices(ctx, center, radius, detail, ink.marker);
  if (detail === "full" && radius >= 78) {
    ctx.fillStyle = rgb(ink.text, 0.82);
    ctx.font = `500 ${radius * 0.058}px -apple-system, BlinkMacSystemFont, sans-serif`;
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    tracked(ctx, "MERIDIAN", center, center + radius * 0.2, radius * 0.02);
    ctx.fillStyle = rgb(ink.text, 0.9);
    ctx.font = `600 ${radius * 0.105}px -apple-system, BlinkMacSystemFont, sans-serif`;
    ctx.fillText(String(hand.day), center, center + radius * 0.36);
  }
  leaf(ctx, center, radius, hand.hour, 0.5, 0.04, 0.12, ink.hand, ink.glow);
  leaf(ctx, center, radius, hand.minute, 0.73, 0.024, 0.13, ink.hand, ink.glow);
  if (showSeconds) secondHand(ctx, center, radius, hand.second, ink.second, ink.glow);
  cap(ctx, center, radius, ink.hand, night ? hex("101010") : ink.dial, ink.glow);
  ctx.restore();
}

function ticks(ctx, center, radius, detail, majorColor, minorColor, minorOpacity) {
  for (let index = 0; index < 60; index += 1) {
    const major = index % 5 === 0;
    if (detail === "minimal" && !major) continue;
    const inner = radius * (major ? 0.885 : 0.915);
    const outer = radius * 0.955;
    ctx.save();
    ctx.translate(center, center);
    ctx.rotate((index * 6 * Math.PI) / 180);
    ctx.strokeStyle = rgb(major ? majorColor : minorColor, major ? 1 : minorOpacity);
    ctx.lineWidth = Math.max(0.6, radius * (major ? 0.012 : 0.0055));
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(0, -outer);
    ctx.lineTo(0, -inner);
    ctx.stroke();
    ctx.restore();
  }
}

function indices(ctx, center, radius, detail, color) {
  ctx.fillStyle = rgb(color);
  for (let hour = 0; hour < 12; hour += 1) {
    const noon = hour === 0;
    const length = radius * (noon ? 0.15 : detail === "minimal" ? 0.088 : 0.1);
    const width = radius * (noon ? 0.024 : 0.02);
    const mid = radius * (noon ? 0.755 : 0.78);
    ctx.save();
    ctx.translate(center, center);
    ctx.rotate((hour * 30 * Math.PI) / 180);
    roundRect(ctx, -width / 2, -mid - length / 2, width, length, width / 2);
    ctx.fill();
    ctx.restore();
  }
}

function roundRect(ctx, x, y, width, height, radius) {
  ctx.beginPath();
  if (ctx.roundRect) {
    ctx.roundRect(x, y, width, height, radius);
    return;
  }
  const r = Math.min(radius, width / 2, height / 2);
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + width, y, x + width, y + height, r);
  ctx.arcTo(x + width, y + height, x, y + height, r);
  ctx.arcTo(x, y + height, x, y, r);
  ctx.arcTo(x, y, x + width, y, r);
  ctx.closePath();
}

function leafPath(ctx, length, width, tail) {
  ctx.beginPath();
  ctx.moveTo(0, -length);
  ctx.quadraticCurveTo(width * 0.18, -length * 0.86, width, -length * 0.48);
  ctx.quadraticCurveTo(width * 0.92, -length * 0.12, width * 0.4, 0);
  ctx.quadraticCurveTo(width * 0.18, tail * 0.55, 0, tail);
  ctx.quadraticCurveTo(-width * 0.18, tail * 0.55, -width * 0.4, 0);
  ctx.quadraticCurveTo(-width * 0.92, -length * 0.12, -width, -length * 0.48);
  ctx.quadraticCurveTo(-width * 0.18, -length * 0.86, 0, -length);
  ctx.closePath();
}

function leaf(ctx, center, radius, degrees, length, width, tail, color, glow) {
  const paint = (fill, blur, alpha) => {
    ctx.save();
    ctx.translate(center, center);
    ctx.rotate((degrees * Math.PI) / 180);
    if (blur) ctx.filter = `blur(${blur}px)`;
    ctx.globalAlpha = alpha;
    ctx.fillStyle = rgb(fill);
    leafPath(ctx, length * radius, width * radius, tail * radius);
    ctx.fill();
    ctx.restore();
  };
  if (glow) paint(glow, radius * 0.03, 0.8);
  paint(color, 0, 1);
}

function secondHand(ctx, center, radius, degrees, color, glow) {
  const paint = (stroke, blur, alpha, scale) => {
    ctx.save();
    ctx.translate(center, center);
    ctx.rotate((degrees * Math.PI) / 180);
    if (blur) ctx.filter = `blur(${blur}px)`;
    ctx.globalAlpha = alpha;
    ctx.strokeStyle = rgb(stroke);
    ctx.lineCap = "round";
    const width = Math.max(0.8, radius * 0.007) * scale;
    ctx.lineWidth = width;
    ctx.beginPath();
    ctx.moveTo(0, 0.28 * radius);
    ctx.lineTo(0, -0.84 * radius);
    ctx.stroke();
    const cr = 0.034 * radius;
    ctx.beginPath();
    ctx.arc(0, 0.2 * radius, cr, 0, Math.PI * 2);
    ctx.lineWidth = width;
    ctx.stroke();
    ctx.restore();
  };
  if (glow) paint(glow, radius * 0.02, 0.85, 3);
  paint(color, 0, 1, 1);
}

function cap(ctx, center, radius, color, pin, glow) {
  const capRadius = 0.032 * radius;
  if (glow) {
    ctx.save();
    ctx.filter = `blur(${radius * 0.018}px)`;
    ctx.fillStyle = rgb(glow, 0.7);
    ctx.beginPath();
    ctx.arc(center, center, capRadius * 1.4, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  }
  ctx.fillStyle = rgb(color);
  ctx.beginPath();
  ctx.arc(center, center, capRadius, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = rgb(pin);
  ctx.beginPath();
  ctx.arc(center, center, capRadius * 0.42, 0, Math.PI * 2);
  ctx.fill();
}

function tracked(ctx, text, x, y, tracking) {
  const widths = [...text].map((ch) => ctx.measureText(ch).width);
  const total = widths.reduce((sum, width) => sum + width, 0) + tracking * (text.length - 1);
  let cursor = x - total / 2;
  for (let index = 0; index < text.length; index += 1) {
    ctx.fillText(text[index], cursor + widths[index] / 2, y);
    cursor += widths[index] + tracking;
  }
}

function burnOffset(date) {
  if (!settings.burnIn) return { x: 0, y: 0 };
  const t = date.getTime() / 1000;
  return {
    x: Math.sin(t / 163) * 2.6 + Math.sin(t / 41) * 1.1,
    y: Math.cos(t / 181) * 2.6 + Math.cos(t / 53) * 1.0
  };
}

function showDual(width, height) {
  if (!settings.dual) return false;
  if (settings.onlyLandscape) return width > height + 12;
  return true;
}

function arrange(width, height, dual) {
  if (!dual) {
    const spaciousPortrait = Math.min(width, height) >= 700 && height > width;
    const scale = spaciousPortrait ? 0.7 : 0.9;
    return { mode: "single", primary: Math.max(120, Math.min(width, height) * scale) };
  }
  const landscape = width > height + 12;
  const spacious = Math.min(width, height) >= 700 || width >= 820;
  const labelReserve = spacious ? 40 : 56;
  if (landscape || spacious) {
    const gutter = spacious ? 36 : 16;
    const diameter = Math.min((width - gutter) / 2, height - labelReserve);
    if (diameter >= 132) return { mode: "side", primary: diameter };
  }
  const primary = Math.max(120, Math.min(width * 0.78, (height - 56) * 0.58));
  const secondary = Math.max(96, Math.min(width * 0.5, (height - 56) * 0.32, primary * 0.72));
  return { mode: "stack", primary, secondary };
}

function ensureLayout() {
  const rect = clocks.getBoundingClientRect();
  const dual = showDual(rect.width, rect.height);
  const plan = arrange(rect.width, rect.height, dual);
  const city = findCity(settings.dualCityID);
  const key = `${plan.mode}:${Math.round(plan.primary)}:${Math.round(plan.secondary || 0)}:${dual ? city.id : ""}`;
  if (key === layoutKey && clocks.childElementCount) return;
  layoutKey = key;
  clocks.className = plan.mode === "stack" ? "stacked" : "";
  clocks.replaceChildren();
  const specs = plan.mode === "single"
    ? [{ zone: localZone(), title: "", size: plan.primary }]
    : [
        { zone: localZone(), title: "Local", size: plan.primary },
        { zone: city.timeZone, title: city.name, size: plan.mode === "side" ? plan.primary : plan.secondary }
      ];
  for (const spec of specs) {
    const block = document.createElement("div");
    block.className = "dial-block";
    block.style.setProperty("--size", `${Math.floor(spec.size)}px`);
    const canvas = document.createElement("canvas");
    canvas.width = 32;
    canvas.height = 32;
    canvas.dataset.zone = spec.zone;
    block.append(canvas);
    if (spec.title) {
      const label = document.createElement("p");
      label.className = "city";
      label.textContent = spec.title;
      block.append(label);
    }
    clocks.append(block);
  }
}

function localZone() {
  return Intl.DateTimeFormat().resolvedOptions().timeZone;
}

function paint(date) {
  const night = isNight(date);
  const palette = activePalette();
  const lume = activeLume();
  const move = movement();
  const background = rgb(screenCase(palette, night));
  stage.style.background = background;
  document.body.style.background = background;
  document.body.classList.toggle("night-ui", night);
  theme.setAttribute("content", background);
  const shift = burnOffset(date);
  clocks.style.transform = `translate(${shift.x}px, ${shift.y}px)`;
  const labelColor = rgb(night ? lume.core : palette.text);
  for (const canvas of clocks.querySelectorAll("canvas")) {
    drawDial(canvas, date, canvas.dataset.zone, palette, lume, night, move, settings.styleID, settings.showSeconds);
  }
  for (const label of clocks.querySelectorAll(".city")) label.style.color = labelColor;
  const local = spoken(date, localZone());
  const city = findCity(settings.dualCityID);
  stage.setAttribute(
    "aria-label",
    settings.dual ? `Local ${local}. ${city.name} ${spoken(date, city.timeZone)}. Opens settings.` : `${local}. Opens settings.`
  );
  maybeTick(date, move);
}

function spoken(date, timeZone) {
  return new Intl.DateTimeFormat(undefined, { timeZone, hour: "numeric", minute: "2-digit", second: "2-digit" }).format(date);
}

function maybeTick(date, move) {
  if (!settings.showSeconds || move === "glide" || !settings.tickSound) return;
  const beat = beatIndex(date, move);
  if (lastBeat === null) {
    lastBeat = beat;
    return;
  }
  if (beat === lastBeat) return;
  lastBeat = beat;
  playTick(move);
}

function playTick(move) {
  const AudioContext = window.AudioContext || window.webkitAudioContext;
  if (!AudioContext) return;
  if (!audioCtx) audioCtx = new AudioContext();
  if (audioCtx.state === "suspended") audioCtx.resume();
  const now = audioCtx.currentTime;
  const osc = audioCtx.createOscillator();
  const gain = audioCtx.createGain();
  const frequency = move === "mechanical" ? 1240 : 1850;
  const duration = move === "mechanical" ? 0.016 : 0.028;
  const volume = move === "mechanical" ? 0.08 : 0.14;
  osc.frequency.value = frequency;
  osc.type = "sine";
  gain.gain.setValueAtTime(volume, now);
  gain.gain.exponentialRampToValueAtTime(0.001, now + duration);
  osc.connect(gain).connect(audioCtx.destination);
  osc.start(now);
  osc.stop(now + duration);
}

let lastDraw = 0;
function clockNow() {
  return window.__clockNow instanceof Date ? window.__clockNow : new Date();
}

function frame(now) {
  const date = clockNow();
  const move = movement();
  const interval = move === "glide" ? 32 : move === "mechanical" ? 125 : 1000;
  if (now - lastDraw >= interval || lastDraw === 0) {
    ensureLayout();
    paint(date);
    lastDraw = now;
  }
  requestAnimationFrame(frame);
}

async function requestWakeLock() {
  if (!navigator.wakeLock) return;
  try {
    wakeLock = await navigator.wakeLock.request("screen");
    wakeLock.addEventListener("release", () => {
      wakeLock = null;
    });
  } catch {
    wakeLock = null;
  }
}

function openSheet() {
  sheet.hidden = false;
  document.getElementById("sheet-body").hidden = false;
  document.getElementById("city-picker").hidden = true;
  renderSettings();
  document.getElementById("done").focus();
}

function closeSheet() {
  sheet.hidden = true;
  layoutKey = "";
}

function renderSettings() {
  const palette = activePalette();
  const lume = activeLume();
  const editions = document.getElementById("editions");
  editions.replaceChildren();
  for (const edition of [
    ["clark", "Clark", "The university clock: white face, radial Romans, dotted minute ring."],
    ["meridian", "Meridian", "Leaf hands, a long noon index, and a fine minute track."]
  ]) {
    const selected = settings.styleID === edition[0];
    const button = document.createElement("button");
    button.type = "button";
    button.className = selected ? "choice" : "move";
    button.innerHTML = `<span><strong>${edition[1]}</strong><p>${edition[2]}</p></span>${selected ? "<span>✓</span>" : ""}`;
    button.addEventListener("click", () => {
      settings.styleID = edition[0];
      settings.shuffle = false;
      roll = null;
      saveSettings();
      layoutKey = "";
      renderSettings();
    });
    editions.append(button);
  }
  const seconds = document.getElementById("seconds");
  seconds.checked = settings.showSeconds;
  document.getElementById("seconds-note").textContent = settings.showSeconds
    ? "Sweep, tick, or glide."
    : "A thin hand. Off on the Clark dial, as on the tower clock.";
  document.getElementById("palette-name").textContent = palette.name;
  document.getElementById("lume-name").textContent = lume.name;
  const palettes = document.getElementById("palettes");
  palettes.replaceChildren();
  for (const item of PALETTES) {
    palettes.append(swatch(item, activeLume(), false, item.id === (roll ? roll.paletteID : settings.paletteID), () => {
      settings.paletteID = item.id;
      settings.shuffle = false;
      roll = null;
      saveSettings();
      renderSettings();
    }));
  }
  const lumes = document.getElementById("lumes");
  lumes.replaceChildren();
  for (const item of LUMES) {
    lumes.append(swatch(activePalette(), item, true, item.id === (roll ? roll.lumeID : settings.lumeID), () => {
      settings.lumeID = item.id;
      settings.shuffle = false;
      roll = null;
      saveSettings();
      renderSettings();
    }));
  }
  for (const button of document.querySelectorAll("[data-appearance]")) {
    button.setAttribute("aria-checked", button.dataset.appearance === settings.appearance ? "true" : "false");
  }
  const notes = {
    system: "Follows Light and Dark appearance.",
    solar: "Dims from sunset to sunrise. The fix never leaves this phone.",
    schedule: "Night runs from the first time to the second, across midnight when it needs to."
  };
  document.getElementById("appearance-note").textContent = notes[settings.appearance];
  document.getElementById("solar-box").hidden = settings.appearance !== "solar";
  document.getElementById("schedule-box").hidden = settings.appearance !== "schedule";
  const status = document.getElementById("solar-status");
  const locate = document.getElementById("locate");
  if (settings.placeName) status.textContent = `Using ${settings.placeName}.`;
  else if (settings.latitude != null) status.textContent = "A location is saved on this phone.";
  else status.textContent = "No location yet. Until there is one, the dial follows the system appearance.";
  locate.textContent = settings.latitude == null ? "Use My Location" : "Update Location";
  document.getElementById("night-start").value = settings.nightStart;
  document.getElementById("night-end").value = settings.nightEnd;
  const moves = document.getElementById("movements");
  moves.replaceChildren();
  const choices = [
    ["mechanical", "Sweep", "Eight beats a second, 28,800 bph"],
    ["quartz", "Tick", "One step each second"],
    ["glide", "Glide", "A continuous second hand"]
  ];
  for (const [id, title, detail] of choices) {
    const button = document.createElement("button");
    button.type = "button";
    button.className = `move${settings.movement === id ? " selected" : ""}`;
    button.innerHTML = `<span><strong>${title}</strong><small>${detail}</small></span>${settings.movement === id ? "<span>✓</span>" : ""}`;
    button.addEventListener("click", () => {
      settings.movement = id;
      if (id === "glide") settings.tickSound = false;
      lastBeat = null;
      saveSettings();
      renderSettings();
    });
    moves.append(button);
  }
  const sound = document.getElementById("sound");
  sound.checked = settings.tickSound;
  sound.disabled = settings.movement === "glide" || !settings.showSeconds;
  document.getElementById("sound-note").textContent = settings.movement === "glide"
    ? "The glide hand is silent."
    : "A soft tick. The mute switch still wins.";
  document.getElementById("dual").checked = settings.dual;
  document.getElementById("only-landscape").checked = settings.onlyLandscape;
  document.getElementById("only-landscape").disabled = !settings.dual;
  document.getElementById("shuffle").checked = settings.shuffle;
  document.getElementById("burn").checked = settings.burnIn;
  const city = findCity(settings.dualCityID);
  document.getElementById("city-name").textContent = city.name;
  document.getElementById("city-detail").textContent = `${city.country} · ${offsetLabel(city.timeZone)}`;
}

function swatch(palette, lume, night, selected, onClick) {
  const button = document.createElement("button");
  button.type = "button";
  button.className = `swatch${selected ? " selected" : ""}`;
  button.setAttribute("aria-label", night ? lume.name : palette.name);
  button.setAttribute("aria-pressed", selected ? "true" : "false");
  const canvas = document.createElement("canvas");
  button.append(canvas);
  button.addEventListener("click", onClick);
  requestAnimationFrame(() => {
    drawDial(canvas, new Date(Date.UTC(2026, 5, 21, 10, 10, 30)), "UTC", palette, lume, night, "quartz", settings.styleID, false);
  });
  return button;
}

function offsetLabel(timeZone) {
  try {
    const part = new Intl.DateTimeFormat("en-US", { timeZone, timeZoneName: "shortOffset" })
      .formatToParts(new Date())
      .find((item) => item.type === "timeZoneName");
    return part ? part.value : timeZone;
  } catch {
    return timeZone;
  }
}

function showCities() {
  document.getElementById("sheet-body").hidden = true;
  document.getElementById("city-picker").hidden = false;
  document.getElementById("city-search").value = "";
  renderCities("");
  document.getElementById("city-search").focus();
}

function fold(value) {
  return value.normalize("NFD").replace(/\p{Diacritic}/gu, "").toLocaleLowerCase();
}

function renderCities(query) {
  const folded = fold(query.trim());
  const list = CITIES.filter((city) => {
    if (!folded) return true;
    return fold(`${city.name} ${city.country} ${city.timeZone}`).includes(folded);
  });
  const root = document.getElementById("city-results");
  root.replaceChildren();
  let region = "";
  for (const city of list) {
    if (city.region !== region) {
      region = city.region;
      const heading = document.createElement("div");
      heading.className = "region";
      heading.textContent = region;
      root.append(heading);
    }
    const button = document.createElement("button");
    button.type = "button";
    button.className = "city-hit";
    button.innerHTML = `<strong>${city.name}</strong><small>${city.country} · ${offsetLabel(city.timeZone)}</small>`;
    button.addEventListener("click", () => {
      settings.dualCityID = city.id;
      saveSettings();
      layoutKey = "";
      document.getElementById("city-picker").hidden = true;
      document.getElementById("sheet-body").hidden = false;
      renderSettings();
    });
    root.append(button);
  }
  if (!list.length) {
    const empty = document.createElement("p");
    empty.className = "note";
    empty.textContent = "No cities match that search.";
    root.append(empty);
  }
}

function bind() {
  stage.addEventListener("click", () => {
    requestWakeLock();
    if (audioCtx && audioCtx.state === "suspended") audioCtx.resume();
    openSheet();
  });
  document.querySelector(".backdrop").addEventListener("click", closeSheet);
  document.getElementById("done").addEventListener("click", closeSheet);
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && !sheet.hidden) closeSheet();
  });
  for (const button of document.querySelectorAll("[data-appearance]")) {
    button.addEventListener("click", () => {
      settings.appearance = button.dataset.appearance;
      saveSettings();
      renderSettings();
    });
  }
  document.getElementById("locate").addEventListener("click", () => {
    if (!navigator.geolocation) {
      document.getElementById("solar-status").textContent = "This browser has no location. The dial follows the system appearance.";
      return;
    }
    document.getElementById("solar-status").textContent = "Finding your location…";
    navigator.geolocation.getCurrentPosition(
      (position) => {
        settings.latitude = position.coords.latitude;
        settings.longitude = position.coords.longitude;
        settings.placeName = `${settings.latitude.toFixed(2)}, ${settings.longitude.toFixed(2)}`;
        saveSettings();
        renderSettings();
      },
      () => {
        document.getElementById("solar-status").textContent = "Location is off. The dial follows the system appearance.";
      },
      { enableHighAccuracy: false, maximumAge: 3600000, timeout: 12000 }
    );
  });
  document.getElementById("night-start").addEventListener("change", (event) => {
    settings.nightStart = event.target.value || DEFAULTS.nightStart;
    saveSettings();
  });
  document.getElementById("night-end").addEventListener("change", (event) => {
    settings.nightEnd = event.target.value || DEFAULTS.nightEnd;
    saveSettings();
  });
  document.getElementById("dual").addEventListener("change", (event) => {
    settings.dual = event.target.checked;
    saveSettings();
    layoutKey = "";
    renderSettings();
  });
  document.getElementById("only-landscape").addEventListener("change", (event) => {
    settings.onlyLandscape = event.target.checked;
    saveSettings();
    layoutKey = "";
  });
  document.getElementById("shuffle").addEventListener("change", (event) => {
    settings.shuffle = event.target.checked;
    roll = settings.shuffle ? rollShuffle() : null;
    saveSettings();
    renderSettings();
  });
  document.getElementById("burn").addEventListener("change", (event) => {
    settings.burnIn = event.target.checked;
    saveSettings();
  });
  document.getElementById("seconds").addEventListener("change", (event) => {
    settings.showSeconds = event.target.checked;
    if (!settings.showSeconds) settings.tickSound = false;
    lastBeat = null;
    saveSettings();
    renderSettings();
  });
  document.getElementById("sound").addEventListener("change", (event) => {
    settings.tickSound = event.target.checked;
    lastBeat = null;
    saveSettings();
    if (settings.tickSound) playTick(movement());
  });
  document.getElementById("city-open").addEventListener("click", showCities);
  document.getElementById("city-back").addEventListener("click", () => {
    document.getElementById("city-picker").hidden = true;
    document.getElementById("sheet-body").hidden = false;
  });
  document.getElementById("city-search").addEventListener("input", (event) => renderCities(event.target.value));
  window.addEventListener("resize", () => {
    layoutKey = "";
  });
  document.addEventListener("visibilitychange", () => {
    if (document.visibilityState === "visible") requestWakeLock();
  });
  window.matchMedia("(prefers-color-scheme: dark)").addEventListener("change", () => paint(new Date()));
}

function showHint() {
  if (localStorage.getItem("clock.hint.dismissed") === "1") return;
  hint.hidden = false;
  setTimeout(() => {
    hint.hidden = true;
    localStorage.setItem("clock.hint.dismissed", "1");
  }, 4500);
}

stage.tabIndex = 0;
stage.setAttribute("role", "button");
bind();
showHint();
requestWakeLock();

const clarkFontReady = new FontFace("Cormorant Garamond", "url(fonts/CormorantGaramond-Bold.ttf)", { weight: "700", style: "normal" })
  .load()
  .then((face) => {
    document.fonts.add(face);
  })
  .catch(() => {});

clarkFontReady.then(() => requestAnimationFrame(frame));

if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("sw.js").catch(() => {});
  });
}
