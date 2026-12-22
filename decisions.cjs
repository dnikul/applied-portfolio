// Standalone teaching examples. No network, accounts or external services.
function route({ ambiguous, supported, allowed }) {
  if (allowed !== true) return 'withhold';
  if (ambiguous) return 'clarify';
  return supported === true ? 'answer with source' : 'refer to a person';
}

function match(record, candidates) {
  const clean = value => String(value ?? '').normalize('NFC').trim()
    .replace(/\s+/g, ' ').toLowerCase();
  const keys = ['name', 'town'];
  if (keys.some(key => !clean(record[key]))) return 'review';
  const hits = candidates.filter(row =>
    keys.every(key => clean(row[key]) === clean(record[key])));
  if (!hits.length) return 'unmatched';
  return hits.length === 1 ? hits[0].id : 'review';
}

// A missing acknowledgement requires reconciliation before a retry.
function plan(ids, history) {
  return [...new Set(ids)].map(id => {
    const state = history.get(id);
    if (!history.has(id)) return [id, 'start'];
    if (state === 'confirmed') return [id, 'skip'];
    if (state === 'rejected-before-write') return [id, 'retry after correction'];
    return [id, 'reconcile'];
  });
}

module.exports = { route, match, plan };
