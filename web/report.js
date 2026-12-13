async function report() {
  const response = await fetch('../data/history.csv', { cache: 'no-store' });
  if (!response.ok) return;
  const lines = (await response.text()).trim().split('\n');
  const names = lines.shift().split(',');

  // keep only the last hour (time is in seconds, one hour is 3600)
  const now = Date.now() / 1000;
  const rows = lines.map(line => line.split(',').map(Number))
    .filter(row => now - row[0] <= 3600);
  if (rows.length === 0) return;
  document.getElementById('info').textContent = rows.length + ' measurements';

  // one table row for each metric (skip the time column)
  const table = document.getElementById('table');
  for (let i = 1; i < names.length; i++) {
    const values = rows.map(row => row[i]);
    const average = values.reduce((a, b) => a + b, 0) / values.length;
    const tr = table.insertRow();
    [names[i], Math.min(...values), average.toFixed(1), Math.max(...values)]
      .forEach(x => { tr.insertCell().textContent = x; });
  }

  // chart: x goes left to right, y is 100 minus CPU (0 is the top in SVG)
  const cpu = names.indexOf('cpu');
  const points = rows.map((row, i) =>
    (i * 100 / Math.max(rows.length - 1, 1)) + ',' + (100 - row[cpu]));
  document.getElementById('line').setAttribute('points', points.join(' '));
}

report();
