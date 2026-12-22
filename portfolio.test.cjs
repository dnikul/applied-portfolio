const { test } = require('node:test');
const assert = require('node:assert/strict');
const { DatabaseSync } = require('node:sqlite');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const { route, match, plan } = require('./decisions.cjs');

test('access takes priority even when a relevant source exists', () => {
  assert.equal(route({ supported: true }), 'withhold');
  assert.equal(route({ allowed: false, ambiguous: true }), 'withhold');
});

test('ask before answering and escalate unsupported requests', () => {
  const request = { allowed: true, supported: true };
  assert.equal(route({ ...request, ambiguous: true }), 'clarify');
  assert.equal(route(request), 'answer with source');
  assert.equal(route({ allowed: true }), 'refer to a person');
});

const club = { name: 'Oak Circle', town: 'Hilltown' };
const directory = [{ ...club, id: 'A' }, { ...club, town: 'Bayside', id: 'B' }];

test('normalize case and spacing but keep towns distinct', () => {
  assert.equal(match({ ...club, name: ' OAK  circle ' }, directory), 'A');
  assert.equal(match({ ...club, name: 'Oak' }, directory), 'unmatched');
});

test('avoid guessing when records are incomplete or ambiguous', () => {
  assert.equal(match({ name: club.name }, directory), 'review');
  assert.equal(match(club, [...directory, { ...club, id: 'C' }]), 'review');
});

test('deduplicate the queue and avoid replaying uncertain writes', () => {
  const history = new Map([[1, 'confirmed'], [2, 'timeout'], [3, 'rejected-before-write']]);
  assert.deepEqual(plan([1, 2, 2, 3, 4], history), [
    [1, 'skip'], [2, 'reconcile'], [3, 'retry after correction'], [4, 'start']
  ]);
});

test('include non-payers, respect week boundaries and omit immature periods', () => {
  const db = new DatabaseSync(':memory:');
  try {
    const query = readFileSync(join(__dirname, 'cohorts.sql'), 'utf8');
    const rows = db.prepare(query).all().map(row => Object.values(row));
    assert.deepEqual(rows, [
      ['2026-01-05', 1, 2, 600], ['2026-01-05', 2, 2, 900],
      ['2026-01-12', 1, 1, 0]
    ]);
  } finally {
    db.close();
  }
});
