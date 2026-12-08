import { createInterface } from 'node:readline';
import { Writable } from 'node:stream';

const projectUrl = 'https://vbtceiefakqgocvdanya.supabase.co';
const publishableKey = 'sb_publishable_xjqHcH4WKDmZr7HB8zum9g_oC5ZzT2Z';
const tailorEmail = 'f65771969@gmail.com';

if (!process.stdin.isTTY) {
  throw new Error('Run this command in an interactive terminal.');
}

let hideInput = false;
const output = new Writable({
  write(chunk, encoding, callback) {
    if (!hideInput) process.stdout.write(chunk);
    callback();
  },
});
const input = createInterface({ input: process.stdin, output, terminal: true });

function askSecret(label) {
  process.stdout.write(label);
  hideInput = true;
  return new Promise((resolve) => {
    input.question('', (value) => {
      hideInput = false;
      process.stdout.write('\n');
      resolve(value);
    });
  });
}

async function signIn(password, label) {
  const response = await fetch(`${projectUrl}/auth/v1/token?grant_type=password`, {
    method: 'POST',
    headers: {
      apikey: publishableKey,
      authorization: `Bearer ${publishableKey}`,
      'content-type': 'application/json',
    },
    body: JSON.stringify({ email: tailorEmail, password }),
    signal: AbortSignal.timeout(30000),
  });
  if (!response.ok) {
    throw new Error(`تعذر الدخول بكلمة السر ${label} (HTTP ${response.status}).`);
  }
  const session = await response.json();
  if (typeof session.access_token !== 'string') {
    throw new Error('لم يرجع Supabase جلسة صالحة.');
  }
  return session.access_token;
}

async function main() {
  let currentPassword;
  let newPassword;
  let confirmation;
  try {
    currentPassword = await askSecret('كلمة السر الحالية: ');
    newPassword = await askSecret('كلمة السر الجديدة: ');
    confirmation = await askSecret('أعد كتابة الجديدة: ');
  } finally {
    input.close();
  }

  if (!currentPassword || !newPassword || newPassword !== confirmation) {
    throw new Error('تأكد من إدخال كلمة السر الحالية وتطابق الجديدة.');
  }
  if (currentPassword === newPassword) {
    throw new Error('كلمة السر الجديدة هي نفسها الحالية.');
  }

  const accessToken = await signIn(currentPassword, 'الحالية');
  const response = await fetch(`${projectUrl}/auth/v1/user`, {
    method: 'PUT',
    headers: {
      apikey: publishableKey,
      authorization: `Bearer ${accessToken}`,
      'content-type': 'application/json',
    },
    body: JSON.stringify({ password: newPassword }),
    signal: AbortSignal.timeout(30000),
  });

  if (!response.ok) {
    throw new Error(`رفض Supabase تغيير كلمة السر (HTTP ${response.status}).`);
  }

  process.stdout.write('تم تغيير كلمة السر. جاري التحقق من الدخول بالجديدة...\n');
  await signIn(newPassword, 'الجديدة');
  process.stdout.write('تم التحقق: كلمة السر الجديدة تعمل.\n');
}

main().catch((error) => {
  process.stderr.write(`${error.message}\n`);
  process.exitCode = 1;
});
