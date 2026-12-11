// Builds the hls.js module that stream_video_hls loads on web, and copies its
// worker, into ../../web_files, from the version pinned in package-lock.json.
// The package ships them as web-only assets and imports the module on the
// first HLS playback.
//
// Run through `melos run update:web_hls`, see update.sh.

import { build } from 'esbuild';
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

// hls.js as one ES module with no imports, its `Hls` class as the default
// export. A module, unlike the UMD build, does not depend on the page's
// globals or module loader.
await build({
  entryPoints: [join(hlsDir, 'dist', 'hls.mjs')],
  outfile: join(out, 'hls.min.js'),
  bundle: true,
  format: 'esm',
  target: 'es2020',
  minify: true,
  legalComments: 'eof',
  logLevel: 'warning',
});

// The worker hls.js transmuxes segments in, loaded from its `workerPath`.
// The module build only runs it from that path.
cpSync(join(hlsDir, 'dist', 'hls.worker.js'), join(out, 'hls.worker.js'));
cpSync(join(hlsDir, 'LICENSE'), join(out, 'LICENSE'));
writeFileSync(join(out, 'VERSION'), `${version}\n`);
