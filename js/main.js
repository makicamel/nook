import { runRubySources } from './ruby.js';
import { buildMeshes } from './meshes.js';
import { Preview } from './preview.js';
import { create3mf } from './three_mf.js';
import { filamentGrams } from './filament.js';
import { load as parseYaml } from 'js-yaml';

const preview = new Preview(document.getElementById('preview'));
let shown = null; // { name, parts, print, mode, upsideDown } of the model on screen
let trying = null; // the timer that goes through the models to both sides of a number
const caption = document.getElementById('caption');
const TRY_OUT_STEP = 700; // milliseconds on each model

// What lib/page.rb calls. Data crosses the boundary as JSON strings.
window.nookHost = {
  palette: '{}',

  // The color in each AMS slot, as chosen on the page. Kept in the browser
  // because it describes the printer at hand, not a model.
  ams: localStorage.getItem('nook.ams') || '["","","",""]',

  saveAms(json) {
    localStorage.setItem('nook.ams', json);
  },


  show(json, mode, upsideDown, fitCamera) {
    const model = JSON.parse(json);
    this.endTryOut(false);
    shown = { name: model.name, parts: buildMeshes(model.parts), print: model.print, plate: model.plate, mode, upsideDown };
    const spiral = String(model.plate.spiral_mode) === '1';
    const grams = filamentGrams(shown.parts, shown.print, spiral);
    document.getElementById('filament').textContent = `Filament: about ${grams < 10 ? grams.toFixed(1) : Math.round(grams)} g`;
    preview.show(shown.parts, mode, upsideDown);
    if (fitCamera) preview.fitCamera();
    else preview.followSize();
  },

  // Shows in turn the model with a number a little lower or higher and the
  // model as it is. json: [{ label, parts }] for the models to both sides,
  // label: what to call the model as it is.
  tryOut(json, label) {
    this.endTryOut(false);
    const now = { label, parts: shown.parts };
    const frames = JSON.parse(json).flatMap((end) => [{ label: end.label, parts: buildMeshes(end.parts) }, now]);
    if (frames.length === 0) return;
    let turn = 0;
    const step = () => {
      const frame = frames[turn % frames.length];
      preview.show(frame.parts, shown.mode, shown.upsideDown);
      caption.textContent = frame.label;
      turn += 1;
    };
    step();
    trying = setInterval(step, TRY_OUT_STEP);
  },

  endTryOut(restore = true) {
    if (trying === null) return;
    clearInterval(trying);
    trying = null;
    caption.textContent = '';
    if (restore) preview.show(shown.parts, shown.mode, shown.upsideDown);
  },

  // The filament in each AMS slot, for the slots that no part uses.
  download() {
    const palette = JSON.parse(this.palette);
    const spools = JSON.parse(this.ams).map((color) => (palette[color] ? { hex: palette[color].color, filament: palette[color].filament } : null));
    const link = document.createElement('a');
    link.href = URL.createObjectURL(create3mf(shown.name, shown.parts, shown.print, shown.plate, spools));
    link.download = `${shown.name}.3mf`;
    link.click();
    URL.revokeObjectURL(link.href);
  },
};

// The server sends no Cache-Control header, so without revalidation the browser
// can keep showing a model list or model file from before an edit.
async function start() {
  window.nookHost.palette = JSON.stringify(parseYaml(await (await fetch('colors.yml', { cache: 'no-cache' })).text()));
  const names = await (await fetch('models/index.json', { cache: 'no-cache' })).json();
  await runRubySources(['lib/nook.rb', ...names.map((name) => `models/${name}.rb`), 'lib/page.rb']);
}

start().catch((error) => {
  document.getElementById('panel').textContent = error.message;
});
