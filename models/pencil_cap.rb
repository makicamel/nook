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
# Printed and used: the six fingers did not break. The cap
# stays on, but lightly, and nothing clicks when it is home; a firmer
# hold is wanted.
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
#   - the stretch at the root of a finger, 3 * c * push / reach^2 with c
#     the 0.87 from the middle of the finger's section to the inner
#     corners beside the slits, push the tip pushed out and reach the
#     22.5 from bump to root: 0.36 % (11 MPa) for the thickest pencil
#     (push 0.7), 0.31 % for corners of 7.8, 0.13 % on the flats. Keep
#     it under 0.4 %.
#   - the slits end in round holes, not corners
#   - each finger pushes back with 0.1 to 0.4 N, and six of them rub with
#     0.2 to 0.7 N against a cap that weighs 0.04 N
#   - the point stays clear: the deepest a point reaches past the sleeve
#     is 1 for the step plus 30 * stop_bore / 7.0 = 27.4 for a long point
#     on a thin pencil, 28.4, against room 30
#   - printed standing on the open end: the bumps, the step and the inside
#     of the tip slope at 45 degrees, nothing needs support
#
# view 0 is the cap, view 1 shows it cut open on a stand-in pencil.
model 'pencil_cap' do
  param :view, 0, range: 0..1, step: 1
  param :room, 30, range: 24..36, step: 1

  print_settings layer_height: 0.12, wall_loops: 3, sparse_infill_density: '100%'

  clear = 8.4
  grip = 6.6
  wall = 1.2
  sleeve = 26.0
  slit = 0.8
  slit_long = 24.0
  slit_end = 1.6
  stop_bore = 6.4
  vent = 2.0
  outside = clear + wall * 2

  cap = lambda do
    lead = 1.0
    land = 1.0
    ramp = (clear - grip) / 2.0
    step = (clear - stop_bore) / 2.0
    close = (stop_bore - vent) / 2.0
    top = sleeve + step + room + close
    body = cylinder(diameter: outside, height: top - 3) +
           cylinder(diameter: outside, top_diameter: vent + 3, height: 3 + wall).move(z: top - 3)
    hollow = cylinder(diameter: grip + lead * 2, top_diameter: grip, height: lead + 0.01).move(z: -0.01) +
             cylinder(diameter: grip, height: land + 0.02).move(z: lead - 0.01) +
             cylinder(diameter: grip, top_diameter: clear, height: ramp).move(z: lead + land) +
             cylinder(diameter: clear, height: sleeve - lead - land - ramp + 0.02).move(z: lead + land + ramp - 0.01) +
             cylinder(diameter: clear, top_diameter: stop_bore, height: step).move(z: sleeve) +
             cylinder(diameter: stop_bore, height: room + 0.02).move(z: sleeve + step - 0.01) +
             cylinder(diameter: stop_bore, top_diameter: vent, height: close).move(z: sleeve + step + room) +
             cylinder(diameter: vent, height: wall + 2).move(z: top - 1)
    cut = box(outside + 2, slit, slit_long + 1).move(z: -1) +
          cylinder(diameter: slit_end, height: outside + 2).move(z: -(outside + 2) / 2.0).rotate(y: 90).move(z: slit_long)
    cuts = cut + cut.rotate(z: 60) + cut.rotate(z: 120)
    body - hollow - cuts
  end

  if view == 0
    part(:cap, color: :dark_red) { cap.call }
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
