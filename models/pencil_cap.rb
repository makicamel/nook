# A cap for the sharpened end of a pencil, for any ordinary pencil rather
# than one that was measured.
#
# What it has to do: stay on the pencil in a pencil case, come off by
# hand, and keep the point from touching anything, the cap included.
#
# The open end is a sleeve cut into four fingers by slits. Its bore
# narrows from wide at the mouth to narrow at its far end, so a pencil of
# any thickness in between goes in until it meets the bore, and a little
# further as it pushes the fingers apart; they hold it by rubbing. Past
# the sleeve the bore steps in to stop_bore, narrower than the wood: a
# thin pencil goes all the way and the cone of its point sits on that
# step. Either way the point hangs free in the room beyond. A hole
# through the tip lets air through, as pen caps have in case one is
# swallowed.
#
# Assumed, not measured: pencils are at most 8 across (recalled from the
# Japanese standard for pencils, not looked up); a hexagonal one is about
# 7.0 to 7.2 across its flats and 7.6 to 8.0 across its rounded corners,
# a round one 7.0 to 7.5; a sharpener leaves a cone about 21 long, a long
# point up to 30.
#
# Conditions to recompute when a size changes:
#   - narrow < thinnest pencil and wide > thickest: 7.0 and 8.3 against
#     7.0 to 8.0
#   - stop_bore < narrow, so that the wood of a thin pencil stops on the
#     step and not its point
#   - how deep a pencil goes before it takes more than about 4 N on each
#     finger: 8.0 across about 8, 7.8 about 11, 7.6 about 14, 7.2 and
#     thinner to the step. The thickest sit shallow and can rock.
#   - the point stays clear: the deepest a point reaches is the step plus
#     what is left of a 30 cone, 25.3, against room 27
#   - printed standing on the open end: the step and the inside of the tip
#     slope at 45 degrees, nothing needs support. The mouth is chamfered
#     for the first layer spreading on the bed.
#
# view 0 is the cap, view 1 shows it cut open on a stand-in pencil.
model 'pencil_cap' do
  param :view, 0, range: 0..1, step: 1
  param :room, 27, range: 20..35, step: 1

  print_settings layer_height: 0.12, wall_loops: 3, sparse_infill_density: '100%'

  wide = 8.3
  narrow = 7.0
  wall = 1.2
  sleeve = 20.0
  slit = 0.8
  slit_long = 18.0
  stop_bore = 6.4
  vent = 2.0
  outside = wide + wall * 2

  cap = lambda do
    step = (narrow - stop_bore) / 2.0
    close = (stop_bore - vent) / 2.0
    top = sleeve + step + room + close
    body = cylinder(diameter: outside, height: top - 3) +
           cylinder(diameter: outside, top_diameter: vent + 3, height: 3 + wall).move(z: top - 3)
    hollow = cylinder(diameter: wide + 1.2, top_diameter: wide, height: 0.6).move(z: -0.01) +
             cylinder(diameter: wide, top_diameter: narrow, height: sleeve + 0.02).move(z: -0.01) +
             cylinder(diameter: narrow, top_diameter: stop_bore, height: step).move(z: sleeve) +
             cylinder(diameter: stop_bore, height: room + 0.02).move(z: sleeve + step - 0.01) +
             cylinder(diameter: stop_bore, top_diameter: vent, height: close).move(z: sleeve + step + room) +
             cylinder(diameter: vent, height: wall + 2).move(z: top - 1)
    cuts = box(outside + 2, slit, slit_long + 1).move(z: -1) + box(slit, outside + 2, slit_long + 1).move(z: -1)
    body - hollow - cuts
  end

  if view == 0
    part(:cap, color: :dark_red) { cap.call }
  else
    part(:cap, color: :dark_red) { cap.call - box(20, 20, 80).move(y: -10, z: -1) }
    part :pencil, color: :ivory_white do
      flats = 7.1
      across = 7.8
      far = flats / 2.0 / Math.cos(Math::PI / 6)
      hex = (0...6).map { |n| [far * Math.cos(Math::PI / 3 * n), far * Math.sin(Math::PI / 3 * n)] }
      wood = prism(hex, height: 60) & cylinder(diameter: across, height: 60)
      seat = 11.0
      wood.move(z: seat - 60) + cylinder(diameter: across, top_diameter: 0.6, height: 21).move(z: seat)
    end
  end
end
