import Module from 'manifold-3d';

const wasm = await Module();
wasm.setup();
const BASE_SEGMENTS = 96;
wasm.setCircularSegments(BASE_SEGMENTS);
const { Manifold, CrossSection } = wasm;
const made = new Map();

// Manifold objects live in WebAssembly memory and are freed by hand, so every
// one made on the way is recorded in `created`. A shape that appears in
// several places is made once and found again in `made` by its description.
function toManifold(tree, created) {
  const key = JSON.stringify(tree);
  if (made.has(key)) return made.get(key);
  const solid = evaluate(tree, created);
  created.push(solid);
  made.set(key, solid);
  return solid;
}

function evaluate(tree, created) {
  switch (tree.op) {
    case 'box': {
      const [width, depth] = tree.size;
      const cube = Manifold.cube(tree.size);
      created.push(cube);
      return cube.translate([-width / 2, -depth / 2, 0]);
    }
    case 'cylinder': {
      const segments = tree.segments ?? circularSegments(Math.max(tree.diameter, tree.top_diameter));
      return Manifold.cylinder(tree.height, tree.diameter / 2, tree.top_diameter / 2, segments);
    }
    case 'screw':
      return screw(tree);
    case 'prism': {
      // NonZero accepts the points in either winding order. A miter limit of 4
      // keeps corners down to about 30 degrees sharp while offsetting. Shrinking
      // and then growing by the same radius rounds the outward corners.
      const outline = new CrossSection([tree.points], 'NonZero');
      const offset = outline.offset(tree.offset, 'Miter', 4);
      const shrunk = offset.offset(-tree.corner_radius, 'Round');
      const rounded = shrunk.offset(tree.corner_radius, 'Round');
      created.push(outline, offset, shrunk, rounded);
      return rounded.extrude(tree.height);
    }
    case 'revolve': {
      // The outline is mirrored across the axis before offsetting, so that
      // the offset moves the surface and not the axis. Revolving then uses
      // the side with positive radius.
      const mirrored = tree.points.filter(([radius]) => radius > 0).reverse().map(([radius, height]) => [-radius, height]);
      const outline = new CrossSection([[...tree.points, ...mirrored]], 'NonZero');
      const offset = outline.offset(tree.offset, 'Round');
      created.push(outline, offset);
      const diameter = Math.max(...tree.points.map(([radius]) => radius)) * 2;
      return offset.revolve(circularSegments(diameter));
    }
    case 'skin':
      return skin(tree.rings, tree.thin);
    case 'move':
      return toManifold(tree.child, created).translate(tree.offset);
    case 'rotate':
      return toManifold(tree.child, created).rotate(tree.degrees);
    case 'scale':
      return toManifold(tree.child, created).scale(tree.ratio);
    case 'wrap':
      return Manifold.hull(tree.children.map((child) => toManifold(child, created)));
    case 'union':
    case 'difference':
    case 'intersection': {
      const [first, second] = tree.children.map((child) => toManifold(child, created));
      const method = { union: 'add', difference: 'subtract', intersection: 'intersect' }[tree.op];
      return first[method](second);
    }
    default:
      throw new Error(`unknown shape operation: ${tree.op}`);
  }
}

// A round surface is drawn with flat faces. 96 around is enough for small
// things, and larger ones get more, so that a face stays within 1.5 mm wide
// and does not show on a print as large as a lamp shade.
function circularSegments(diameter) {
  return Math.max(BASE_SEGMENTS, Math.ceil((Math.PI * diameter) / 1.5 / 4) * 4);
}

// A thread is an outline whose radius falls from the crest to the root and
// back once around, twisted one turn per pitch on the way up. The crest and
// the root are each flat for an eighth of the pitch, which keeps the crest
// from printing as a fragile edge.
function screw({ diameter, height, pitch, depth }) {
  const steps = circularSegments(diameter);
  const outline = Array.from({ length: steps }, (_, step) => {
    const angle = (2 * Math.PI * step) / steps;
    const fromRoot = Math.abs(angle / Math.PI - 1);
    const rise = Math.min(Math.max((fromRoot - 0.125) / 0.75, 0), 1);
    const radius = diameter / 2 - depth * (1 - rise);
    return [radius * Math.cos(angle), radius * Math.sin(angle)];
  });
  const turns = height / pitch;
  return Manifold.extrude([outline], height, Math.ceil(turns * BASE_SEGMENTS), turns * 360);
}

// Rings of points stacked into a solid. Two neighboring points of a ring
// and the two above them make two triangles, and each end is closed by
// triangles from the middle of its ring. A thin ring, one side of a sheet
// and then the other side back, is closed by joining each point to the one
// across the sheet, because the middle of a sheet that bends lies off it.
function skin(rings, thin) {
  const count = rings[0].length;
  const middle = (ring) => [0, 1, 2].map((axis) => ring.reduce((sum, point) => sum + point[axis], 0) / count);
  const bottom = rings.length * count;
  const top = bottom + 1;
  const last = bottom - count;
  const positions = [...rings.flat(), ...(thin ? [] : [middle(rings[0]), middle(rings[rings.length - 1])])].flat();
  const triangles = [];
  for (let index = 0; index < count; index += 1) {
    const next = (index + 1) % count;
    for (let ring = 0; ring < rings.length - 1; ring += 1) {
      const [here, beside] = [ring * count + index, ring * count + next];
      triangles.push(here, beside, beside + count, here, beside + count, here + count);
    }
    if (!thin) triangles.push(bottom, next, index, top, last + index, last + next);
  }
  if (thin) {
    for (let index = 0; index < count / 2 - 1; index += 1) {
      const [across, acrossNext] = [count - 1 - index, count - 2 - index];
      triangles.push(index, acrossNext, index + 1, index, across, acrossNext);
      triangles.push(last + index, last + index + 1, last + acrossNext, last + index, last + acrossNext, last + across);
    }
  }
  return new Manifold(new wasm.Mesh({ numProp: 3, vertProperties: new Float32Array(positions), triVerts: new Uint32Array(triangles) }));
}

// Replaces the shape of every part with its mesh: positions and triangles.
export function buildMeshes(parts) {
  const created = [];
  try {
    return parts.map((part) => {
      const { shape, ...rest } = part;
      const mesh = toManifold(shape, created).getMesh();
      return { ...rest, positions: mesh.vertProperties, triangles: mesh.triVerts };
    });
  } finally {
    created.forEach((solid) => solid.delete());
    made.clear();
  }
}
