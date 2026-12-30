import { join, relative } from 'node:path';
import { copyFileSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';

if (process.argv[2] !== '--cache') {
  mkdirSync('web', {recursive:true});
  for (const file of ['index.html','manifest.json','flutter_bootstrap.js']) {
    copyFileSync('site/' + file, 'web/' + file);
  }
  copyFileSync('assets/icon.png','web/icon.png');
  copyFileSync('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png','web/small.png');
} else {
  const dir = 'build/web/';
  const files = readdirSync(dir, {recursive:true, withFileTypes:true})
    .filter(entry => entry.isFile())
    .map(entry => relative(dir,join(entry.parentPath, entry.name)).replaceAll('\\','/'))
    .filter(file => /^(index\.html|manifest\.json|flutter(_bootstrap)?\.js|main\.dart\.js|assets\/.+|canvaskit\/canvaskit\.(js|wasm)|icon\.png|small\.png)$/.test(file))
    .sort();
  for (const file of ['index.html','main.dart.js','flutter_bootstrap.js','canvaskit/canvaskit.wasm','assets/assets/scenes.png','assets/assets/motifs.png','assets/assets/fonts/NotoSansSC.ttf']) {
    if (!files.includes(file)) throw Error('Missing offline resource: ' + file);
  }
  const worker = readFileSync('site/worker.js','utf8');
  const hash = createHash('sha256').update(worker);
  for (const file of files) hash.update(file).update(readFileSync(dir+file));
  const version = 'yoi-album-' + hash.digest('hex').slice(0,16);
  writeFileSync(dir+'offline.js', 'const version='+JSON.stringify(version)+', files='+JSON.stringify(files)+';\n'+worker);
  console.log('Precache',version,files.length,'files');
}
