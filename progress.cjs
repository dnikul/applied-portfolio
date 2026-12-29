// Standalone adaptation of the browser game's save format. No game assets required.
function save(storage, { eggs, bestScore, unlocked, equipped }) {
  storage.setItem('flappyEggs', String(eggs));
  storage.setItem('flappyBest', String(bestScore));
  storage.setItem('flappyUnlocked', JSON.stringify(unlocked));
  storage.setItem('flappyEquipped', equipped);
}

function load(storage) {
  function count(key) {
    const n = Number(storage.getItem(key));
    return Number.isSafeInteger(n) && n >= 0 ? n : 0;
  }
  let items;
  try { items = JSON.parse(storage.getItem('flappyUnlocked')); }
  catch { items = []; }
  const valid = Array.isArray(items) ? items.filter(x => typeof x === 'string' && x.length) : [];
  const unlocked = [...new Set(['red', ...valid])];
  const choice = storage.getItem('flappyEquipped');
  return { eggs: count('flappyEggs'), bestScore: count('flappyBest'),
    unlocked, equipped: unlocked.includes(choice) ? choice : 'red' };
}

module.exports = { save, load };

if (require.main === module) {
  const assert = require('node:assert/strict');
  const data = new Map();
  const storage = { getItem: k => data.get(k) ?? null, setItem: (k,v) => data.set(k,v) };
  const initial = { eggs: 0, bestScore: 0, unlocked: ['red'], equipped: 'red' };
  assert.deepEqual(load(storage), initial);
  const progress = { eggs: 7, bestScore: 23, unlocked: ['red','blue'], equipped: 'blue' };
  save(storage, progress);
  assert.deepEqual(load(storage), progress);
  data.set('flappyUnlocked', '{');
  data.set('flappyEggs', '-3');
  assert.deepEqual(load(storage), { ...initial, bestScore: 23 });
  console.log('Passed: new player, reload, damaged save');
}
