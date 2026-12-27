// A rough weight of the filament a print takes, from the meshes and the
// print settings alone: walls over the upright surface, solid layers over
// the level surface, and sparse infill in what is left inside. The slicer
// decides the true amount. Over the models of this site the figure before
// FITTED was about a tenth above the slicer's, because a thin wall is
// counted from both of its faces.
const LINE_WIDTH = 0.43;
const FITTED = 0.9;
// Grams per cubic millimeter, from Bambu Studio's presets for the filaments
// in colors.yml.
const DENSITY = { 'PLA Matte': 0.00132, 'PLA Pure': 0.00124, 'PETG Translucent': 0.00125 };
const USUAL_DENSITY = 0.00125;

// Volume, upright area and level area of a mesh. A slanted triangle counts
// partly as each.
function measure(part) {
  const corner = (index) => part.positions.subarray(index * 3, index * 3 + 3);
  let volume = 0;
  let upright = 0;
  let level = 0;
  for (let index = 0; index < part.triangles.length; index += 3) {
    const [a, b, c] = [corner(part.triangles[index]), corner(part.triangles[index + 1]), corner(part.triangles[index + 2])];
    const [ux, uy, uz] = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
    const [vx, vy, vz] = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];
    const normal = [uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx];
    const area = Math.hypot(...normal) / 2;
    level += Math.abs(normal[2]) / 2;
    upright += area - Math.abs(normal[2]) / 2;
    volume += (a[0] * (b[1] * c[2] - b[2] * c[1]) - b[0] * (a[1] * c[2] - a[2] * c[1]) + c[0] * (a[1] * b[2] - a[2] * b[1])) / 6;
  }
  return { volume, upright, level };
}

// spiral: the print is one wall around the outside and a bottom, whatever
// the settings say.
export function filamentGrams(parts, print, spiral) {
  return parts.reduce((sum, part) => {
    const density = DENSITY[part.filament] ?? USUAL_DENSITY;
    const settings = { ...print, ...part.print };
    const { volume, upright, level } = measure(part);
    const layer = Number(settings.layer_height ?? 0.2);
    if (spiral) {
      const bottom = (level / 2) * Number(settings.bottom_shell_layers ?? 3) * layer;
      // A mesh that is a thin wall itself has an inner face as well, and
      // the spiral follows the outer one only.
      const outside = volume < upright ? upright / 2 : upright;
      return sum + Math.min(volume, outside * Number(settings.outer_wall_line_width ?? LINE_WIDTH) + bottom) * density;
    }
    const loops = Number(settings.wall_loops ?? 2);
    const solid = Number(settings.top_shell_layers ?? 5);
    const shell = Math.min(volume, upright * loops * LINE_WIDTH + level * solid * layer);
    const infill = parseFloat(settings.sparse_infill_density ?? '15') / 100;
    return sum + (shell + (volume - shell) * infill) * FITTED * density;
  }, 0);
}
