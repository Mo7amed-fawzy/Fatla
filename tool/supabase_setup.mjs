import { mkdtemp, readFile, rm, stat, writeFile } from 'node:fs/promises';
import { spawnSync } from 'node:child_process';
import { homedir, tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';

const projectRef = 'vbtceiefakqgocvdanya';
const root = resolve(import.meta.dirname, '..');
const migrationsToApply = [
  { name: 'fatla_initial_setup', file: 'supabase/fatla_setup.sql' },
  { name: 'fatla_customer_profiles', file: 'supabase/customer_profiles.sql' },
  { name: 'fatla_order_photos_archive', file: 'supabase/order_photos_archive.sql' },
  { name: 'fatla_order_items_500kb', file: 'supabase/order_items_500kb.sql' },
  { name: 'fatla_tailor_delete_delivered_orders', file: 'supabase/tailor_delete_delivered_orders.sql' },
];
const tokenPath = process.env.FATLA_TOKEN_FILE ??
  resolve(homedir(), '.local/share/fatla-secrets/.env.supabase.local');
const mode = process.argv[2];

if (mode !== 'check' && mode !== 'apply') {
  throw new Error('Use: node tool/supabase_setup.mjs check|apply');
}

async function accessToken() {
  if (process.env.SUPABASE_ACCESS_TOKEN) {
    return process.env.SUPABASE_ACCESS_TOKEN.trim();
  }
  const directory = await stat(dirname(tokenPath));
  const file = await stat(tokenPath);
  if ((directory.mode & 0o077) !== 0 || (file.mode & 0o077) !== 0) {
    throw new Error('Protect the token directory with mode 0700 and file with mode 0600.');
  }
  const content = await readFile(tokenPath, 'utf8');
  const match = content.match(/^SUPABASE_ACCESS_TOKEN=(.+)$/m);
  const token = (match?.[1] ?? content).trim();
  if (!token || token.includes('\n')) {
    throw new Error('Expected one Supabase access token in the protected file.');
  }
  return token;
}

const token = await accessToken();
if (!/^[A-Za-z0-9._-]+$/.test(token)) {
  throw new Error('The protected file does not contain a valid token format.');
}
const temporaryDirectory = await mkdtemp(join(tmpdir(), 'fatla-curl-'));
const curlConfigPath = join(temporaryDirectory, 'auth.conf');
await writeFile(curlConfigPath, `header = "Authorization: Bearer ${token}"\n`, { mode: 0o600 });

async function management(path, body) {
  const args = [
    '--silent', '--show-error', '--max-time', '30',
    '--config', curlConfigPath,
    '--header', 'Content-Type: application/json',
    '--write-out', '\n%{http_code}',
    ...(body == null ? [] : ['--request', 'POST', '--data-binary', '@-']),
    `https://api.supabase.com/v1/projects/${projectRef}/${path}`,
  ];
  const result = spawnSync('curl', args, {
    encoding: 'utf8',
    input: body == null ? undefined : JSON.stringify(body),
    timeout: 35000,
  });
  if (result.status !== 0) {
    throw new Error(`Could not reach Supabase ${path}: ${result.stderr.trim()}`);
  }
  const separator = result.stdout.lastIndexOf('\n');
  const status = Number(result.stdout.slice(separator + 1));
  if (status < 200 || status >= 300) {
    throw new Error(`Supabase ${path} returned HTTP ${status}. Check the token project and permissions.`);
  }
  return JSON.parse(result.stdout.slice(0, separator));
}

try {
  const migrations = await management('database/migrations');
  const appliedNames = new Set(migrations.map((migration) => migration.name));
  for (const migration of migrationsToApply) {
    const applied = appliedNames.has(migration.name);
    console.log(`Project ${projectRef}: ${migration.name} ${applied ? 'already applied' : 'not applied'}.`);
    if (mode === 'apply' && !applied) {
      const sql = await readFile(resolve(root, migration.file), 'utf8');
      await management('database/migrations', { name: migration.name, query: sql });
    }
  }

  if (mode === 'apply') {
    const updatedMigrations = await management('database/migrations');
    const updatedNames = new Set(updatedMigrations.map((migration) => migration.name));
    for (const migration of migrationsToApply) {
      if (!updatedNames.has(migration.name)) {
        throw new Error(`${migration.name} did not appear in Supabase migration history.`);
      }
    }
    console.log('Fatla migrations verified in Supabase history.');
  }
} finally {
  await rm(temporaryDirectory, { recursive: true, force: true });
}
