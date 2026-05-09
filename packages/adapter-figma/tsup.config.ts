import { defineConfig } from 'tsup';
import { copyFileSync, readFileSync, writeFileSync } from 'fs';

export default defineConfig({
  entry: ['src/plugin/code.ts'],
  format: ['iife'],
  outDir: '../../plugin',
  outExtension: () => ({ js: '.js' }),
  target: 'es2015',
  sourcemap: false,
  minify: false,
  splitting: false,
  bundle: true,
  globalName: undefined,
  noExternal: [/.*/],
  async onSuccess() {
    copyFileSync('src/plugin/manifest.json', '../../plugin/manifest.json');
    copyFileSync('src/plugin/ui.html', '../../plugin/ui.html');
    // NOTE: The upstream code used to inject `manifest._buildTime = Date.now()` here
    // to force Figma to hot-reload the plugin on each build. Current Figma client
    // versions reject unknown manifest properties with:
    //   "Manifest error: Manifest has unexpected extra property: _buildTime"
    // So we keep the manifest as-is. Hot reload still works for code.js / ui.html
    // changes; only structural manifest changes require re-importing the plugin.
    // If the user imported the *source* manifest at packages/adapter-figma/src/plugin/manifest.json,
    // Figma will try to load packages/adapter-figma/src/plugin/code.js. Ensure it exists after build.
    copyFileSync('../../plugin/code.js', 'src/plugin/code.js');
  },
});
