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
// names Bambu Studio as its application.
const APPLICATION = 'BambuStudio-02.00.00.00';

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
    <item objectid="${assemblyId}"/>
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
function settingsXml(name, parts, print) {
  const firstPartId = MATERIALS_ID + 1;
  const assemblyId = firstPartId + parts.length;
  const filaments = new Map(parts.filter((part) => part.slot).map((part) => [part.color, part.slot]));
  let next = 1;
  parts.forEach((part) => {
    if (filaments.has(part.color)) return;
    while ([...filaments.values()].includes(next)) next += 1;
    filaments.set(part.color, next);
  });
  const metadata = (settings, indent) =>
    Object.entries(settings).map(([key, value]) => `${indent}<metadata key="${escapeXml(key)}" value="${escapeXml(value)}"/>`);
  const partXml = parts.map((part, index) => {
    const settings = { name: part.name, extruder: filaments.get(part.color), ...part.print };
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

export function create3mf(name, parts, print = {}) {
  return createZip([
    { path: '[Content_Types].xml', text: CONTENT_TYPES },
    { path: '_rels/.rels', text: RELATIONSHIPS },
    { path: '3D/3dmodel.model', text: modelXml(name, parts) },
    { path: 'Metadata/model_settings.config', text: settingsXml(name, parts, print) },
  ]);
}
