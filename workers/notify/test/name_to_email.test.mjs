import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';

import { emailForName } from '../src/name_to_email.js';

const cases = JSON.parse(
  readFileSync(new URL('../../../shared/name_to_email_cases.json', import.meta.url)),
);

test('the shared table holds', () => {
  for (const { name, email } of cases) {
    assert.equal(emailForName(name), email, `name: ${JSON.stringify(name)}`);
  }
});
