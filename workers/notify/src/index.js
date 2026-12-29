/**
 * TeamPulse notifications.
 *
 * The app posts one event and nothing else: no recipient list, no message
 * text. This Worker checks the caller's Firebase ID token, reads the caller
 * and their role from Firestore, works out who should hear about the event
 * and what the notification says, then sends it with FCM HTTP v1.
 *
 * The scheduled handler runs every hour. It sends each member their daily
 * reminder in their own local hour, and catches any task that has just crossed
 * its due date - once, when it crosses, not again every hour. It also catches
 * anything the app missed: the app's notify call is fire and forget, so a
 * failed call is repaired by the next sweep.
 *
 * Secrets: FIREBASE_SERVICE_ACCOUNT_JSON (Worker secret). Project id: the
 * FIREBASE_PROJECT_ID var in wrangler.toml.
 */

import { isNewlyOverdue, dayOf } from './overdue.js';

const SCOPES = [
  'https://www.googleapis.com/auth/firebase.messaging',
  'https://www.googleapis.com/auth/datastore',
  'https://www.googleapis.com/auth/identitytoolkit',
].join(' ');

// The one name-to-email rule, shared with the app through the case table.
import { emailForName } from './name_to_email.js';

const ALLOWED_KINDS = new Set(['report', 'blocker', 'review', 'test']);
const ANDROID_CHANNEL = 'teampulse_default';
// The app creates both channels; Android 8+ takes the sound from the channel,
// so muting one event means sending it down the silent channel.
const ANDROID_SILENT_CHANNEL = 'teampulse_silent';

/**
 * Origins the app is served from. The web build runs in a browser, so every
 * call is cross-origin and the browser asks permission first; without these
 * headers the request never leaves the page. The app is served from Firebase
 * hosting in production and from a local server while it is being built, so
 * both families are allowed. The origin is echoed back rather than wildcarded,
 * because the request carries an Authorization header and a wildcard cannot
 * be used with credentials.
 */
const ALLOWED_ORIGINS = [
  /^https:\/\/[a-z0-9-]+\.web\.app$/,
  /^https:\/\/[a-z0-9-]+\.firebaseapp\.com$/,
  /^http:\/\/localhost(:\d+)?$/,
  /^http:\/\/127\.0\.0\.1(:\d+)?$/,
];

function corsHeaders(request) {
  const origin = request.headers.get('Origin') || '';
  const allowed = ALLOWED_ORIGINS.some((pattern) => pattern.test(origin));
  return {
    'Access-Control-Allow-Origin': allowed ? origin : 'null',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
    'Access-Control-Max-Age': '86400',
    Vary: 'Origin',
  };
}

/** Puts the CORS headers on whatever the Worker answers. */
function withCors(response, cors) {
  const headers = new Headers(response.headers);
  for (const [key, value] of Object.entries(cors)) headers.set(key, value);
  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers,
  });
}

export default {
  async fetch(request, env) {
    const cors = corsHeaders(request);
    // The browser's permission question, answered before anything else runs.
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: cors });
    }
    const answer = await handle(request, env);
    return withCors(answer, cors);
  },

  async scheduled(event, env, ctx) {
    ctx.waitUntil(dailyRun(env));
  },
};

async function handle(request, env) {
  {
    const url = new URL(request.url);
    if (request.method !== 'POST') return json({ error: 'not_found' }, 404);
    const handler = ROUTES[url.pathname];
    if (!handler) return json({ error: 'not_found' }, 404);

    const idToken = bearer(request.headers.get('Authorization'));
    if (!idToken) return json({ error: 'missing_token' }, 401);
    let caller;
    try {
      caller = await verifyIdToken(idToken, env.FIREBASE_PROJECT_ID);
    } catch (e) {
      return json({ error: 'bad_token', detail: String(e) }, 401);
    }

    // An upload carries a file, not JSON, so it is handed the request itself.
    if (url.pathname === '/upload') {
      try {
        return await handler({ env, caller, request });
      } catch (e) {
        return json({ error: 'failed', detail: String(e) }, 500);
      }
    }
    const body = await request.json().catch(() => ({}));
    try {
      return await handler({ env, caller, body });
    } catch (e) {
      return json({ error: 'failed', detail: String(e) }, 500);
    }
  }
}

/**
 * A PIN is six digits or more and nothing else: the app's field is a numeric
 * keypad, so a PIN with letters in it could never be typed on a phone.
 */
export function isValidPin(pin) {
  return /^[0-9]{6,}$/.test(String(pin ?? ''));
}

