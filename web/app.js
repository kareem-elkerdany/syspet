// ---------- SETTINGS ----------
const CONFIG = {
  dataUrl: '../data/history.csv',
  alertsUrl: '../data/alerts.log',
  brainUrl: '../data/brain.txt',
  thresholdsUrl: 'thresholds.conf',
  refreshMs: 3000
};

// ---------- FACES (one helmet; each mood changes eyes, nose, mouth and footer) ----------
// Puts text in the middle of a box of the given width (spaces on both sides).
function center(text, width) {
  const left = Math.floor((width - text.length) / 2);
  return ' '.repeat(left) + text + ' '.repeat(width - text.length - left);
}

// Builds one face, always 9 characters wide and 7 lines tall.
function makeFace(eyes, nose, mouth, footer) {
  return [
    '  .-A-.  ',
    ' /|   |\\ ',
    '|' + center(eyes, 7) + '|',
    '|' + center(nose, 7) + '|',
    '|' + center(mouth, 7) + '|',
    ' \\_____/ ',
    center(footer, 9)
  ].join('\n');
}

const MOODS = {
  happy:    { face: makeFace('^ ^', 'U', '\\___/', ''),
              text: 'The system is secure. The Emperor would be pleased.' },
  tired:    { face: makeFace('-.-', 'o', '___', 'z Z'),
              text: 'My processors are under siege. Requesting reinforcements.' },
  hungry:   { face: makeFace('O O', '.', '\\_/', '. . .'),
              text: 'Storage reserves are critically low. We must secure more territory.' },
  feverish: { face: makeFace('> <', '/!\\', '~~~', '!!!'),
              text: 'MY SYSTEMS ARE BURNING! THIS IS NOT A DRILL!' },
  scared:   { face: makeFace('O O', 'o', '/!\\', '! ! !'),
              text: 'HOSTILE ACTIVITY DETECTED! DEFEND THE MACHINE!' },
  worried:  { face: makeFace('. .', '?', '/_\\', '?'),
              text: 'I foresee a breach in our defenses. Prepare for the worst.' },
  sleeping: { face: makeFace('-.-', '_', '___', 'z Z z'),
              text: 'The fortress rests. Wake me when the war begins.' }
};

// ---------- READ FILES ----------
// Returns "" if the file does not exist
async function readText(url) {
  const response = await fetch(url + '?t=' + Date.now(), { cache: 'no-store' });
  return response.ok ? (await response.text()).trim() : '';
}

// "CPU=70" lines become { CPU: 70 }
function parseConfig(text) {
  const config = {};
  text.split('\n').forEach(line => {
    const [key, value] = line.split('=');
    if (value) config[key] = Number(value);
  });
  return config;
}

function parseCsv(text) {
  const lines = text.split('\n');
  const header = lines[0].split(',');
  const rows = [];
  for (let i = 1; i < lines.length; i++) {
    const parts = lines[i].split(',');
    if (parts.length !== header.length) continue;   // skip broken lines
    const row = {};
    header.forEach((name, index) => { row[name] = Number(parts[index]); });
    rows.push(row);
  }
  return rows;
}

// ---------- DECIDE THE MOOD (most urgent first) ----------
function getMood(rows, limits, alerts, brain) {
  const last = rows[rows.length - 1];

  // scared: a SECURITY alert in the last 5 minutes (300000 ms)
  const danger = alerts.some(a => a.includes('SECURITY') &&
    Date.now() - new Date(a.slice(0, 19).replace(' ', 'T')) < 300000);
  if (danger) return 'scared';

  if (last.zombies >= limits.ZOMBIES) return 'feverish';
  if (last.disk >= limits.DISK) return 'hungry';
  if (last.cpu >= limits.CPU || last.load >= limits.LOAD) return 'tired';
  if (brain.startsWith('worried')) return 'worried';

  const recent = rows.slice(-limits.SLEEP_LINES);
  if (rows.length >= limits.SLEEP_LINES &&
      recent.every(r => r.cpu <= limits.SLEEP_CPU)) return 'sleeping';

  return 'happy';
}

// ---------- SHOW ON THE PAGE ----------
function setText(id, text) {
  document.getElementById(id).textContent = text;
}

function showAlerts(alerts) {
  if (alerts.length === 0) return;
  const items = alerts.slice(-5).reverse().map(a => {
    const li = document.createElement('li');
    li.textContent = a;
    return li;
  });
  document.getElementById('alerts').replaceChildren(...items);
}

async function update() {
  try {
    const rows = parseCsv(await readText(CONFIG.dataUrl));
    if (rows.length === 0) throw new Error('no data lines yet');
    const limits = parseConfig(await readText(CONFIG.thresholdsUrl));
    const alerts = (await readText(CONFIG.alertsUrl)).split('\n').filter(Boolean);
    const brain = await readText(CONFIG.brainUrl);

    const last = rows[rows.length - 1];
    const mood = getMood(rows, limits, alerts, brain);
    document.body.className = 'mood-' + mood;
    setText('face', MOODS[mood].face);
    setText('mood-name', mood);
    setText('sentence', MOODS[mood].text);
    setText('cpu', last.cpu + '%');
    setText('mem', last.mem + '%');
    setText('disk', last.disk + '%');
    setText('load', last.load);
    setText('net', last.net);
    setText('zombies', last.zombies);
    showAlerts(alerts);
    setText('status', 'Last update: ' + new Date(last.time * 1000).toLocaleTimeString());
  } catch (error) {
    setText('status', 'No data: ' + error.message);
  }
}

update();
setInterval(update, CONFIG.refreshMs);
