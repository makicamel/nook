import presets from './presets.json' with { type: 'json' };
import { createZip } from './zip.js';

const CONTENT_TYPES = `<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>
`;

const RELATIONSHIPS = `<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>
`;

const MATERIALS_ID = 1;

// Bambu Studio reads Metadata/model_settings.config only from a file that
// names Bambu Studio as its application. The version is the one the presets
// in presets.json come from.
const APPLICATION = `BambuStudio-${presets.version}`;

// Float32 coordinates print as 14.999999046325684 without rounding.
function millimeters(value) {
  return Math.round(value * 100000) / 100000;
}

// #RRGGBBAA
function displayColor(part) {
  const alpha = Math.round(part.opacity * 255).toString(16).padStart(2, '0');
  return (part.hex + alpha).toUpperCase();
}

function meshObject(part, id, materialIndex) {
  const lines = [`    <object id="${id}" type="model" name="${part.name}" pid="${MATERIALS_ID}" pindex="${materialIndex}">`, '      <mesh>', '        <vertices>'];
  for (let index = 0; index < part.positions.length; index += 3) {
    const [x, y, z] = [...part.positions.subarray(index, index + 3)].map(millimeters);
    lines.push(`          <vertex x="${x}" y="${y}" z="${z}"/>`);
  }
  lines.push('        </vertices>', '        <triangles>');
  for (let index = 0; index < part.triangles.length; index += 3) {
    const [v1, v2, v3] = part.triangles.subarray(index, index + 3);
    lines.push(`          <triangle v1="${v1}" v2="${v2}" v3="${v3}"/>`);
  }
  lines.push('        </triangles>', '      </mesh>', '    </object>');
  return lines.join('\n');
}

// Where the object goes: the middle of its outline on the middle of the bed,
// and its bottom on the bed. Bambu Studio opens a file with project settings
// as a project and keeps this placement, where it would center bare
// geometry itself. The bed is the printer's printable_area, as "0x0,180x0,...".
function placement(parts) {
  const low = [Infinity, Infinity, Infinity];
  const high = [-Infinity, -Infinity, -Infinity];
  parts.forEach((part) => {
    part.positions.forEach((value, index) => {
      low[index % 3] = Math.min(low[index % 3], value);
      high[index % 3] = Math.max(high[index % 3], value);
    });
  });
  const corners = presets.settings.printable_area.map((corner) => corner.split('x').map(Number));
  const middle = [0, 1].map((axis) => (Math.min(...corners.map((corner) => corner[axis])) + Math.max(...corners.map((corner) => corner[axis]))) / 2);
  const shift = [middle[0] - (low[0] + high[0]) / 2, middle[1] - (low[1] + high[1]) / 2, -low[2]].map(millimeters);
  return `1 0 0 0 1 0 0 0 1 ${shift.join(' ')}`;
}

// Each part becomes one component of a single object, colored through
// basematerials. Slicers assign one filament per color.
function modelXml(name, parts) {
  const firstPartId = MATERIALS_ID + 1;
  const assemblyId = firstPartId + parts.length;
  const materials = parts.map((part) => `      <base name="${part.name}" displaycolor="${displayColor(part)}"/>`);
  const objects = parts.map((part, index) => meshObject(part, firstPartId + index, index));
  const components = parts.map((_, index) => `        <component objectid="${firstPartId + index}"/>`);
  return `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" xmlns:BambuStudio="http://schemas.bambulab.com/package/2021">
  <metadata name="Application">${APPLICATION}</metadata>
  <metadata name="BambuStudio:3mfVersion">1</metadata>
  <resources>
    <basematerials id="${MATERIALS_ID}">
${materials.join('\n')}
    </basematerials>
${objects.join('\n')}
    <object id="${assemblyId}" type="model" name="${name}">
      <components>
${components.join('\n')}
      </components>
    </object>
  </resources>
  <build>
    <item objectid="${assemblyId}" transform="${placement(parts)}"/>
  </build>
</model>
`;
}

function escapeXml(value) {
  return String(value).replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;');
}

// Bambu Studio's own settings for the object: the print settings the model
// asks for (print_settings), which filament each part uses, and the print
// settings its color asks for in colors.yml (print).
// A color's filament is the AMS slot chosen for it on the page. Colors that
// are in no slot take the lowest numbers that no part uses, in the order
// they first appear.
function filamentsOf(parts) {
  const filaments = new Map(parts.filter((part) => part.slot).map((part) => [part.color, part.slot]));
  let next = 1;
  parts.forEach((part) => {
    if (filaments.has(part.color)) return;
    while ([...filaments.values()].includes(next)) next += 1;
    filaments.set(part.color, next);
  });
  return filaments;
}