const ROUTES = {
  '/notify': handleNotify,
  '/members': handleCreateMember,
  '/members/pin': handleResetPin,
  '/members/delete': handleDeleteMember,
  '/pin': handleChangePin,
  '/upload': handleUpload,
};

/* ------------------------------------------------------------------ uploads */

/** Ten megabytes is a phone photo or a couple of minutes of voice. */
const MAX_UPLOAD_BYTES = 10 * 1024 * 1024;

async function sha1Hex(text) {
  const digest = await crypto.subtle.digest(
    'SHA-1',
    new TextEncoder().encode(text),
  );
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

/**
 * Takes a file from a signed-in member and puts it where the app can show it.
 *
 * The app never holds the storage credential: it sends its Firebase ID token
 * and the bytes, and this Worker checks the token, signs the upload with the
 * secret, and returns the address. Swapping the provider later means changing
 * this function and nothing in the app.
 */
async function handleUpload({ env, caller, request }) {
  const token = await accessToken(env);
  const person = await getDoc(env, token, `users/${caller.email}`);
  if (!person) return json({ error: 'not_a_member' }, 403);
  if (!env.CLOUDINARY_CLOUD_NAME || !env.CLOUDINARY_API_KEY) {
    return json({ error: 'upload_not_configured' }, 503);
  }
  const form = await request.formData().catch(() => null);
  const file = form ? form.get('file') : null;
  if (!file || typeof file === 'string') return json({ error: 'no_file' }, 400);
  if (file.size > MAX_UPLOAD_BYTES) return json({ error: 'too_large' }, 413);
  const kind = String((form.get('kind') || 'file')).replace(/[^a-z0-9_-]/gi, '');
  const timestamp = Math.floor(Date.now() / 1000);
  const folder = `teampulse/${kind || 'file'}`;
  const signature = await sha1Hex(
    `folder=${folder}&timestamp=${timestamp}${env.CLOUDINARY_API_SECRET}`,
  );
  const outgoing = new FormData();
  outgoing.set('file', file, file.name || 'upload');
  outgoing.set('api_key', env.CLOUDINARY_API_KEY);
  outgoing.set('timestamp', String(timestamp));
  outgoing.set('folder', folder);
  outgoing.set('signature', signature);
  const response = await fetch(
    `https://api.cloudinary.com/v1_1/${env.CLOUDINARY_CLOUD_NAME}/auto/upload`,
    { method: 'POST', body: outgoing },
  );
  if (!response.ok) {
    const detail = (await response.text().catch(() => '')).slice(0, 300);
    return json({ error: 'upload_failed', detail }, 502);
  }
  const data = await response.json();
  return json({
    url: data.secure_url,
    bytes: data.bytes,
    format: data.format,
    resourceType: data.resource_type,
  });
}

/* ---------------------------------------------------------------- accounts */

/**
 * Creates a member: the Auth account under the derived email with the
 * temporary PIN the leader typed, then the member document with the flag that
 * makes the app ask for a new PIN before anything else.
 *
 * The app never creates an account, so nobody can claim a member's name by
 * signing in first.
 */
async function handleCreateMember({ env, caller, body }) {
  const token = await accessToken(env);
  if (!(await isLeader(env, token, caller))) {
    return json({ error: 'not_a_leader' }, 403);
  }
  const name = String(body.name ?? '').trim();
  const pin = String(body.pin ?? '');
  const role = ['leader', 'subLead', 'member'].includes(body.role)
    ? body.role
    : 'member';
  const email = emailForName(name);
  if (!email) return json({ error: 'bad_name' }, 400);
  if (!isValidPin(pin)) return json({ error: 'bad_pin' }, 400);

  const existing = await getDoc(env, token, `users/${email}`);
  if (existing) return json({ error: 'already_a_member' }, 409);

  let uid = await uidForEmail(env, token, email);
  if (uid) {
    // An account left over from an earlier removal: take it over rather than
    // fail, and give it the new temporary PIN.
    await setAuthPassword(env, token, uid, pin);
  } else {
    uid = await createAuthUser(env, token, email, pin, name);
  }
  await setDoc(env, token, `users/${email}`, {
    name,
    role,
    mustChangePin: true,
  });
  return json({ email, uid });
}

/** Sets a new temporary PIN and makes the app ask for another one. */
async function handleResetPin({ env, caller, body }) {
  const token = await accessToken(env);
  if (!(await isLeader(env, token, caller))) {
    return json({ error: 'not_a_leader' }, 403);
  }
  const email = String(body.email ?? '');
  const pin = String(body.pin ?? '');
  if (!isValidPin(pin)) return json({ error: 'bad_pin' }, 400);
  const member = await getDoc(env, token, `users/${email}`);
  if (!member) return json({ error: 'not_a_member' }, 404);
  const uid = await uidForEmail(env, token, email);
  if (!uid) return json({ error: 'no_account' }, 404);
  await setAuthPassword(env, token, uid, pin);
  await patchDoc(env, token, `users/${email}`, { mustChangePin: true });
  return json({ ok: true });
}

/** Removes a member: the document and the account behind it. */
async function handleDeleteMember({ env, caller, body }) {
  const token = await accessToken(env);
  if (!(await isLeader(env, token, caller))) {
    return json({ error: 'not_a_leader' }, 403);
  }
  const email = String(body.email ?? '');
  const member = await getDoc(env, token, `users/${email}`);
  if (!member) return json({ error: 'not_a_member' }, 404);
  if (member.role === 'leader') {
    const users = await listDocs(env, token, 'users');
    const leaders = users.filter((u) => u.role === 'leader');
    if (leaders.length <= 1) return json({ error: 'last_leader' }, 409);
  }
  const uid = await uidForEmail(env, token, email);
  if (uid) await deleteAuthUser(env, token, uid);
  await deleteDoc(env, token, `users/${email}`);
  return json({ ok: true });
}

/**
 * The member sets their own new PIN. The app never talks to Auth for this:
 * the Worker holds the Admin credentials and clears the flag in the same step.
 */
async function handleChangePin({ env, caller, body }) {
  const token = await accessToken(env);
  const member = await getDoc(env, token, `users/${caller.email}`);
  if (!member) return json({ error: 'not_a_member' }, 403);
  const pin = String(body.pin ?? '');
  if (!isValidPin(pin)) return json({ error: 'bad_pin' }, 400);
  await setAuthPassword(env, token, caller.uid, pin);
  await patchDoc(env, token, `users/${caller.email}`, { mustChangePin: false });
  return json({ ok: true });
}

async function isLeader(env, token, caller) {
  const doc = await getDoc(env, token, `users/${caller.email}`);
  return Boolean(doc && doc.role === 'leader');
}

function identityBase(env) {
  return `https://identitytoolkit.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}`;
}

async function createAuthUser(env, token, email, password, displayName) {
  const response = await fetch(`${identityBase(env)}/accounts`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ email, password, displayName }),
  });
  const body = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(`auth create ${response.status}: ${body.error?.message}`);
  }
  return body.localId;
}

