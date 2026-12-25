# A pencil cap.
#
# The open end is cut into six fingers. The bore is wider than a pencil,
# so the pencil touches only the bumps at the mouth, spreads the tips of
# the fingers, and is held by their rubbing. It goes in until the cone of
# its point sits on the step where the bore narrows to stop_bore; the
# point hangs free in the room beyond. The hole in the closed end lets
# air through.
#
# Assumed, not measured: a hexagonal pencil is 7.0 to 7.2 across its
# flats and 7.6 to 8.0 across its corners, a round one 7.0 to 7.5; a
# point is 21 long, a long one up to 30; PLA Matte pulled across its
# layers gives way at a stretch of roughly 0.5 %.
#
# Conditions to recompute when a size changes:
#   - clear > thickest pencil (8.4 against 8.0) and grip < thinnest (6.6
#     against 7.0), so only the bumps touch. A bore that narrows toward
#     the roots of the fingers wedges them apart where they cannot bend,
#     and they snap along a layer.
#   - stop_bore < grip, so the wood stops on the step and not the point
#   - the stretch at the root of a finger, from sections of the built
#     mesh taken as a tapering beam 25 long (plastic 3000 MPa): 0.35 %
#     for corners of 8.0, 0.30 % for 7.8, 0.13 % on flats. Keep it under
#     0.4 %.
#   - the slits end in round holes, not corners
#   - a hexagonal pencil turns its flats onto the bumps, so the hold is
#     worked out on the flats: 0.32 N a finger, six rubbing with 0.6 N
#     (rubbing taken as 0.3). Fingers 1.2 thick all the way gave 0.13 N
#     a finger and held too lightly.
#   - the point stays clear: it reaches at most 28.4 past the sleeve (a
#     long point on a thin pencil) against room 30
#   - printed closed end down, fingers up, without support. Standing on
#     the six finger ends it comes off the plate, so the closed end is
#     flat, and the brim is set to touch it.
#
# view 0 is the cap as it is printed; view 1 shows it cut open on a
# stand-in pencil.
model 'pencil_cap' do
  param :view, 0, range: 0..1, step: 1
  param :room, 30, range: 24..36, step: 1

  print_settings layer_height: 0.12, wall_loops: 3, sparse_infill_density: '100%'
  plate_settings brim_type: 'outer_only', brim_width: 5, brim_object_gap: 0

  clear = 8.4
  grip = 6.6
  wall = 1.2
  wall_root = 2.0
  sleeve = 28.5
  slit = 0.8
  slit_long = 26.5
  slit_end = 1.6
  stop_bore = 6.4
  vent = 2.0
  outside = clear + wall * 2
  root_outside = clear + wall_root * 2
  shoulder = stop_bore + 3.2
  long = sleeve + (clear - stop_bore) / 2.0 + room + (stop_bore - vent) / 2.0 + wall

  cap = lambda do
    lead = 1.0
    land = 1.0
    ramp = (clear - grip) / 2.0
    step = (clear - stop_bore) / 2.0
    close = (stop_bore - vent) / 2.0
    top = sleeve + step + room + close
    body = cylinder(diameter: outside, top_diameter: root_outside, height: slit_long) +
           cylinder(diameter: root_outside, height: sleeve + step - slit_long).move(z: slit_long) +
           cylinder(diameter: root_outside, top_diameter: shoulder, height: top - 3 - sleeve - step).move(z: sleeve + step) +
           cylinder(diameter: shoulder, height: 3 + wall).move(z: top - 3)
    hollow = cylinder(diameter: grip + lead * 2, top_diameter: grip, height: lead + 0.01).move(z: -0.01) +
             cylinder(diameter: grip, height: land + 0.02).move(z: lead - 0.01) +
             cylinder(diameter: grip, top_diameter: clear, height: ramp).move(z: lead + land) +
             cylinder(diameter: clear, height: sleeve - lead - land - ramp + 0.02).move(z: lead + land + ramp - 0.01) +
             cylinder(diameter: clear, top_diameter: stop_bore, height: step).move(z: sleeve) +
             cylinder(diameter: stop_bore, height: room + 0.02).move(z: sleeve + step - 0.01) +
             cylinder(diameter: stop_bore, top_diameter: vent, height: close).move(z: sleeve + step + room) +
             cylinder(diameter: vent, height: wall + 2).move(z: top - 1)
    cut = box(root_outside + 2, slit, slit_long + 1).move(z: -1) +
          cylinder(diameter: slit_end, height: root_outside + 2).move(z: -(root_outside + 2) / 2.0).rotate(y: 90).move(z: slit_long)
    cuts = cut + cut.rotate(z: 60) + cut.rotate(z: 120)
    body - hollow - cuts
  end

  if view == 0
    part(:cap, color: :dark_red) { cap.call.rotate(x: 180).move(z: long) }
  else
    part(:cap, color: :dark_red) { cap.call - box(20, 20, 90).move(y: -10, z: -1) }
    part :pencil, color: :ivory_white do
      flats = 7.1
      across = 7.8
      far = flats / 2.0 / Math.cos(Math::PI / 6)
      hex = (0...6).map { |n| [far * Math.cos(Math::PI / 3 * n), far * Math.sin(Math::PI / 3 * n)] }
      wood = prism(hex, height: 60) & cylinder(diameter: across, height: 60)
      seat = sleeve + (clear - across) / 2.0
      wood.move(z: seat - 60) + cylinder(diameter: across, top_diameter: 0.6, height: 21).move(z: seat)
    end
  end
end
