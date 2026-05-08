/**
 * Migrates Firestore to the merged schema:
 *   - Deletes the entire `businesses` collection
 *   - Upserts `rooms` with business fields merged in
 *
 * Run with: node scripts/seed_wireframe_venues.js
 */

const https = require('https');
const fs = require('fs');
const path = require('path');

const PROJECT_ID = 'crowdj-spm26';
const CONFIG_PATH = path.join(
  process.env.USERPROFILE || process.env.HOME,
  '.config/configstore/firebase-tools.json'
);

const { execSync } = require('child_process');

function getToken() {
  try {
    execSync('firebase projects:list --json', { stdio: 'ignore' });
  } catch (_) {}
  const config = JSON.parse(fs.readFileSync(CONFIG_PATH, 'utf8'));
  const token = config.tokens?.access_token;
  if (!token) throw new Error('No access token found. Run: firebase login');
  return token;
}

// ---------------------------------------------------------------------------
// Rooms — business fields merged in
// ---------------------------------------------------------------------------

const rooms = [
  {
    roomId: 'room-bean42',
    name: 'The Cozy Bean',
    ownerId: 'biz-cozybean',
    roomCode: 'BEAN42',
    status: 'open',
    mode: 'cafe',
    type: 'cafe',
    address: '12 Grafton Street, Dublin 2',
    website: 'https://thecozybear.ie',
    socialLinks: { instagram: '@thecozybear', facebook: 'TheCozyCafe' },
    vibe: 'chill',
    allowExplicit: false,
    spotifyQueueMode: 'open',
  },
  {
    roomId: 'room-iron77',
    name: 'Iron Pulse Gym',
    ownerId: 'biz-ironpulse',
    roomCode: 'IRON77',
    status: 'open',
    mode: 'gym',
    type: 'gym',
    address: '45 Pearse Street, Dublin 2',
    website: 'https://ironpulsegym.ie',
    socialLinks: { instagram: '@ironpulsegym', facebook: 'IronPulseGym' },
    vibe: 'energetic',
    allowExplicit: true,
    spotifyQueueMode: 'open',
  },
  {
    roomId: 'room-bus101',
    name: 'City Express Bus',
    ownerId: 'biz-cityexpress',
    roomCode: 'BUS101',
    status: 'open',
    mode: 'travel',
    type: 'travel',
    address: 'Central Station, Dublin 1',
    website: 'https://cityexpress.ie',
    socialLinks: { instagram: '@cityexpressbus' },
    vibe: 'chill',
    allowExplicit: false,
    maxSuggestionsPerUser: 2,
    spotifyQueueMode: 'open',
  },
  {
    roomId: 'room-sam25',
    name: "Sam's Birthday Bash",
    ownerId: 'user-sam',
    roomCode: 'SAM25',
    status: 'open',
    eventTitle: "Sam's Birthday Bash",
    description: 'A private birthday party with crowd-voted music!',
    startTime: '2026-05-10T19:00:00.000Z',
    endTime: '2026-05-10T23:00:00.000Z',
    ticketPrice: null,
    maxCapacity: 50,
  },
];

// ---------------------------------------------------------------------------
// Firestore helpers
// ---------------------------------------------------------------------------

function toFirestoreValue(value) {
  if (value === null || value === undefined) return { nullValue: null };
  if (typeof value === 'boolean') return { booleanValue: value };
  if (typeof value === 'number') {
    return Number.isInteger(value)
      ? { integerValue: value }
      : { doubleValue: value };
  }
  if (typeof value === 'string') return { stringValue: value };
  if (typeof value === 'object') {
    const mapFields = {};
    for (const [k, v] of Object.entries(value)) {
      mapFields[k] = toFirestoreValue(v);
    }
    return { mapValue: { fields: mapFields } };
  }
  return { stringValue: String(value) };
}

function toFirestoreDoc(obj) {
  const fields = {};
  for (const [key, value] of Object.entries(obj)) {
    fields[key] = toFirestoreValue(value);
  }
  return { fields };
}

function request(token, method, path, body) {
  return new Promise((resolve, reject) => {
    const data = body ? JSON.stringify(body) : null;
    const options = {
      hostname: 'firestore.googleapis.com',
      path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents${path}`,
      method,
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
        ...(data ? { 'Content-Length': Buffer.byteLength(data) } : {}),
      },
    };
    const req = https.request(options, res => {
      let d = '';
      res.on('data', c => (d += c));
      res.on('end', () => {
        if (!d) return resolve(null);
        const parsed = JSON.parse(d);
        if (parsed.error) reject(new Error(parsed.error.message));
        else resolve(parsed);
      });
    });
    req.on('error', reject);
    if (data) req.write(data);
    req.end();
  });
}

async function listDocIds(token, collection) {
  const res = await request(token, 'GET', `/${collection}?pageSize=100`);
  if (!res || !res.documents) return [];
  return res.documents.map(d => d.name.split('/').pop());
}

async function deleteDoc(token, collection, docId) {
  await request(token, 'DELETE', `/${collection}/${docId}`);
}

async function patch(token, collection, docId, body) {
  await request(token, 'PATCH', `/${collection}/${docId}`, body);
}

// ---------------------------------------------------------------------------
// Migration
// ---------------------------------------------------------------------------

async function migrate() {
  const token = getToken();

  // 1. Delete businesses collection
  console.log('--- Deleting businesses collection ---\n');
  const bizIds = await listDocIds(token, 'businesses');
  if (bizIds.length === 0) {
    console.log('  (already empty)\n');
  } else {
    for (const id of bizIds) {
      await deleteDoc(token, 'businesses', id);
      console.log(`  ✓  deleted businesses/${id}`);
    }
  }

  // 2. Upsert merged rooms
  console.log('\n--- Upserting rooms ---\n');
  for (const room of rooms) {
    try {
      await patch(token, 'rooms', room.roomId, toFirestoreDoc(room));
      console.log(`  ✓  ${room.name.padEnd(30)} code: ${room.roomCode ?? '—'}`);
    } catch (err) {
      console.error(`  ✗  ${room.name}: ${err.message}`);
    }
  }

  console.log('\nDone.');
}

migrate();
