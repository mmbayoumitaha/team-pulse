/**
 * Runs the deployed Worker source with the network stubbed, to show what the
 * per-person filters do to a real /notify call: who gets a push when nobody
 * has muted anything, and who drops out once a channel or a person is muted.
 *
 * Nothing here touches the live project: Firestore and FCM are answered from
 * the tables below, so no real member is written to and no real push is sent.
 */
import crypto from 'node:crypto';

import worker from '../src/index.js';

const PROJECT = 'teampulse-bde39';
const CALLER = 'qa.leader@teampulse.app';

const people = {
  'amr@teampulse.app': { name: 'Amr', role: 'leader', prefs: {} },
  'mona@teampulse.app': { name: 'Mona', role: 'leader', prefs: {} },
  [CALLER]: { name: 'QA', role: 'leader', prefs: {} },
  'lead@teampulse.app': { name: 'Lead', role: 'subLead', prefs: {} },
};
const tokens = {
  'amr@teampulse.app': 'token-amr',
  'mona@teampulse.app': 'token-mona',
  [CALLER]: 'token-caller',
  'lead@teampulse.app': 'token-lead',
};
const task = {
  title: 'Ship the Control screen',
  channelPath: ['control', 'pcb'],
  assignedTo: 'mona@teampulse.app',
  blockerNote: 'waiting on the deploy',
};
const channels = { control: { leadUserId: '' }, pcb: { leadUserId: 'lead@teampulse.app' } };

const pushes = [];
const errors = [];
const realError = console.error.bind(console);
console.error = (...args) => {
  errors.push(args.map(String).join(' '));
};

function fields(obj) {
  const out = {};
  for (const [key, value] of Object.entries(obj)) {
    if (typeof value === 'string') out[key] = { stringValue: value };
    else if (typeof value === 'boolean') out[key] = { booleanValue: value };
    else if (Array.isArray(value)) {
      out[key] = { arrayValue: { values: value.map((v) => ({ stringValue: v })) } };
    } else if (value && typeof value === 'object') {
      out[key] = { mapValue: { fields: fields(value) } };
    }
  }
  return out;
}

function doc(name, data) {
  return { name: `projects/${PROJECT}/databases/(default)/documents/${name}`, fields: fields(data) };
}

const { privateKey, publicKey } = crypto.generateKeyPairSync('rsa', { modulusLength: 2048 });
const jwk = { ...publicKey.export({ format: 'jwk' }), kid: 'k1', alg: 'RS256', use: 'sig' };
const serviceAccount = {
  client_email: 'worker@teampulse-bde39.iam.gserviceaccount.com',
  private_key: privateKey.export({ format: 'pem', type: 'pkcs8' }),
  token_uri: 'https://oauth2.googleapis.com/token',
};

const b64 = (obj) => Buffer.from(JSON.stringify(obj)).toString('base64url');
const now = Math.floor(Date.now() / 1000);
const header = b64({ alg: 'RS256', kid: 'k1', typ: 'JWT' });
const payload = b64({
  aud: PROJECT,
  iss: `https://securetoken.google.com/${PROJECT}`,
  sub: CALLER,
  email: CALLER,
  exp: now + 3600,
  iat: now,
});
// Signed for real: the Worker checks the signature against the stubbed JWKS.
const signature = crypto
  .sign('RSA-SHA256', Buffer.from(`${header}.${payload}`), privateKey)
  .toString('base64url');
const idToken = `${header}.${payload}.${signature}`;

globalThis.fetch = async (url, init = {}) => {
  const u = String(url);
  // The OAuth exchange posts a form, everything else posts JSON.
  const raw = init.body ? String(init.body) : '';
  const body = raw.trim().startsWith('{') ? JSON.parse(raw) : null;
  if (u.includes('jwk/securetoken')) return json({ keys: [jwk] });
  if (u.startsWith('https://oauth2.googleapis.com/token')) {
    return json({ access_token: 'sa-access-token', expires_in: 3600 });
  }
  if (u.endsWith(':runQuery')) {
    const from = body.structuredQuery.from[0];
    if (from.collectionId === 'users') {
      return json(
        Object.entries(people)
          .filter(([, p]) => p.role === 'leader')
          .map(([id, p]) => ({
            document: doc(`users/${id}`, { ...p, notificationPrefs: p.prefs }),
          })),
      );
    }
    return json(
      Object.entries(tokens).map(([email, token]) => ({
        document: doc(`users/${email}/private/push`, { fcmToken: token }),
      })),
    );
  }
  if (/\/documents\/users(\?|$)/.test(u)) {
    return json({
      documents: Object.entries(people).map(([id, p]) =>
        doc(`users/${id}`, { ...p, notificationPrefs: p.prefs }),
      ),
    });
  }
  if (u.includes('/documents/users/')) {
    const rest = u.split('/documents/')[1];
    if (rest.endsWith('/private/push')) {
      const email = rest.split('/')[1];
      return tokens[email] ? json(doc(rest, { fcmToken: tokens[email] })) : notFound();
    }
    const id = rest.replace(/^users\//, '');
    const person = people[id];
    return person ? json(doc(rest, { ...person, notificationPrefs: person.prefs })) : notFound();
  }
  if (u.includes('/documents/tasks/')) return json(doc('tasks/t1', task));
  if (u.includes('/documents/channels/')) {
    const id = u.split('/documents/channels/')[1];
    return channels[id] ? json(doc(`channels/${id}`, channels[id])) : notFound();
  }
  if (u.includes('messages:send')) {
    pushes.push(body.message.token);
    return json({ name: 'projects/x/messages/1' });
  }
  throw new Error(`unstubbed ${u}`);
};

function json(body, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });
}
function notFound() {
  return new Response('{}', { status: 404 });
}

const env = { FIREBASE_PROJECT_ID: PROJECT, FIREBASE_SERVICE_ACCOUNT_JSON: JSON.stringify(serviceAccount) };

async function blocker() {
  pushes.length = 0;
  const response = await worker.fetch(
    new Request('https://worker/notify', {
      method: 'POST',
      headers: { Authorization: `Bearer ${idToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ kind: 'blocker', targetId: 't1' }),
    }),
    env,
  );
  const text = await response.text();
  let result = {};
  try {
    result = JSON.parse(text);
  } catch {
    result = { raw: text };
  }
  return {
    status: response.status,
    sent: result.sent,
    error: result.error,
    detail: result.detail,
    tokens: [...pushes].sort(),
    why: errors.slice(-1)[0],
  };
}

const before = await blocker();
console.log('nobody muted, team default audience:', JSON.stringify(before));

task.audience = 'assignee';
console.log('audience: the person it is for:', JSON.stringify(await blocker()));

task.audience = 'team';
console.log('audience: the whole team:', JSON.stringify(await blocker()));

task.audience = 'branch';
console.log('audience: its branch:', JSON.stringify(await blocker()));

task.audience = undefined;

people['amr@teampulse.app'].prefs = { channels: { pcb: false } };
const channelMuted = await blocker();
console.log('amr muted the pcb channel:', JSON.stringify(channelMuted));

people['amr@teampulse.app'].prefs = {};
people['mona@teampulse.app'].prefs = { people: { 'mona@teampulse.app': false } };
const personMuted = await blocker();
console.log('mona muted her own new tasks:', JSON.stringify(personMuted));
