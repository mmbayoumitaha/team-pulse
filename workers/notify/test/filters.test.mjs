import { test } from 'node:test';
import assert from 'node:assert/strict';

import { wantsChannel, wantsPerson, passesFilters } from '../src/index.js';

test('a channel that was never touched lets everything through', () => {
  assert.equal(wantsChannel(undefined, ['a', 'b']), true);
  assert.equal(wantsChannel({}, ['a']), true);
  assert.equal(wantsChannel({ channels: { a: true } }, ['a']), true);
});

test('a muted channel silences itself and its branches', () => {
  assert.equal(wantsChannel({ channels: { a: false } }, ['a']), false);
  assert.equal(wantsChannel({ channels: { a: false } }, ['a', 'b']), false);
  assert.equal(wantsChannel({ channels: { b: false } }, ['a', 'b']), false);
  assert.equal(wantsChannel({ channels: { b: false } }, ['a']), true);
});

test('a muted person silences the tasks made for them', () => {
  assert.equal(wantsPerson({}, 'mona'), true);
  assert.equal(wantsPerson({ people: { mona: false } }, 'mona'), false);
  assert.equal(wantsPerson({ people: { mona: false } }, 'ahmed'), true);
  assert.equal(wantsPerson({ people: { mona: false } }, ''), true);
});

test('the two filters apply together, and neither fires without context', () => {
  const prefs = { channels: { a: false }, people: { mona: false } };
  assert.equal(passesFilters({ prefs }, undefined), true);
  assert.equal(passesFilters({ prefs }, { channelPath: ['a'], assignedTo: 'x' }), false);
  assert.equal(passesFilters({ prefs }, { channelPath: ['c'], assignedTo: 'mona' }), false);
  assert.equal(passesFilters({ prefs }, { channelPath: ['c'], assignedTo: 'x' }), true);
});