function settingsXml(name, parts, print, plate) {
  // In spiral mode the one line decides the wall, the infill and the
  // shells, and a color's infill and shell settings would fill the wall and
  // take away the floor.
  const spiral = String(plate.spiral_mode) === '1';
  const firstPartId = MATERIALS_ID + 1;
  const assemblyId = firstPartId + parts.length;
  const filaments = filamentsOf(parts);
  const metadata = (settings, indent) =>
    Object.entries(settings).map(([key, value]) => `${indent}<metadata key="${escapeXml(key)}" value="${escapeXml(value)}"/>`);
  const partXml = parts.map((part, index) => {
    const settings = { name: part.name, extruder: filaments.get(part.color), ...(spiral ? {} : part.print) };
    return [`    <part id="${firstPartId + index}" subtype="normal_part">`, ...metadata(settings, '      '), '    </part>'].join('\n');
  });
  return `<?xml version="1.0" encoding="UTF-8"?>
<config>
  <object id="${assemblyId}">
${metadata({ name, extruder: filaments.get(parts[0].color), ...print }, '    ').join('\n')}
${partXml.join('\n')}
  </object>
</config>
`;
}

// Bambu Studio's project settings: the printer, the process and one filament
// for each filament number up to the highest one a part uses. A 3MF without
// them is loaded as bare geometry, and the printer, process and filaments are
// whatever Bambu Studio had before, including values that spiral mode leaves
// behind. plate is the model's plate_settings, written over the process.
// A number no part uses takes the filament in that AMS slot (spools, as
// { hex, filament }), or the first part's when the slot is empty.
// The filaments are joined as Bambu Studio joins them: a setting with one
// value for each filament gets one value from each, in number order, and a
// setting with one value takes the first filament's.
function projectSettings(parts, plate, spools) {
  const filaments = filamentsOf(parts);
  const count = Math.max(...filaments.values());
  const slots = Array.from({ length: count }, (_, index) => parts.find((part) => filaments.get(part.color) === index + 1) || spools[index] || parts[0]);
  const chosen = slots.map((part) => presets.filaments[part.filament]);
  const config = { ...presets.settings };
  Object.entries(plate).forEach(([key, value]) => {
    config[key] = String(value);
  });
  const counts = [];
  Object.entries(chosen[0].settings).forEach(([key, value]) => {
    if (key === 'compatible_printers' || key === 'compatible_prints') return;
    if (!Array.isArray(value)) {
      config[key] = value;
      return;
    }
    const each = chosen.map((filament) => filament.settings[key] || value);
    config[key] = each.flat();
    if (key.startsWith('filament_dev_')) counts.push(`${key}:${each.map((values) => values.length).join(',')}`);
  });
  Object.assign(config, {
    name: 'project_settings',
    from: 'project',
    version: presets.version,
    printer_settings_id: presets.printer,
    print_settings_id: presets.process,
    filament_settings_id: chosen.map((filament) => filament.name),
    filament_ids: chosen.map((filament) => filament.id),
    filament_colour: slots.map((part) => part.hex.toUpperCase()),
    filament_self_index: slots.map((_, index) => String(index + 1)),
    filament_dev_value_count: counts,
    different_settings_to_system: Array(count + 2).fill(''),
    inherits_group: Array(count + 2).fill(''),
  });
  return `${JSON.stringify(config, null, 4)}\n`;
}

// Bambu Studio's layer height profile for the object: heights above the bed
// and the layer height there, in pairs. bands is what fine_layers asked for,
// as "from;to;layer_height" joined by "|". Outside the bands the layers are
// as thick as the object's own layer_height.
function layerHeightsProfile(parts, bands, layerHeight) {
  const top = Math.max(...parts.map((part) => part.positions.reduce((highest, value, index) => (index % 3 === 2 ? Math.max(highest, value) : highest), 0)));
  const profile = [0, layerHeight];
  bands
    .split('|')
    .map((band) => band.split(';').map(Number))
    .sort((one, other) => one[0] - other[0])
    .forEach(([from, to, fine]) => profile.push(from, layerHeight, from, fine, to, fine, to, layerHeight));
  profile.push(millimeters(top), layerHeight);
  return `object_id=1|${profile.join(';')}\n`;
}

export function create3mf(name, parts, print = {}, plate = {}, spools = []) {
  const { fine_layers: bands, ...settings } = print;
  const files = [
    { path: '[Content_Types].xml', text: CONTENT_TYPES },
    { path: '_rels/.rels', text: RELATIONSHIPS },
    { path: '3D/3dmodel.model', text: modelXml(name, parts) },
    { path: 'Metadata/model_settings.config', text: settingsXml(name, parts, settings, plate) },
    { path: 'Metadata/project_settings.config', text: projectSettings(parts, plate, spools) },
  ];
  if (bands) files.push({ path: 'Metadata/layer_heights_profile.txt', text: layerHeightsProfile(parts, bands, settings.layer_height || 0.2) });
  return createZip(files);
}
