import { createHash } from 'node:crypto';
import { mkdtemp, readFile, rm, stat, writeFile } from 'node:fs/promises';
import { spawnSync } from 'node:child_process';
import { homedir, tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';

const repository = 'Mo7amed-fawzy/Fatla';
const root = resolve(import.meta.dirname, '..');
const tokenPath = process.env.FATLA_GITHUB_TOKEN_FILE ??
  resolve(homedir(), '.local/share/fatla-secrets/.env.github.local');

function git(...args) {
  const result = spawnSync('git', args, { cwd: root, encoding: 'utf8' });
  if (result.status !== 0) throw new Error(result.stderr.trim());
  return result.stdout.trim();
}

async function accessToken() {
  const directory = await stat(dirname(tokenPath));
  const file = await stat(tokenPath);
  if ((directory.mode & 0o077) !== 0 || (file.mode & 0o077) !== 0) {
    throw new Error('Protect the token directory with mode 0700 and file with mode 0600.');
  }
  const content = await readFile(tokenPath, 'utf8');
  const match = content.match(/^GITHUB_TOKEN=([^\r\n]+)$/m);
  if (!match || !/^[A-Za-z0-9_]+$/.test(match[1])) {
    throw new Error('The protected file needs one GITHUB_TOKEN value.');
  }
  return match[1];
}

async function github(url, token, options = {}) {
  const response = await fetch(url, {
    ...options,
    headers: {
      accept: 'application/vnd.github+json',
      authorization: `Bearer ${token}`,
      'user-agent': 'Fatla release publisher',
      'x-github-api-version': '2022-11-28',
      ...options.headers,
    },
    signal: AbortSignal.timeout(180000),
  });
  if (!response.ok) {
    throw new Error(`GitHub returned HTTP ${response.status} for ${new URL(url).pathname}.`);
  }
  return response.json();
}

async function pushSource() {
  const temporaryDirectory = await mkdtemp(join(tmpdir(), 'fatla-github-'));
  const askpassPath = join(temporaryDirectory, 'askpass.sh');
  const askpass = `#!/bin/sh
case "$1" in
  *Username*) printf 'x-access-token\\n' ;;
  *Password*) sed -n 's/^GITHUB_TOKEN=//p' "$FATLA_GITHUB_TOKEN_FILE" ;;
  *) exit 1 ;;
esac
`;
  try {
    await writeFile(askpassPath, askpass, { mode: 0o700 });
    const result = spawnSync('git', ['push', '-u', 'origin', 'main'], {
      cwd: root,
      encoding: 'utf8',
      timeout: 120000,
      env: {
        ...process.env,
        FATLA_GITHUB_TOKEN_FILE: tokenPath,
        GIT_ASKPASS: askpassPath,
        GIT_TERMINAL_PROMPT: '0',
      },
    });
    if (result.status !== 0) {
      throw new Error(`Git push failed: ${result.stderr.trim()}`);
    }
    process.stdout.write('Source pushed to GitHub main.\n');
  } finally {
    await rm(temporaryDirectory, { recursive: true, force: true });
  }
}

async function main() {
  const token = await accessToken();
  const version = (await readFile(resolve(root, 'pubspec.yaml'), 'utf8'))
    .match(/^version:\s*(\d+\.\d+\.\d+\+\d+)\s*$/m)?.[1];
  if (!version) throw new Error('Could not read the version from pubspec.yaml.');
  if (git('branch', '--show-current') !== 'main') {
    throw new Error('Expected the local main branch.');
  }
  if (git('status', '--porcelain')) {
    throw new Error('Commit the local changes before publishing.');
  }
  if (git('remote', 'get-url', 'origin') !== `https://github.com/${repository}.git`) {
    throw new Error('The Git origin is not the Fatla repository.');
  }
  const apkPath = resolve(root, 'build/app/outputs/flutter-apk/app-release.apk');
  const apk = await readFile(apkPath);
  const apkDigest = `sha256:${createHash('sha256').update(apk).digest('hex')}`;
  const assetName = `fatla-${version.replace('+', '-')}.apk`;
  const tag = `v${version}`;
  const repo = await github(`https://api.github.com/repos/${repository}`, token);
  if (repo.full_name !== repository || repo.permissions?.push !== true) {
    throw new Error('The GitHub token cannot write to the Fatla repository.');
  }

  const localCommit = git('rev-parse', 'HEAD');
  let remoteCommit = git('ls-remote', 'origin', 'refs/heads/main').split(/\s+/)[0];
  if (remoteCommit !== localCommit) {
    await pushSource();
    remoteCommit = git('ls-remote', 'origin', 'refs/heads/main').split(/\s+/)[0];
  }
  if (remoteCommit !== localCommit) {
    throw new Error('GitHub main does not match the local commit.');
  }

  const releases = await github(
    `https://api.github.com/repos/${repository}/releases?per_page=100`, token,
  );
  let release = releases.find((item) => item.tag_name === tag);
  if (!release) {
    release = await github(`https://api.github.com/repos/${repository}/releases`, token, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        tag_name: tag,
        target_commitish: 'main',
        name: `فتلة ${version}`,
        body: 'زر تحديث التطبيق ودخول الخياط بعرض كلمة السر، مع تحسينات الطلبات.',
        draft: true,
        prerelease: false,
      }),
    });
  }

  const existingAsset = release.assets?.find((item) => item.name === assetName);
  if (existingAsset) {
    if (existingAsset.digest !== apkDigest || existingAsset.size !== apk.length) {
      throw new Error('The existing release APK differs from the local build.');
    }
  } else {
    const uploadUrl = new URL(release.upload_url.split('{')[0]);
    if (uploadUrl.host !== 'uploads.github.com') {
      throw new Error('GitHub returned an unexpected upload URL.');
    }
    uploadUrl.searchParams.set('name', assetName);
    const asset = await github(uploadUrl, token, {
      method: 'POST',
      headers: { 'content-type': 'application/vnd.android.package-archive' },
      body: apk,
    });
    if (asset.size !== apk.length ||
        (asset.digest && asset.digest !== apkDigest)) {
      throw new Error('The uploaded APK did not match the local build.');
    }
  }

  if (release.draft) {
    release = await github(`https://api.github.com/repos/${repository}/releases/${release.id}`, token, {
      method: 'PATCH',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ draft: false, prerelease: false }),
    });
  }
  const latest = await github(`https://api.github.com/repos/${repository}/releases/latest`, token);
  if (latest.tag_name !== tag || !latest.assets?.some((item) => item.name === assetName)) {
    throw new Error('The new release did not appear as the latest public release.');
  }
  process.stdout.write(`Published ${release.html_url}\n`);
}

main().catch((error) => {
  process.stderr.write(`${error.message}\n`);
  process.exitCode = 1;
});
