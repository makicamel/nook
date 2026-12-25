# A cap for the sharpened end of a pencil, for any ordinary pencil rather
# than one that was measured.
#
# What it has to do: stay on the pencil in a pencil case, come off by
# hand, and keep the point from touching anything, the cap included.
#
# The open end is a sleeve cut into six fingers by slits. The bore of the
# sleeve is wider than any pencil, so the pencil touches the fingers only
# at a ring of bumps at the mouth, which is narrower than any pencil. The
# pencil spreads the tips of the fingers and they hold it by rubbing. Six
# fingers meet a hexagonal pencil all on its corners or all on its flats.
# Past the sleeve the bore steps in to stop_bore, narrower than the wood,
# and the cone of the point sits on that step, so every pencil goes in to
# the same depth and is held at two places, the mouth and the step. The
# point hangs free in the room beyond. A hole through the tip lets air
# through, as pen caps have in case one is swallowed.
#
# Printed and broken (PLA Matte, 0.12 layers): the first cap
# had a bore that narrowed along the whole sleeve, from 8.3 to 7.0, with
# four fingers. Pushed home, the pencil wedged the fingers apart at their
# roots, where they cannot bend, and they snapped off along a layer. A
# finger is printed standing, so bending it pulls its layers apart; it may
# only be bent from its tip, and little.
#
# Printed and used: with fingers 1.2 thick all the way and 22.5 long the
# six fingers did not break, but the cap held too lightly. A hexagonal
# pencil turns until its flats lie on the bumps, so it pushes each finger
# out by only 0.25, and each pushed back with 0.13 N. The fingers now
# thicken from 1.2 at the mouth to 2.0 at the root: a root twice as stiff
# carries more push at the same stretch, and the thin end keeps the
# finger bending. That is 2.5 times the hold, and printed so the cap
# stays on a hexagonal pencil. Nothing clicks: a pencil has no step to
# catch on.
#
# Assumed, not measured: pencils are at most 8 across (recalled from the
# Japanese standard for pencils, not looked up); a hexagonal one is about
# 7.0 to 7.2 across its flats and 7.6 to 8.0 across its rounded corners,
# a round one 7.0 to 7.5; a sharpener leaves a cone about 21 long, a long
# point up to 30. PLA Matte pulled across its layers gives way at a
# stretch of roughly 0.5 % or more.
#
# Conditions to recompute when a size changes:
#   - clear > thickest pencil, so nothing but the bumps touches: 8.4
#     against 8.0
#   - grip < thinnest pencil: 6.6 against 7.0
#   - stop_bore < grip, so the wood stops on the step and not the point
#   - the stretch at the root of a finger, worked out from sections of
#     the built mesh as a beam 25 long from bump to root that tapers in
#     thickness (at the root: second moment 2.50, 1.19 from the middle
#     of the section to the inner corners beside the slits; stiffness
#     of the plastic taken as 3000 MPa): 0.35 % (11 MPa) for the
#     thickest pencil (tip pushed out 0.7), 0.30 % for corners of 7.8,
#     0.13 % on the flats. Keep it under 0.4 %. With slits of 24 it was
#     0.44 %.
#   - the slits end in round holes, not corners
#   - each finger pushes back with 0.25 N (round, 7.0), 0.32 N (flats of
#     a hexagonal one) to 0.9 N (corners of 8.0), and six of them rub
#     with 0.5 to 1.6 N, taking 0.3 for the rubbing of plastic on paint,
#     against a cap that weighs 0.05 N
#   - the point stays clear: the deepest a point reaches past the sleeve
#     is 1 for the step plus 30 * stop_bore / 7.0 = 27.4 for a long point
#     on a thin pencil, 28.4, against room 30
#   - printed standing on the closed end, fingers up: the bumps, the step
#     and the inside of the closed end slope at 45 degrees, nothing needs
#     support
#   - standing on the open end failed twice: the six fingers are then six
#     separate towers on 25 mm2 of plate in all, and they let go of the
#     plate, once after they had joined and once before, a brim that
#     touched them or not. On the closed end the cap stands on one flat
#     disc of 69 mm2 and the fingers grow out of the body, so the closed
#     end is flat and as wide as the shoulder, not pointed. Printed this
#     way, on a washed plate, it stood to the end.
#   - the brim is set to touch the part (the automatic one leaves a gap
#     of 0.1 and does not hold it); it is torn off the closed end
#
# view 0 is the cap as it is printed, closed end down; view 1 shows it
# cut open on a stand-in pencil.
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
