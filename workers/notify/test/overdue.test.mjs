import test from 'node:test';
import assert from 'node:assert/strict';
import { isNewlyOverdue } from '../src/overdue.js';

const today = '2026-12-29';
const task = (over) => ({
  type: 'core',
  status: 'todo',
  dueDate: '2026-12-28',
  ...over,
});

test('a core task past its due date is flagged', () => {
  assert.equal(isNewlyOverdue(task(), today), true);
});

test('a task due today is not flagged yet', () => {
  assert.equal(isNewlyOverdue(task({ dueDate: today }), today), false);
});

test('a task with no due date is never flagged', () => {
  assert.equal(isNewlyOverdue(task({ dueDate: null }), today), false);
});

test('an already overdue task is not flagged again', () => {
  assert.equal(isNewlyOverdue(task({ status: 'overdue' }), today), false);
});

test('a task already announced stays quiet even after it is reopened', () => {
  // The status alone would let a reopened task be announced every hour.
  assert.equal(
    isNewlyOverdue(task({ overdueNotifiedAt: '2026-12-29T09:00:00Z' }), today),
    false,
  );
});

test('work in review or approved is not swept', () => {
  for (const status of ['pendingReview', 'approved']) {
    assert.equal(isNewlyOverdue(task({ status }), today), false, status);
  }
});

test('a side task is not swept', () => {
  assert.equal(isNewlyOverdue(task({ type: 'side' }), today), false);
});

test('a Firestore timestamp is read as its calendar day', () => {
  const seconds = Date.UTC(2026, 11, 27, 22, 0, 0) / 1000;
  assert.equal(isNewlyOverdue(task({ dueDate: { seconds } }), today), true);
  const todaySeconds = Date.UTC(2026, 11, 29, 8, 0, 0) / 1000;
  assert.equal(
    isNewlyOverdue(task({ dueDate: { seconds: todaySeconds } }), today),
    false,
  );
});
