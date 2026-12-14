// Test cases for rules.yaml. This file is never run.

// ruleid: insecure-randomness
const bad = Math.random();
// ok: insecure-randomness
const good = crypto.randomInt(10);

// ruleid: secret-in-log
console.log(masterPassword);
// ruleid: secret-in-log
console.log(`value: ${password}`);
// ok: secret-in-log
console.log('Enter your password');

// ruleid: weak-cipher
crypto.createCipher('aes-256-cbc', key);
// ruleid: weak-cipher
crypto.createCipheriv('aes-256-cbc', key, iv);
// ok: weak-cipher
crypto.createCipheriv('aes-256-gcm', key, iv);

function handler(req) {
  // ruleid: input-to-shell
  execSync('ls ' + req.query.dir);
  // ok: input-to-shell
  execSync('ls /tmp');
  // ruleid: input-to-file-path
  fs.readFileSync(req.params.name);
  // ok: input-to-file-path
  fs.readFileSync(path.basename(req.params.name));
}