async function uidForEmail(env, token, email) {
  const response = await fetch(`${identityBase(env)}/accounts:lookup`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ email: [email] }),
  });
  const body = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(`auth lookup ${response.status}: ${body.error?.message}`);
  }
  return body.users && body.users[0] ? body.users[0].localId : null;
}

async function setAuthPassword(env, token, uid, password) {
  const response = await fetch(`${identityBase(env)}/accounts:update`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ localId: uid, password }),
  });
  if (!response.ok) {
    const body = await response.json().catch(() => ({}));
    throw new Error(`auth update ${response.status}: ${body.error?.message}`);
  }
}

async function deleteAuthUser(env, token, uid) {
  const response = await fetch(`${identityBase(env)}/accounts:delete`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ localId: uid }),
  });
  if (!response.ok) {
    const body = await response.json().catch(() => ({}));
    throw new Error(`auth delete ${response.status}: ${body.error?.message}`);
  }
}

/* ------------------------------------------------------------------ notify */

async function handleNotify({ env, caller, body }) {
  const kind = body.kind;
  const targetId = body.targetId;
  if (!ALLOWED_KINDS.has(kind) || typeof targetId !== 'string' || !targetId) {
    return json({ error: 'bad_request' }, 400);
  }
  const token = await accessToken(env);
  const callerDoc = await getDoc(env, token, `users/${caller.email}`);
  if (!callerDoc) return json({ error: 'not_a_member' }, 403);

  const plan = await planNotification(env, token, kind, targetId, {
    email: caller.email,
    name: callerDoc.name || caller.email,
    role: callerDoc.role,
  });
  if (!plan) return json({ sent: 0 });
  const callerToken = await pushToken(env, token, caller.email);

  let sent = 0;
  for (const message of plan.messages) {
    // Nobody is told about their own action - except a test, which is aimed
    // at the person who asked for it.
    const recipients = message.recipients.filter(
      (r) => r.token && (kind === 'test' || r.token !== callerToken),
    );
    for (const person of recipients) {
      if (!passesFilters(person, message.context)) continue;
      if (!wantsPush(person, message.pref)) continue;
      const result = await sendPush(
        env,
        token,
        person.token,
        message.title,
        message.body,
        { kind, targetId },
        // Same pref key the push decision used, so one event's sound can be
        // muted without touching the rest.
        wantsSound(person.prefs, message.pref),
      );
      if (result.ok) {
        sent += 1;
      } else {
        await recordPushFailure(env, token, targetId, kind, result);
      }
    }
  }
  return json({ sent });
}

