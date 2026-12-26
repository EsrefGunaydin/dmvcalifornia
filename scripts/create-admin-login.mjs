// Makes the three values that let one person log in at /admin.
// Run:  node scripts/create-admin-login.mjs
// The password is typed here, never shown and never saved. Only its hash is
// printed. Put the three lines in Vercel (Settings, Environment Variables,
// Production) and redeploy. Running this again makes a new login and ends any
// open session.
import { randomBytes, scryptSync } from 'node:crypto';
import readline from 'node:readline';

function ask(question, hidden = false) {
  return new Promise((resolve) => {
    const rl = readline.createInterface({ input: process.stdin, output: process.stdout, terminal: true });
    if (hidden) {
      rl._writeToOutput = (text) => {
        if (text.includes(question)) rl.output.write(question);
      };
    }
    rl.question(question, (answer) => {
      rl.close();
      if (hidden) process.stdout.write('\n');
      resolve(answer);
    });
  });
}

if (!process.stdin.isTTY) {
  console.error('Run this in your own Terminal window, so the password stays private.');
  process.exit(1);
}

const email = (await ask('Login email: ')).trim();
if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
  console.error('That is not a full email address.');
  process.exit(1);
}
const password = await ask('New password (at least 14 characters, not shown): ', true);
if (password.length < 14 || password.length > 200) {
  console.error('The password needs 14 to 200 characters.');
  process.exit(1);
}
if ((await ask('Same password again: ', true)) !== password) {
  console.error('The two passwords are different. Nothing was made.');
  process.exit(1);
}

const salt = randomBytes(16);
const key = scryptSync(password, salt, 64, { N: 32768, r: 8, p: 1, maxmem: 64 * 1024 * 1024 });
console.log('\nAdd these three to Vercel. Do not share them or paste them in a chat.\n');
console.log(`ADMIN_EMAIL=${email}`);
console.log(`ADMIN_PASSWORD_HASH=scrypt:${salt.toString('base64url')}:${key.toString('base64url')}`);
console.log(`ADMIN_SESSION_SECRET=${randomBytes(32).toString('base64url')}`);
