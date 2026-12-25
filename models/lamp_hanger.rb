# A hanger that lets a clip light hang by its cord with the bulb pointing
# straight down.
#
# The light is a socket in a band of sheet metal, a strap that leaves the
# band at a right angle, and a spring clip on the end of the strap. The
# cord leaves the top of the socket and runs through an eyelet in one
# handle of the clip, so it cannot be led another way. Hung by the cord
# the light turns until its centre of mass is under the place where the
# cord last touches it.
#
# Use: the jaws of the clip bite the slotted end of the bar and the cord
# hangs from the gap of the clasp. Clasped on a handle, as view 1 shows,
# the bar points away from the socket and the light hangs askew.
#
# Measured with calipers:
#   handle: 21.02 wide at the tip, 31.05 further in, 4.89 high; cord:
#   6.18 wide, 3.48 thick; upper jaw 66.4 wide, lower jaw 74.54 wide.
#
# Read off photos, not measured (the band taken as 40 across):
#   - the cord leaves the clasp about 20 from the axis of the socket
#     toward the clip, 95 above the socket, 65 beyond the tips of the jaws
#   - the cord is about 230 long from the eyelet to its switch
#   - the light weighs about 0.5 kg
#
# To recompute when a size changes:
#   - the place the cord leaves stays where it is given above
#   - the neck of a slot is narrower than the cord is thick (3.0 < 3.48),
#     its seat wider (4.0)
#   - bar beside a slot at the tips of the jaws: 2 MPa at 0.5 kg with
#     the cord 35 to the side of the tips, along the layers
#   - printed lying on the side with the web down: every face is upright
#     except the lip, which overhangs by 0.8
#
# view 0 is the hanger laid down for printing, view 1 shows it clasped on
# a stand-in of the light, view 2 is the clasp alone, view 3 is a sketch
# of the jaws biting a bar (stand-ins drawn from photos, wrong in detail).
model 'lamp_hanger' do
  param :view, 0, range: 0..3, step: 1
  param :lift, 8, range: 0..25, step: 1
  param :hung_from, 5, range: 3..7, step: 1

  print_settings layer_height: 0.2
  plate_settings wall_loops: 4, sparse_infill_density: '25%'

  handle_high = 4.89
  handle_wide = 31.05
  cord_width = 6.18
  cord_thickness = 3.48

  thick = 6.0
  finger_thick = 8.0
  web = 6.0
  gap = handle_high + 0.6
  inside = handle_wide / 2.0 + 0.5
  open_side = -inside - 3
  rest_at = 12.0
  clasp_from = 22.0
  clasp_to = 38.0
  slot_from = -62.0
  pitch = 12.0
  slots = 7
  seat = 4.0
  neck = 3.0

  slope = 17.0
  turn = slope * Math::PI / 180
  tip_at = [-120.0, 87.9]
  on_handle = lambda do |along, off|
    [tip_at[0] + along * Math.cos(turn) + off * Math.sin(turn), tip_at[1] - along * Math.sin(turn) + off * Math.cos(turn)]
  end
  laid = ->(shape) { shape.rotate(y: slope).move(x: tip_at[0], z: tip_at[1]) }

  side = lambda do |points, wide, at = 0|
    prism(points, height: wide).rotate(x: 90).move(y: wide / 2.0 + at)
  end
  strip = lambda do |from, to, thick_of, wide|
    span = Math.hypot(to[0] - from[0], to[1] - from[1])
    nx = -(to[1] - from[1]) / span * thick_of / 2.0
    nz = (to[0] - from[0]) / span * thick_of / 2.0
    side.call([[from[0] - nx, from[1] - nz], [to[0] - nx, to[1] - nz],
               [to[0] + nx, to[1] + nz], [from[0] + nx, from[1] + nz]], wide)
  end

  rest = on_handle.call(rest_at, 0)
  clasp_end = on_handle.call(clasp_to, 0)
  low = rest[1] + lift
  high = low + thick
  bar_to = slot_from + pitch * (slots - 1) + 6
  wide = inside + web - open_side
  middle = (inside + web + open_side) / 2.0
  clasp_long = clasp_to - clasp_from
  clasp_at = (clasp_to + clasp_from) / 2.0
  slot_at = ->(n) { slot_from + pitch * (n - 1) }

  hanger = lambda do
    bar = side.call([rest, clasp_end, [clasp_end[0] + 10, low], [bar_to, low], [bar_to, high], [rest[0], high]], wide, middle)
    finger = box(clasp_long, wide, finger_thick).move(x: clasp_at, y: middle, z: -gap - finger_thick)
    wall = box(clasp_long, web, gap + finger_thick + 2).move(x: clasp_at, y: inside + web / 2.0, z: -gap - finger_thick)
    lip = box(clasp_long, 1.2, 0.8).move(x: clasp_at, y: open_side + 0.6, z: -gap)
    cuts = (1..slots).map do |n|
      box(seat, cord_width + 1, thick + 2).move(x: slot_at.call(n), z: low - 1) +
        box(neck, -open_side + 1, thick + 2).move(x: slot_at.call(n), y: (open_side - 1) / 2.0, z: low - 1)
    end.reduce { |sum, cut| sum + cut }
    bar + laid.call(finger + wall + lip) - cuts
  end
  bottom = on_handle.call(clasp_to, -gap - finger_thick)[1]
  on_bed = lambda do |shape, to|
    shape.rotate(x: -90).move(x: -(rest[0] + to) / 2.0, y: -(bottom + high) / 2.0, z: inside + web)
  end

  if view == 0
    part(:hanger, color: :ivory_white) { on_bed.call(hanger.call, bar_to) }
  elsif view == 2
    part :hanger, color: :ivory_white do
      on_bed.call(hanger.call & box(clasp_end[0] + 6 - rest[0], 100, 100).move(x: (clasp_end[0] + 6 + rest[0]) / 2.0, z: 40), clasp_end[0] + 6)
    end
  elsif view == 3
    bite = [17.0, 53.0]
    along = [-0.744, 0.668]
    across = [0.668, 0.744]
    on_bar = ->(far, off) { [bite[0] + along[0] * far + across[0] * off, bite[1] + along[1] * far + across[1] * off] }
    hung = on_bar.call(10, 0)
    eyelet = [88.0, -26.0]
    up = 135

    part(:hanger, color: :ivory_white) { strip.call(on_bar.call(-28, 0), on_bar.call(96, 0), thick, 43).move(z: up) }

    part :clip, color: :charcoal do
      band = cylinder(diameter: 40, height: 48).move(z: -52)
      bracket = strip.call([20, -35], [69, -40], 2.5, 15) + strip.call([69, -40], [83, -19], 2.5, 15)
      labelled = strip.call([168, 4], [88, 4], handle_high, handle_wide)
      upper_jaw = strip.call([88, 4], on_bar.call(0, 4.5), 2.5, 66.4)
      other = strip.call([116, -79], [83, -19], handle_high, handle_wide)
      lower_jaw = strip.call([83, -19], on_bar.call(0, -4.5), 2.5, 74.5)
      (band + bracket + labelled + upper_jaw + other + lower_jaw).move(z: up)
    end

    part :socket, color: :ivory_white do
      (cylinder(diameter: 38, height: 66).move(z: -66) + cylinder(diameter: 48, height: 6).move(z: -72) +
        cylinder(diameter: 120, top_diameter: 48, height: 60).move(z: -132)).move(z: up)
    end

    part :cord, color: :clear do
      under = on_bar.call(10, -8)
      run = lambda do |path, at|
        (0...path.size - 1).map { |n| strip.call(path[n], path[n + 1], cord_thickness, cord_width) }
                           .reduce { |sum, one| sum + one }.move(y: at)
      end
      (run.call([[0, 0], [40, 8], eyelet], 0) + box(cord_thickness, 44, cord_thickness).move(x: eyelet[0], y: 22, z: eyelet[1]) +
        run.call([eyelet, [70, 30], under], 44) + box(cord_thickness, 44, cord_thickness).move(x: under[0], y: 22, z: under[1]) +
        run.call([under, hung, [hung[0], 230]], 0)).move(z: up)
    end
  else
    part(:hanger, color: :ivory_white) { hanger.call }

    lean = 22 * Math::PI / 180
    joint = [-58.5, 34.0]
    on_arm = ->(far) { [joint[0] + Math.cos(lean) * far, joint[1] + Math.sin(lean) * far] }
    upper = ->(x) { tip_at[1] - Math.tan(turn) * (x - tip_at[0]) - 2.45 }
    pivot = [-63.0, upper.call(-63.0)]
    sheet = 2.5
    jaw_wide = 66.4
    tip = -12.0

    part :clip, color: :charcoal do
      band = cylinder(diameter: 40, height: 48) - cylinder(diameter: 38, height: 50).move(z: -1)
      strap = box(47, 5, 15).move(x: -42.5, z: 18)
      lower = strip.call(on_arm.call(-52), on_arm.call(67), sheet, 28)
      ears = [-13, 11].map { |at| side.call([on_arm.call(-6), on_arm.call(26), pivot], 2, at) }.reduce { |sum, one| sum + one }
      plate = prism([[0, -10.5], [40, -15.5], [70, -15.5], [70, 15.5], [40, 15.5], [0, 10.5]], height: handle_high).move(z: -handle_high)
      handle = laid.call(plate - cylinder(diameter: 8, height: handle_high + 2).move(x: 5.5, z: -handle_high - 1))
      jaw = strip.call([pivot[0] + 10, upper.call(pivot[0] + 10)], [tip, upper.call(tip)], sheet, jaw_wide)
      folds = [-jaw_wide / 2.0, jaw_wide / 2.0 - 2].map do |at|
        side.call([[pivot[0] + 10, upper.call(pivot[0] + 10)], [tip, upper.call(tip)],
                   [tip, upper.call(tip) - 6], [pivot[0] + 10, upper.call(pivot[0] + 10) - 13]], 2, at)
      end.reduce { |sum, one| sum + one }
      band + strap + lower + ears + handle + jaw + folds
    end

    part :socket, color: :ivory_white do
      cylinder(diameter: 38, height: 50) + cylinder(diameter: 48, height: 6).move(z: -6)
    end

    part :cord, color: :clear do
      down = slot_at.call(hung_from - 2)
      up = slot_at.call(hung_from)
      under = low - 2.5
      over = high + 2.5
      eyelet = [-72, 46]
      beside = open_side - 3.5
      run = lambda do |path, at|
        (0...path.size - 1).map { |n| strip.call(path[n], path[n + 1], cord_thickness, cord_width) }
                           .reduce { |sum, one| sum + one }.move(y: at)
      end
      across = lambda do |at|
        box(cord_thickness, -beside, cord_thickness).move(x: eyelet[0], y: beside / 2.0, z: at - cord_thickness / 2.0)
      end
      run.call([[0, 51], [-40, 53], eyelet], 0) + across.call(eyelet[1]) +
        run.call([eyelet, [eyelet[0], over]], beside) + across.call(over) +
        run.call([[eyelet[0], over], [down - 3, over], [down, under], [up, under], [up, 170]], 0)
    end
  end
end