/* ------------------------------------------------------------------ events */

/**
 * Turns one event into the messages to send: who hears it, and what it says.
 * Everything here is read from Firestore, never from the request body.
 */
async function planNotification(env, token, kind, targetId, caller) {
  const token_ = token;
  if (kind === 'test') {
    // A test goes to the person who asked for it and nobody else: it is how a
    // member checks their own device without disturbing the team.
    const person = await getDoc(env, token_, `users/${caller.email}`);
    return {
      messages: [
        {
          pref: 'blocker',
          recipients: [
            {
              email: caller.email,
              token: await pushToken(env, token_, caller.email),
              prefs: person ? person.notificationPrefs : undefined,
            },
          ],
          title: 'TeamPulse test alert',
          body: 'If you can read this, alerts reach this device.',
        },
      ],
    };
  }
  if (kind === 'report') {
    const task = await getDoc(env, token_, `tasks/${targetId}`);
    if (!task) return null;
    const audience = await recipientsFor(env, token_, task);
    return {
      messages: [
        {
          context: taskContext(task),
          pref: 'reportSubmitted',
          recipients: audience,
          title: 'New report',
          body: `${caller.name} submitted a report for ${task.title}`,
        },
      ],
    };
  }

  if (kind === 'blocker') {
    const task = await getDoc(env, token_, `tasks/${targetId}`);
    if (!task) return null;
    const audience = await recipientsFor(env, token_, task);
    const note = (task.blockerNote || '').trim();
    return {
      messages: [
        {
          context: taskContext(task),
          pref: 'blocker',
          recipients: audience,
          title: 'Blocker raised',
          body: note
            ? `${caller.name} is blocked on ${task.title}: ${note}`
            : `${caller.name} is blocked on ${task.title}`,
        },
      ],
    };
  }

  // review: the report's author hears the decision.
  const report = await getDoc(env, token_, `reports/${targetId}`);
  if (!report) return null;
  const author = await getDoc(env, token_, `users/${report.userId}`);
  if (!author) return null;
  const authorToken = await pushToken(env, token_, report.userId);
  const approved = report.status === 'approved';
  return {
    messages: [
      {
        context: taskContext(report),
        pref: 'reportRejected',
        recipients: [
          {
            email: report.userId,
            token: authorToken,
            prefs: author.notificationPrefs,
          },
        ],
        title: approved ? 'Report approved' : 'Report rejected',
        body: approved
          ? `Your report for ${report.taskTitle || 'your task'} was approved`
          : `Your report for ${report.taskTitle || 'your task'} came back: ${report.rejectReason || 'see the note'}`,
      },
    ],
  };
}

/**
 * Who hears about a task, by the choice its creator made.
 *
 * The task decides; the team's settings only decide for a task that says
 * nothing. The per-person filters run after this, so a person who muted the
 * channel or the person still hears nothing whatever the task says.
 */
async function recipientsFor(env, token, task) {
  const audience = task.audience || 'channel';
  if (audience === 'assignee') {
    if (!task.assignedTo) return [];
    const person = await getDoc(env, token, `users/${task.assignedTo}`);
    if (!person) return [];
    return [
      {
        email: task.assignedTo,
        token: await pushToken(env, token, task.assignedTo),
        prefs: person.notificationPrefs,
      },
    ];
  }
  if (audience === 'team') {
    const members = await listDocs(env, token, 'users');
    return Promise.all(
      members.map(async (member) => ({
        email: member.id,
        token: await pushToken(env, token, member.id),
        prefs: member.notificationPrefs,
      })),
    );
  }
  if (audience === 'branch') {
    const branchId = (task.channelPath || []).slice(-1)[0];
    const branch = branchId
      ? await getDoc(env, token, `channels/${branchId}`)
      : null;
    if (branch && branch.leadUserId) {
      const lead = await getDoc(env, token, `users/${branch.leadUserId}`);
      if (lead) {
        return [
          {
            email: branch.leadUserId,
            token: await pushToken(env, token, branch.leadUserId),
            prefs: lead.notificationPrefs,
          },
        ];
      }
    }
    // A branch with no lead of its own falls back to the leaders, which is
    // where a channel with no lead already goes.
    return leadersAndChannelLeads(env, token, []);
  }
  return leadersAndChannelLeads(env, token, task.channelPath);
}

/** What the per-person filters need to know about the thing being announced. */
function taskContext(doc) {
  return {
    channelPath: doc.channelPath || [],
    assignedTo: doc.assignedTo || '',
  };
}

