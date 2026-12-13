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

function github(url, curlConfigPath, options = {}) {
  const args = [
    '--silent', '--show-error', '--max-time', options.uploadPath ? '600' : '40',
    '--config', curlConfigPath,
    '--header', 'Accept: application/vnd.github+json',
    '--header', 'User-Agent: Fatla release publisher',
    '--header', 'X-GitHub-Api-Version: 2022-11-28',
    '--write-out', '\n%{http_code}',
    ...(options.method ? ['--request', options.method] : ['--retry', '2']),
    ...(options.body ? [
      '--header', 'Content-Type: application/json', '--data-binary', '@-',
    ] : []),
    ...(options.uploadPath ? [
      '--header', 'Content-Type: application/vnd.android.package-archive',
      '--data-binary', `@${options.uploadPath}`,
    ] : []),
    url.toString(),
  ];
  const result = spawnSync('curl', args, {
    encoding: 'utf8',
    input: options.body,
    timeout: options.uploadPath ? 605000 : 45000,
    maxBuffer: 4 * 1024 * 1024,
  });
  if (result.status !== 0) {
    throw new Error(`GitHub request failed: ${result.stderr.trim()}`);
  }
  const separator = result.stdout.lastIndexOf('\n');
  const status = Number(result.stdout.slice(separator + 1));
  if (status < 200 || status >= 300) {
    throw new Error(`GitHub returned HTTP ${status} for ${new URL(url).pathname}.`);
  }
  return status === 204 ? null : JSON.parse(result.stdout.slice(0, separator));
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

async function publish(curlConfigPath) {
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
  const repo = github(`https://api.github.com/repos/${repository}`, curlConfigPath);
  if (repo.full_name !== repository || repo.permissions?.push !== true) {
    throw new Error('The GitHub token cannot write to the Fatla repository.');
  }

  const localCommit = git('rev-parse', 'HEAD');
  let remoteCommit = github(
    `https://api.github.com/repos/${repository}/commits/main`, curlConfigPath,
  ).sha;
  if (remoteCommit !== localCommit) {
    await pushSource();
    remoteCommit = github(
      `https://api.github.com/repos/${repository}/commits/main`, curlConfigPath,
    ).sha;
  }
  if (remoteCommit !== localCommit) {
    throw new Error('GitHub main does not match the local commit.');
  }

  const releases = github(
    `https://api.github.com/repos/${repository}/releases?per_page=100`, curlConfigPath,
  );
  let release = releases.find((item) => item.tag_name === tag);
  if (!release) {
    release = github(`https://api.github.com/repos/${repository}/releases`, curlConfigPath, {
      method: 'POST',
      body: JSON.stringify({
        tag_name: tag,
        target_commitish: 'main',
        name: `فتلة ${version}`,
        body: 'ثيمان فاتح وداكن، شعار فتلة وشاشة بدء متحركة، استمرار دخول الخياط حتى تسجيل الخروج، وتتبع إنجاز كل قطعة في الطلب.',
        draft: true,
        prerelease: false,
      }),
    });
  }

  let existingAsset = release.assets?.find((item) => item.name === assetName);
  if (existingAsset && existingAsset.state !== 'uploaded' && release.draft) {
    github(`https://api.github.com/repos/${repository}/releases/assets/${existingAsset.id}`,
      curlConfigPath, { method: 'DELETE' });
    existingAsset = null;
  }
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
    const asset = github(uploadUrl, curlConfigPath, {
      method: 'POST',
      uploadPath: apkPath,
    });
    if (asset.size !== apk.length ||
        (asset.digest && asset.digest !== apkDigest)) {
      throw new Error('The uploaded APK did not match the local build.');
    }
  }

  if (release.draft) {
    release = github(`https://api.github.com/repos/${repository}/releases/${release.id}`, curlConfigPath, {
      method: 'PATCH',
      body: JSON.stringify({ draft: false, prerelease: false }),
    });
  }
  const latest = github(
    `https://api.github.com/repos/${repository}/releases/latest`, curlConfigPath,
  );
  if (latest.tag_name !== tag || !latest.assets?.some((item) => item.name === assetName)) {
    throw new Error('The new release did not appear as the latest public release.');
  }
  process.stdout.write(`Published ${release.html_url}\n`);
}

async function main() {
  const token = await accessToken();
  const temporaryDirectory = await mkdtemp(join(tmpdir(), 'fatla-curl-'));
  try {
    const curlConfigPath = join(temporaryDirectory, 'auth.conf');
    await writeFile(curlConfigPath, `header = "Authorization: Bearer ${token}"\n`, {
      mode: 0o600,
    });
    await publish(curlConfigPath);
  } finally {
    await rm(temporaryDirectory, { recursive: true, force: true });
  }
}

main().catch((error) => {
  process.stderr.write(`${error.message}\n`);
  process.exitCode = 1;
});
