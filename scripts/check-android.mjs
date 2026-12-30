import { readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { join } from 'node:path';

const usage = readFileSync('build/app/outputs/mapping/release/usage.txt','utf8');
if (/^com\.google\.mlkit\..*Registrar:\r?\n\s*public void <init>\(\)/m.test(usage)) {
  throw Error('R8 stripped a constructor needed by offline text recognition.');
}
const aapt = join(process.env.ANDROID_HOME,'build-tools',process.env.BUILD_TOOLS ?? '36.0.0',
  process.platform === 'win32' ? 'aapt.exe' : 'aapt');
const permissions = execFileSync(aapt,['dump','permissions',process.argv[2]],{encoding:'utf8'});
if (permissions.includes('android.permission.INTERNET')) throw Error('Release has network permission.');
console.log('Release kept OCR constructors and has no INTERNET permission.');