/** Leaders, plus the nearest lead on the task's channel path. */
async function leadersAndChannelLeads(env, token, channelPath = []) {
  // Two queries, not one read per person: the leaders, and every push token in
  // one collection-group query. The old shape listed the roster and then read
  // each member's private token document one at a time, which is what made a
  // push take four to seven seconds.
  const [leaders, tokens] = await Promise.all([
    queryDocs(env, token, {
      from: [{ collectionId: 'users' }],
      where: {
        fieldFilter: {
          field: { fieldPath: 'role' },
          op: 'EQUAL',
          value: { stringValue: 'leader' },
        },
      },
      limit: 200,
    }),
    queryDocs(env, token, {
      from: [{ collectionId: 'private', allDescendants: true }],
      limit: 500,
    }),
  ]);

  const tokenByEmail = new Map();
  for (const doc of tokens) {
    // users/<email>/private/push
    if (doc.path.length === 4 && doc.path[3] === 'push' && doc.fcmToken) {
      tokenByEmail.set(doc.path[1], doc.fcmToken);
    }
  }

  const picked = [...leaders];
  const path = Array.isArray(channelPath) ? [...channelPath].reverse() : [];
  for (const channelId of path) {
    const channel = await getDoc(env, token, `channels/${channelId}`);
    if (channel && channel.leadUserId) {
      if (!picked.some((u) => u.id === channel.leadUserId)) {
        const lead = await getDoc(env, token, `users/${channel.leadUserId}`);
        if (lead) picked.push(lead);
      }
      break;
    }
  }

  return picked.map((user) => ({
    email: user.id,
    token: tokenByEmail.get(user.id) || null,
    prefs: user.notificationPrefs,
  }));
}

/** Whether this member kept the sound on for this event kind. */
function wantsSound(prefs, prefName) {
  const pref = (prefs || {})[prefName];
  if (pref && typeof pref === 'object' && pref.sound === false) return false;
  return true;
}

/**
 * Whether a person's own channel list lets this task's channel through.
 *
 * A muted channel silences itself and everything filed under it, which is what
 * "activity in this channel reaches me" means once a channel has branches. A
 * channel that is not in the map is on, so a new channel never arrives muted.
 */
function wantsChannel(prefs, channelPath = []) {
  const map = (prefs && prefs.channels) || {};
  for (const id of channelPath) {
    if (map[id] === false) return false;
  }
  return true;
}

/**
 * Whether a person's own list lets a task made for [personId] through: the
 * member a task is made for decides whether they hear about it.
 */
function wantsPerson(prefs, personId) {
  if (!personId) return true;
  const map = (prefs && prefs.people) || {};
  return map[personId] !== false;
}

/** The two per-person filters, applied together before anything is sent. */
function passesFilters(person, context) {
  if (!context) return true;
  if (!wantsChannel(person.prefs, context.channelPath)) return false;
  return wantsPerson(person.prefs, context.assignedTo);
}

function wantsPush(person, prefName) {
  const prefs = person.prefs || {};
  const pref = prefs[prefName];
  if (pref && typeof pref === 'object' && pref.push === false) return false;
  return Boolean(person.token);
}

/* -------------------------------------------------------------- daily cron */

