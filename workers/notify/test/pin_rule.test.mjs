import test from 'node:test';
import assert from 'node:assert/strict';
import { isValidPin } from '../src/index.js';

// The app's PIN field is a numeric keypad, so a PIN the Worker accepts must be
// typeable on a phone. Six digits or more, digits only.
test('six digits are a valid PIN', () => {
  assert.equal(isValidPin('123456'), true);
  assert.equal(isValidPin('9876543210'), true);
});

test('a letter PIN is refused', () => {
  assert.equal(isValidPin('abc123'), false);
  assert.equal(isValidPin('Password1'), false);
  assert.equal(isValidPin('12 456'), false);
});

test('a short or empty PIN is refused', () => {
  assert.equal(isValidPin('12345'), false);
  assert.equal(isValidPin(''), false);
  assert.equal(isValidPin(null), false);
});
