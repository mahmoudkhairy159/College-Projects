import { build } from 'esbuild';
import { compile } from 'sass';
import { mkdir, writeFile } from 'node:fs/promises';

await build({
  entryPoints: ['resources/js/app.js'],
  bundle: true,
  minify: true,
  legalComments: 'inline',
  outfile: 'public/js/app.js',
});
const { css } = compile('resources/sass/app.scss', {
  loadPaths: ['node_modules'],
  style: 'compressed',
  quietDeps: true,
});
await mkdir('public/css', { recursive: true });
await writeFile('public/css/app.css', css + '\n');