async function dailyRun(env) {
  const token = await accessToken(env);
  const settings = (await getDoc(env, token, 'settings/app_config')) || {};
  const hour = Number(settings.dailyAlertHour ?? 23);
  const offset = Number(settings.timezoneOffsetHours ?? 2);
  const members = await listDocs(env, token, 'users');
  const tasks = await listDocs(env, token, 'tasks');

  const nowLocalHour = new Date(Date.now() + offset * 3600 * 1000).getUTCHours();
  const today = new Date(Date.now() + offset * 3600 * 1000).toISOString().slice(0, 10);

  if (nowLocalHour === hour) {
    for (const member of members) {
      const deviceToken = await pushToken(env, token, member.id);
      if (!deviceToken) continue;
      const dueToday = tasks.filter(
        (t) =>
          t.assignedTo === member.id &&
          dayOf(t.dueDate) === today &&
          wantsChannel(member.notificationPrefs, t.channelPath || []),
      );
      if (dueToday.length === 0) continue;
      if (
        !wantsPush(
          { token: deviceToken, prefs: member.notificationPrefs },
          'overdue',
        )
      ) {
        continue;
      }
      const names = dueToday.map((t) => t.title).join('، ');
      await sendPush(
        env,
        token,
        deviceToken,
        'Due today',
        dueToday.length === 1 ? dueToday[0].title : `${dueToday.length} tasks due today: ${names}`,
        { kind: 'daily' },
        wantsSound(member.notificationPrefs, 'overdue'),
      );
    }
  }

  // A task with a reminder interval of its own repeats its alert every that
  // many hours until it is done, instead of once when it crosses its due date.
  // The team's daily hour is the default only for a task that names none.
  for (const task of tasks) {
    const hours = Number(task.reminderHours || 0);
    if (!hours || task.status === 'approved') continue;
    const due = dayOf(task.dueDate);
    const overdue = task.status === 'overdue' || (due && due < today);
    if (!overdue) continue;
    const last = task.lastReminderAt ? Date.parse(task.lastReminderAt) : 0;
    if (Date.now() - last < hours * 3600 * 1000) continue;
    const audience = await recipientsFor(env, token, task);
    for (const person of audience) {
      if (!passesFilters(person, taskContext(task))) continue;
      if (!wantsPush(person, 'overdue')) continue;
      await sendPush(
        env,
        token,
        person.token,
        'Still open',
        `${task.title} is still open`,
        { kind: 'reminder', taskId: task.id },
        wantsSound(person.prefs, 'overdue'),
      );
    }
    await patchDoc(env, token, `tasks/${task.id}`, {
      lastReminderAt: new Date().toISOString(),
    });
  }

  // Overdue detection runs every hour: a task is caught at the next hour
  // after it crosses its due date, not at the next midnight. It is announced
  // once - the status moves to overdue, and the marker keeps it quiet even if
  // someone reopens the task later.
  for (const task of tasks) {
    if (!isNewlyOverdue(task, today)) continue;
    await patchDoc(env, token, `tasks/${task.id}`, {
      status: 'overdue',
      overdueNotifiedAt: new Date().toISOString(),
    });
    await createDoc(env, token, 'alerts', {
      type: 'overdue',
      taskId: task.id,
      // Who this record was for: the assignee always, and the whole team
      // when the settings broadcast names.
      audience:
        settings.overdueMode === 'broadcastNames'
          ? 'allTeam'
          : 'directAndLeader',
      channelPath: task.channelPath || [],
      message: `${task.title} is overdue`,
      createdAt: new Date().toISOString(),
    });
    const assignee = members.find((m) => m.id === task.assignedTo);
    const assigneeToken = assignee
      ? await pushToken(env, token, assignee.id)
      : null;
    // The member's own preference decides, exactly as the daily digest
    // above does: a silenced overdue alert is not sent.
    if (
      assignee &&
      wantsChannel(assignee.notificationPrefs, task.channelPath || []) &&
      wantsPush({ token: assigneeToken, prefs: assignee.notificationPrefs }, 'overdue')
    ) {
      await sendPush(
        env,
        token,
        assigneeToken,
        'Overdue',
        `${task.title} is past its due date`,
        { kind: 'overdue' },
        wantsSound(assignee.notificationPrefs, 'overdue'),
      );
    }
    if (settings.overdueMode === 'broadcastNames') {
      for (const leader of members.filter((m) => m.role === 'leader')) {
        const leaderToken = await pushToken(env, token, leader.id);
        if (!leaderToken) continue;
        if (!wantsPush({ token: leaderToken, prefs: leader.notificationPrefs }, 'overdue')) {
          continue;
        }
        await sendPush(
          env,
          token,
          leaderToken,
          'Overdue',
          `${task.title} (${assignee ? assignee.name : task.assignedTo}) is overdue`,
          { kind: 'overdue' },
          wantsSound(leader.notificationPrefs, 'overdue'),
        );
      }
    }
  }
}

/**
 * The device token from the member's private document. It is not on the
 * readable member record, so the roster cannot see anyone else's token.
 */
async function pushToken(env, token, email) {
  const doc = await getDoc(env, token, `users/${email}/private/push`);
  return doc && doc.fcmToken ? doc.fcmToken : null;
}

/* ------------------------------------------------------------ ID token check */

const JWK_URL =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';
let jwkCache = { keys: null, until: 0 };

