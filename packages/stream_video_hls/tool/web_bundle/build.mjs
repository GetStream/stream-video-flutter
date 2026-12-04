// Copies the hls.js build that stream_video_hls loads on web into
// ../../web_files, from the version pinned in package-lock.json. The package
// ships it as a web-only asset and injects it on the first HLS playback.
//
// Run through `melos run update:web_hls`, see update.sh.

import { cpSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, '..', '..', 'web_files');
const require = createRequire(import.meta.url);
const hlsDir = dirname(require.resolve('hls.js/package.json'));
const { version } = JSON.parse(
  readFileSync(join(hlsDir, 'package.json'), 'utf8'),
);

rmSync(out, { recursive: true, force: true });
mkdirSync(out, { recursive: true });

cpSync(join(hlsDir, 'dist', 'hls.min.js'), join(out, 'hls.min.js'));
cpSync(join(hlsDir, 'LICENSE'), join(out, 'LICENSE'));
writeFileSync(join(out, 'VERSION'), `${version}\n`);