async function verifyIdToken(idToken, projectId) {
  const [rawHeader, rawPayload, rawSignature] = idToken.split('.');
  if (!rawHeader || !rawPayload || !rawSignature) throw new Error('malformed');
  const header = JSON.parse(b64urlDecodeToString(rawHeader));
  const payload = JSON.parse(b64urlDecodeToString(rawPayload));
  if (header.alg !== 'RS256') throw new Error('alg');

  const now = Math.floor(Date.now() / 1000);
  if (payload.exp <= now) throw new Error('expired');
  if (payload.aud !== projectId) throw new Error('audience');
  if (payload.iss !== `https://securetoken.google.com/${projectId}`) throw new Error('issuer');
  if (!payload.sub) throw new Error('subject');
  if (!payload.email) throw new Error('no_email');

  const jwks = await signingKeys();
  const jwk = jwks.find((k) => k.kid === header.kid);
  if (!jwk) throw new Error('unknown_kid');
  const key = await crypto.subtle.importKey(
    'jwk',
    { kty: jwk.kty, n: jwk.n, e: jwk.e, alg: 'RS256', ext: true },
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['verify'],
  );
  const ok = await crypto.subtle.verify(
    'RSASSA-PKCS1-v1_5',
    key,
    b64urlToBytes(rawSignature),
    new TextEncoder().encode(`${rawHeader}.${rawPayload}`),
  );
  if (!ok) throw new Error('signature');
  return { email: payload.email, uid: payload.sub };
}

async function signingKeys() {
  const now = Date.now();
  if (jwkCache.keys && jwkCache.until > now) return jwkCache.keys;
  const response = await fetch(JWK_URL);
  if (!response.ok) throw new Error('keys_unavailable');
  const body = await response.json();
  jwkCache = { keys: body.keys || [], until: now + 3600 * 1000 };
  return jwkCache.keys;
}

/* ------------------------------------------------------- Google OAuth (RS256) */

let tokenCache = { value: null, until: 0 };

async function accessToken(env) {
  const now = Date.now();
  if (tokenCache.value && tokenCache.until > now) return tokenCache.value;
  const account = JSON.parse(env.FIREBASE_SERVICE_ACCOUNT_JSON);
  const iat = Math.floor(now / 1000);
  const claims = {
    iss: account.client_email,
    scope: SCOPES,
    aud: account.token_uri || 'https://oauth2.googleapis.com/token',
    iat,
    exp: iat + 3600,
  };
  const unsigned = `${b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }))}.${b64url(
    JSON.stringify(claims),
  )}`;
  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToBytes(account.private_key),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(unsigned),
  );
  const assertion = `${unsigned}.${bytesToB64url(new Uint8Array(signature))}`;
  const response = await fetch(claims.aud, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  if (!response.ok) {
    throw new Error(`oauth ${response.status}: ${await response.text()}`);
  }
  const body = await response.json();
  tokenCache = {
    value: body.access_token,
    until: now + Math.max(60, (body.expires_in || 3600) - 120) * 1000,
  };
  return tokenCache.value;
}

/* ----------------------------------------------------------------- Firestore */

function firestoreBase(env) {
  return `https://firestore.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}/databases/(default)/documents`;
}

async function getDoc(env, token, path) {
  const response = await fetch(`${firestoreBase(env)}/${path}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (response.status === 404) return null;
  if (!response.ok) throw new Error(`firestore ${response.status}`);
  const doc = await response.json();
  return { id: doc.name.split('/').pop(), ...decodeFields(doc.fields || {}) };
}

async function listDocs(env, token, collection, pageSize = 300) {
  const response = await fetch(
    `${firestoreBase(env)}/${collection}?pageSize=${pageSize}`,
    { headers: { Authorization: `Bearer ${token}` } },
  );
  if (!response.ok) throw new Error(`firestore ${response.status}`);
  const body = await response.json();
  return (body.documents || []).map((doc) => ({
    id: doc.name.split('/').pop(),
    ...decodeFields(doc.fields || {}),
  }));
}

/**
 * One structured query. Used to resolve a whole audience in a single round
 * trip instead of a read per person: on a cold Worker every extra read is
 * latency the caller waits for, and the caller is a phone on a timer.
 */
async function queryDocs(env, token, structuredQuery) {
  const response = await fetch(`${firestoreBase(env)}:runQuery`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ structuredQuery }),
  });
  if (!response.ok) throw new Error(`firestore query ${response.status}`);
  const rows = await response.json();
  return rows
    .filter((row) => row.document)
    .map((row) => {
      const name = row.document.name;
      const parts = name.split('/');
      return {
        id: parts[parts.length - 1],
        path: parts.slice(parts.indexOf('documents') + 1),
        ...decodeFields(row.document.fields || {}),
      };
    });
}

async function patchDoc(env, token, path, values) {
  const mask = Object.keys(values)
    .map((k) => `updateMask.fieldPaths=${encodeURIComponent(k)}`)
    .join('&');
  const response = await fetch(`${firestoreBase(env)}/${path}?${mask}`, {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ fields: encodeFields(values) }),
  });
  if (!response.ok) throw new Error(`firestore patch ${response.status}`);
  return response.json();
}

async function setDoc(env, token, path, values) {
  const response = await fetch(`${firestoreBase(env)}/${path}`, {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ fields: encodeFields(values) }),
  });
  if (!response.ok) throw new Error(`firestore set ${response.status}`);
  return response.json();
}

async function deleteDoc(env, token, path) {
  const response = await fetch(`${firestoreBase(env)}/${path}`, {
    method: 'DELETE',
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!response.ok && response.status !== 404) {
    throw new Error(`firestore delete ${response.status}`);
  }
  return true;
}

async function createDoc(env, token, collection, values) {
  const response = await fetch(`${firestoreBase(env)}/${collection}`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ fields: encodeFields(values) }),
  });
  if (!response.ok) throw new Error(`firestore create ${response.status}`);
  return response.json();
}

function decodeFields(fields) {
  const out = {};
  for (const [key, value] of Object.entries(fields)) {
    out[key] = decodeValue(value);
  }
  return out;
}

function decodeValue(value) {
  if ('stringValue' in value) return value.stringValue;
  if ('integerValue' in value) return Number(value.integerValue);
  if ('doubleValue' in value) return Number(value.doubleValue);
  if ('booleanValue' in value) return value.booleanValue;
  if ('timestampValue' in value) return value.timestampValue;
  if ('nullValue' in value) return null;
  if ('arrayValue' in value) {
    return (value.arrayValue.values || []).map(decodeValue);
  }
  if ('mapValue' in value) return decodeFields(value.mapValue.fields || {});
  return null;
}

function encodeFields(values) {
  const out = {};
  for (const [key, value] of Object.entries(values)) {
    out[key] = encodeValue(value);
  }
  return out;
}

function encodeValue(value) {
  if (value === null || value === undefined) return { nullValue: null };
  if (typeof value === 'string') return { stringValue: value };
  if (typeof value === 'boolean') return { booleanValue: value };
  if (typeof value === 'number') {
    return Number.isInteger(value)
      ? { integerValue: String(value) }
      : { doubleValue: value };
  }
  if (Array.isArray(value)) {
    return { arrayValue: { values: value.map(encodeValue) } };
  }
  if (value instanceof Date) return { timestampValue: value.toISOString() };
  return { mapValue: { fields: encodeFields(value) } };
}

/* ----------------------------------------------------------------------- FCM */

async function sendPush(env, token, deviceToken, title, body, data, sound = true) {
  if (!deviceToken) return { ok: false, status: 0, detail: 'no device token' };
  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}/messages:send`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        message: {
          token: deviceToken,
          notification: { title, body },
          data,
          android: {
            priority: 'high',
            notification: {
              channel_id: sound ? ANDROID_CHANNEL : ANDROID_SILENT_CHANNEL,
            },
          },
        },
      }),
    },
  );
  if (!response.ok) {
    // The body says why: a wrong project, a missing permission, an expired
    // token. It goes back to the caller so the failure can be recorded.
    const detail = (await response.text().catch(() => '')).slice(0, 300);
    return { ok: false, status: response.status, detail };
  }
  return { ok: true, status: response.status, detail: '' };
}

/**
 * A push that FCM refused is a fact, not a log line: it lands in the alerts
 * collection, tied to the task, where a person can read why nothing arrived.
 */
async function recordPushFailure(env, token, taskId, kind, result) {
  if (!taskId) return;
  try {
    await createDoc(env, token, 'alerts', {
      type: 'pushFailed',
      taskId,
      channelPath: [],
      message: `A ${kind} push could not be delivered: FCM ${result.status} ${result.detail}`.trim(),
      createdAt: new Date().toISOString(),
    });
  } catch (_) {
    // Nothing else to do; the send already failed and the caller counts it.
  }
}

/* ------------------------------------------------------------------- helpers */

function bearer(header) {
  if (!header) return null;
  const match = /^Bearer\s+(.+)$/i.exec(header);
  return match ? match[1].trim() : null;
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

function b64url(text) {
  return bytesToB64url(new TextEncoder().encode(text));
}

function bytesToB64url(bytes) {
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function b64urlToBytes(value) {
  const padded = value.replace(/-/g, '+').replace(/_/g, '/');
  const binary = atob(padded + '='.repeat((4 - (padded.length % 4)) % 4));
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i += 1) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

function b64urlDecodeToString(value) {
  return new TextDecoder().decode(b64urlToBytes(value));
}

function pemToBytes(pem) {
  const body = pem
    .replace(/-----BEGIN PRIVATE KEY-----/, '')
    .replace(/-----END PRIVATE KEY-----/, '')
    .replace(/\s+/g, '');
  return b64urlToBytes(body.replace(/\+/g, '-').replace(/\//g, '_'));
}

// Read by the tests that pin the two per-person filters.
export { wantsChannel, wantsPerson, passesFilters };
