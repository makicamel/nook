# A claw clip for a thick lock of hair. It prints as one piece, standing
# on its end, and needs no assembly.
#
# Seen from its end there are two arms: above the middle each is a jaw,
# below it a handle. They turn on a pin that stands in the middle over
# the whole length. At the upper end of the print the left arm holds the
# pin with a neck and the right arm turns on it with a socket, so the
# turning does not depend on the spring.
#
# The spring is a band wound around the pin like the spring of a clock,
# in the lower part of the print: it starts on the right arm, goes around
# the pin a little more than twice and ends on the pin. Pinching the
# handles unwinds it. There neither arm reaches the pin, and the pin
# carries the force of the band up to the neck.
#
# A band printed in one piece presses with nothing in the shape it is
# printed in. So each jaw is printed 8 degrees further shut than hair
# that fills the room lets it shut, and the band presses on such hair
# from there on. Empty, the clip rests as printed and the band carries
# nothing.
#
# The arms are thin shells. Over the spring each arm has a floor, a piece
# of a ring about the pin; the two floors slide past each other and keep
# the hair out of the spring. From its floor a jaw goes up as a wall and
# turns onto the roof, a circle about the pin. The teeth are fins on that
# roof that point at the other jaw and pass between its teeth.
#
# Limits found by printing in PLA:
# - a band bent 1.0 % or more stays bent; one bent 0.88 % comes back
# - pressed with a reckoned 1.1 N the clip falls off when the head is
#   shaken; 2.7 N holds
# - jaws that open 10 at the points of the teeth open too little
# - a room of 18 by 12 is too small for the hair
#
# CHECKS (recalculate all of them when a size changes)
#
# With the default sizes, on the mesh, .claude/checks/hair_clip. The
# forces are reckoned with 2000 N/mm2. PLA is nearer 3000, so the clip
# presses about half again as hard as the numbers here, as did the prints
# they are compared with.
# - Without the band the clip is two bodies, 0.42 apart at least, at the
#   pin, and no part of one arm is right above the other within 2 layers
#   (gaps.rb). Sliced, the lines are 0.39 apart at least (gpieces.rb).
# - Turning one arm against the other about the pin: shut further, the
#   teeth meet after 1.5 degrees; open, nothing meets within 64 degrees,
#   and the ends of the handles are drawn to meet at 68, 34 each
#   (gaps.rb).
# - The band is 148 long. Wide open, 34 degrees each from the print, it
#   bends 0.88 % at most, with 352 N mm, about 15 N from each finger 24
#   below the pin; the turns stay 0.91 apart, the band 0.92 from the
#   right arm and 0.66 from the left (spiralcheck.rb, woundclear.rb).
#   Sliced, the turns are apart down to the first layer, also with every
#   line drawn 0.4 wider (gspiral.rb).
# - The band turns the jaws back with 5.2 N mm for each degree between
#   the arms. Reckoned, not measured on the mesh: hair that fills the
#   room, 38 wide and 22 high, holds each jaw 8 degrees open and is
#   pressed with about 1.8 N; hair that holds each jaw 7 degrees further
#   open, with about 3.5 N. As printed the room is about 27 wide.
# - A tooth is 23 long over the roof. With hair that fills the room the
#   teeth of the two jaws still reach about 5 past each other; they stop
#   doing so when each jaw is held about 4 degrees further open. Teeth
#   that lie beside each other each take as much of the length of the
#   clip as they reach past each other, so longer teeth mean fewer teeth
#   or a jaw printed less far shut.
# - Wide open the pin is twisted with about 8 N/mm2 and the neck bent
#   with about 10 N/mm2 (scaled from an earlier print, not recalculated).
# - Nothing starts in the air except the lower edge of the tabs
#   (hangcheck.rb), and sliced, support stands under the tabs alone
#   (gsupport.rb). The neck and the socket start above the band on
#   45 degree rises.
#
# Everything prints standing on its end, so the band is bent across its
# layers. The lower flank of a tooth rises at 45 degrees. The lower edge
# of a tab starts 37 above the bed and is printed on support, which is
# broken off. The bottom corner of the body is an arc that leaves the bed
# at 45 degrees and turns upright.
#
# Small round and ruby-shaped holes are scattered over the walls of the
# jaws. The point of a ruby is toward the teeth, which is down when the
# clip is held with its teeth down.
model 'hair_clip' do
  # Three wall loops fill the shells. The band of the spring is three lines
  # thick. Support is for the lower edge of the tabs alone, and stands on
  # the bed.
  print_settings layer_height: 0.2,
                 wall_loops: 3,
                 top_shell_layers: 5,
                 sparse_infill_density: '15%',
                 enable_support: 1,
                 support_type: 'normal(auto)',
                 support_on_build_plate_only: 1,
                 support_threshold_angle: 30

  # How long the clip is.
  param :clip_length, 110, range: 30..160
  # The teeth: how many each jaw has, and how far a tooth may reach over
  # the roof toward the other jaw at most. As printed, the lower flank of
  # a tooth rises at 45 degrees and the upper one falls steeply. A tooth
  # that would not leave room for the teeth of the other jaw, or would run
  # into the other jaw as printed, is made shorter.
  param :teeth, 3, range: 2..6
  param :tooth_depth, 30, range: 0..30
  # How far to each side the point and the foot of a tooth are rounded.
  param :tooth_round, 0.8, range: 0.0..2.0, step: 0.1
  # As printed: how much room is left between a tooth and the next tooth
  # of the other jaw.
  param :tooth_space, 1.5, range: 0.6..3.0, step: 0.1
  # With each jaw held open by shut_angle: how high the room for the hair
  # is, from its floor to the roof, and how wide it is where the jaws
  # bulge out the most.
  param :hair_room, 22, range: 2.0..26.0, step: 0.5
  param :hair_width, 38, range: 8..44
  # How much further shut than that each jaw is printed. Hair that fills
  # the room holds each jaw open by this much, and the spring presses on
  # it. More presses harder and leaves shorter teeth.
  param :shut_angle, 8, range: 0..14
  # The spring: how thick its band is, how far from the middle its
  # outer turn starts, and how much of the length of the clip it takes,
  # from the bed up. Thicker and wider press harder, and thicker bends
  # less far before it gives. 0 leaves the spring out.
  param :spring_thickness, 1.70, range: 0.0..2.0, step: 0.02
  param :spring_radius, 12.0, range: 6.0..13.0, step: 0.1
  param :spring_width, 52, range: 10..90
  # The hinge above the spring: how thick the pin is, and how far the socket
  # stays from it all around. Less than 0.3 may print as one piece.
  param :pin_diameter, 6, range: 4.0..6.0, step: 0.5
  param :hinge_gap, 0.4, range: 0.3..0.6, step: 0.05
  # How far each arm can turn from where hair that fills the room holds
  # it, before the ends of the handles meet.
  param :open_angle, 26, range: 15..32
  # How far below the hinge the handles end, and how thick the shells are.
  param :handle_length, 30, range: 14..30
  # How deep the hollow for the finger is in the outer side of a handle.
  # The end of the handle stands out past it and keeps the finger from
  # sliding off.
  param :handle_hollow, 2.2, range: 0.0..4.0, step: 0.2
  param :shell, 1.8, range: 1.2..3.0, step: 0.1
  # How thick the jaws are above the floor. They carry less than the
  # handles, and thinner jaws make the clip lighter.
  param :jaw_shell, 1.4, range: 1.2..3.0, step: 0.1
  # Seen from the side: how wide a tab is, and how round its two corners
  # are.
  param :tab_width, 36, range: 16..50
  param :tab_round, 10, range: 0..12
  # How large the scattered round holes and ruby-shaped holes are.
  param :dot_size, 2.4, range: 0.0..3.0, step: 0.2
  param :gem_size, 3.6, range: 0.0..4.0, step: 0.2

  length = clip_length

  # Outlines are drawn counter-clockwise.
  turned = lambda do |outline|
    area = (0...outline.size).reduce(0) { |sum, index| sum + outline[index - 1][0] * outline[index][1] - outline[index][0] * outline[index - 1][1] }
    area < 0 ? outline.reverse : outline
  end

  # A band along a line of points, seen from the end of the clip: left of
  # the line by one amount and right of it by another.
  band = lambda do |points, left, right|
    sides = (0...points.size).map do |index|
      before = points[[index - 1, 0].max]
      after = points[[index + 1, points.size - 1].min]
      along = [after[0] - before[0], after[1] - before[1]]
      reach = Math.sqrt(along[0]**2 + along[1]**2)
      unit = [-along[1] / reach, along[0] / reach]
      [[points[index][0] + unit[0] * left, points[index][1] + unit[1] * left],
       [points[index][0] - unit[0] * right, points[index][1] - unit[1] * right]]
    end
    prism(turned.call(sides.map { |side| side[1] } + sides.map { |side| side[0] }.reverse), height: length)
  end
  strip = lambda { |points, thickness| band.call(points, thickness / 2.0, thickness / 2.0) }

  # A smooth line through the given points, as many more points.
  smooth = lambda do |points|
    ends = [points.first] + points + [points.last]
    line = (1...ends.size - 2).map do |index|
      (0...8).map do |step|
        t = step / 8.0
        (0..1).map do |axis|
          a, b, c, d = ends[index - 1][axis], ends[index][axis], ends[index + 1][axis], ends[index + 2][axis]
          0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t)
        end
      end
    end
    line.reduce { |sum, piece| sum + piece } + [points.last]
  end

  # Points on a circle about the pin, and a piece of a ring about it.
  # Angles are in degrees from the right, counter-clockwise.
  on_ring = lambda do |radius, from, to, steps|
    (0..steps).map do |step|
      angle = (from + (to - from) * step / steps.to_f) * Math::PI / 180
      [radius * Math.cos(angle), radius * Math.sin(angle)]
    end
  end
  sector = lambda do |inner, outer, from, to|
    steps = ((to - from) / 4.0).ceil
    prism(turned.call(on_ring.call(outer, from, to, steps) + on_ring.call(inner, to, from, steps)), height: length)
  end

  # Each arm is drawn as hair that fills the room holds it, the left arm
  # with its jaw to the left. For the print the arms are turned shut by
  # shut_angle each. The spring is drawn as printed.
  swing = 2 * shut_angle

  # The spring: a band in a spiral about the origin. Seen from the end
  # with the jaws up, it starts on the right arm, up and to the right of
  # the middle, goes down the right side, under the middle and up the left
  # side, and on around to the pin.
  # One turn of the band is 1.0 from the next. Going in, the band turns the
  # way the right arm turns as the clip opens, so opening unwinds it and
  # its turns move apart. Wound tighter they would lean on each other.
  ring_pitch = spring_thickness + 1.0
  pin_radius = pin_diameter / 2.0
  outer_radius = spring_radius
  inner_radius = pin_radius + 0.3 + spring_thickness / 2.0
  # Unwound, the band reaches about 1.7 further out. The arms keep their
  # place when the band is made thinner or left out.
  wall = outer_radius + 3.0
  side_x = wall + shell / 2.0
  outer_from = 48
  ring_sweep = (outer_radius - inner_radius) / ring_pitch * 360
  # A few degrees more at the outer end put it inside the bridge. At the
  # inner end the band runs into the pin over a sixth of a turn.
  ring_steps = (ring_sweep / 4).round
  ring_line = (0..ring_steps).map do |step|
    sweep = -3 + (ring_sweep + 3) * step / ring_steps.to_f
    radius = outer_radius - ring_pitch * sweep / 360
    angle = (outer_from - sweep) * Math::PI / 180
    [radius * Math.cos(angle), radius * Math.sin(angle)]
  end
  ring_line += (1..12).map do |step|
    radius = inner_radius - (inner_radius - pin_radius + 0.4) * step / 12.0
    angle = (outer_from - ring_sweep - 60 * step / 12.0) * Math::PI / 180
    [radius * Math.cos(angle), radius * Math.sin(angle)]
  end
  # Above the band the hinge needs room for its 45 degree rises and a few
  # layers of socket all around the pin.
  hinge_height = wall + pin_radius + hinge_gap + 1.5 + 4.0
  band_top = [spring_width, length - hinge_height].min
  ring = strip.call(ring_line, [spring_thickness, 0.02].max) & box(200, 200, band_top)

  # Over the spring, each arm has a floor for the room for the hair: a
  # piece of a ring about the pin. The floor of the right arm lies outside
  # that of the left, and they slide past each other. They overlap from
  # the print to wide open, so hair does not get into the spring. The
  # right arm holds the outer end of the band with a bridge, below where
  # the floor of the left arm comes to.
  left_low = wall
  left_high = left_low + 1.2
  right_low = left_high + 0.6
  right_high = right_low + 1.2
  right_to = 149 - swing
  left_to = right_to - 2 * open_angle - 5
  left_floor = sector.call(left_low, left_high, left_to, 180)
  right_floor = sector.call(right_low, right_high, -14, right_to)
  bridge_at = (outer_from - shut_angle) * Math::PI / 180
  bridge = strip.call([[(outer_radius - 0.8) * Math.cos(bridge_at), (outer_radius - 0.8) * Math.sin(bridge_at)],
                       [(right_low + 0.3) * Math.cos(bridge_at), (right_low + 0.3) * Math.sin(bridge_at)]], 2.2)

  # A shape drawn on the side of the clip, as [from the handles to the jaws,
  # along the clip], and one drawn on it seen from the teeth, as [across,
  # along the clip]. Both go through the whole clip.
  from_side = lambda { |outline| prism(turned.call(outline), height: 200).rotate(x: 90).rotate(z: 90).move(x: -100) }
  from_teeth = lambda { |outline| prism(turned.call(outline), height: 200).rotate(x: 90).move(y: 100) }

  # The hinge. The pin stands in the middle of the band, over the whole
  # length, and the band ends on it. The band goes all the way around the
  # pin, so neither arm reaches the pin beside the band: above the band the
  # left arm holds the pin with a neck under its floor, and the right arm
  # turns on it with a socket. Both start in the air there. The neck grows
  # at 45 degrees from the pin and from the floor until the two meet. The
  # underside of the socket rises at 45 degrees from the wall of the right
  # arm. The socket is open where the neck is, from the print to wide open.
  pin = cylinder(diameter: pin_diameter, height: length)
  neck_from = 0.1
  neck_to = neck_from + 3.0
  neck_low = 3.6
  neck_high = left_low + 0.5
  rise_from = band_top + 1.0
  rise_height = length + 1 - rise_from
  neck_rise = from_side.call([[-3, rise_from], [1.5, rise_from], [1.5 + rise_height, rise_from + rise_height], [-3, rise_from + rise_height]]) +
              from_side.call([[left_low + 0.1, rise_from], [left_high + 3, rise_from], [left_high + 3, rise_from + rise_height], [left_low + 0.1 - rise_height, rise_from + rise_height]])
  neck = box(neck_to - neck_from, neck_high - neck_low, length).move(x: (neck_from + neck_to) / 2.0, y: (neck_high + neck_low) / 2.0)
  # The neck carries all the force of the band from the pin to the left
  # arm, so it is 3 wide down to the pin.
  stem = prism([[-1.0, 2.0], [1.8, 2.0], [neck_to, neck_low + 0.3], [neck_from, neck_low + 0.3]], height: length)
  neck = (neck + stem) & neck_rise
  socket_inside = pin_radius + hinge_gap
  socket_outside = socket_inside + 1.5
  bore = cylinder(diameter: socket_inside * 2, height: length)
  open_from = 36 - swing
  open_to = 111 + 2 * open_angle
  way = prism([[0, 0]] + on_ring.call(socket_outside * 1.3, open_from, open_to, 24), height: length)
  web = box(side_x - socket_inside - 0.9, 3.2, length).move(x: (side_x + socket_inside + 0.9) / 2.0, y: -1.2)
  rise = from_teeth.call([[wall, rise_from], [60, rise_from], [60, length + 1], [wall - (length + 1 - rise_from), length + 1]])
  # Left of the pin, the socket grows at 45 degrees from below as well: the
  # rise from the wall alone would close its inner side over the pin almost
  # flat, and the slicer put support there, down between the pin and the
  # band.
  turn_from = rise_from + wall + socket_inside + 1.2
  turn = from_side.call([[-10, turn_from - 10], [-10, length + 1], [length + 1 - turn_from, length + 1]]) + box(100, 100, length).move(x: 50)
  socket = (cylinder(diameter: socket_outside * 2, height: length) + web - bore - way) & rise & turn

  # A handle goes down from beside the spring and leans out a little, with
  # a hollow in its outer side for the finger: the first prints had none
  # and the finger slid on them. The round ends of the two handles meet
  # when each arm has turned open_angle from where it is drawn.
  ball = 3.0
  handle_end = handle_length * Math.tan(open_angle * Math::PI / 180) + ball / 2.0
  # Between the spring and its end the handle bows in, deepest three
  # quarters of the way down, where the finger presses.
  handle_at = ->(down) { side_x + (handle_end - side_x) * (down - 4) / (handle_length - 4.0) }
  shallow = 4 + (handle_length - 4) * 0.33
  deep = 4 + (handle_length - 4) * 0.7
  handle_line = [[side_x, 2], [side_x, -4], [handle_at.call(shallow) - handle_hollow * 0.5, -shallow],
                 [handle_at.call(deep) - handle_hollow, -deep], [handle_end, -handle_length]]
  handle = lambda do |side|
    strip.call(smooth.call(handle_line.map { |point| [side * point[0], point[1]] }), shell) +
      cylinder(diameter: ball, height: length).move(x: side * handle_end, y: -handle_length)
  end

  # A jaw goes up from its floor, swells out, and at its rail turns onto
  # the roof: a circle about the pin, so the teeth of the two jaws stay on
  # one roof as the arms turn, and pass between each other. inset takes
  # that much off its outer side.
  base = right_high
  top = base + hair_room + jaw_shell
  roof = top - jaw_shell / 2.0
  bulge = hair_width / 2.0 + jaw_shell / 2.0
  # The rail is where the wall of a jaw meets the roof: this far from
  # straight up, seen from the pin.
  rail = Math.asin(bulge / roof)

  # The teeth lie on the roof and point at the other jaw. Along the clip a
  # tooth is a fin: as printed its lower flank rises at 45 degrees to the
  # point and its upper flank falls steeply, and point and foot are
  # rounded. A tooth of one jaw lies between two of the other. As printed
  # its point stops short of the valley of the other jaw.
  tooth_pitch = length / teeth.to_f
  tooth_fall = 2.5
  tooth_width = 1 + 1 / tooth_fall
  tooth_drop = (1 + tooth_fall) * tooth_round / 4.0
  valley = 1.2
  # As printed, the rails are this far apart along the roof. Where a tooth
  # of one jaw lies beside a tooth of the other, each takes as much of the
  # length of the clip as it reaches past that place, so the two together
  # can lie beside each other over no more than half the pitch.
  span = 2 * (rail - shut_angle * Math::PI / 180) * roof
  depth = [tooth_depth, span - valley - tooth_space, (span - tooth_space + tooth_pitch / tooth_width) / 2.0,
           (span - tooth_space + tooth_pitch / 2.0) / 2.0].min
  depth = [depth, 0.1].max
  sharp = lambda do |peaks, along|
    peaks.map { |peak| along < peak ? depth + tooth_drop - (peak - along) : depth + tooth_drop - (along - peak) * tooth_fall }.push(valley - 0.5).max
  end
  rounding = (tooth_round * 8).round
  reach_of = lambda do |peaks, along|
    (-rounding..rounding).map { |step| sharp.call(peaks, along + step / 8.0) }.reduce(0) { |sum, reach| sum + reach } / (2 * rounding + 1).to_f
  end
  # What a jaw keeps: its wall and the roof up to the valleys, and beyond
  # them what lies on its own side of the edge of its teeth. back moves that edge back.
  edge_of = lambda do |peaks, side, back|
    points = (0..((length + 2) * 8).to_i).map do |step|
      along = step / 8.0 - 1
      [side * roof * Math.sin(rail - (reach_of.call(peaks, along) - back) / roof), along]
    end
    from_teeth.call([[side * 60, -1]] + points + [[side * 60, length + 1]]) +
      box(200, 200, length).move(x: side * 100).rotate(z: -side * (rail - valley / roof) * 180 / Math::PI)
  end
  left_peaks = (0...teeth).map { |number| tooth_pitch * (number + 0.44) }
  right_peaks = (0...teeth).map { |number| tooth_pitch * (number + 0.94) }

  roof_steps = ((depth + 2) / roof / 0.09).ceil
  jaw = lambda do |side, inset|
    foot = (side > 0 ? right_low + right_high : left_low + left_high) / 2.0
    line = [[foot * Math.cos(0.21), foot * Math.sin(0.21)], [bulge - 0.8, 9.5], [bulge + 0.4, roof * Math.cos(rail) * 0.55], [bulge + 0.2, roof * Math.cos(rail) * 0.8]]
    line += (0..roof_steps).map do |step|
      angle = rail - (depth + 2) / roof * step / roof_steps.to_f
      [roof * Math.sin(angle), roof * Math.cos(angle)]
    end
    line = smooth.call(line.map { |point| [side * point[0], point[1]] })
    # Going up the right jaw, its outer side is to the right of the line.
    side > 0 ? band.call(line, jaw_shell / 2.0, jaw_shell / 2.0 - inset) : band.call(line, jaw_shell / 2.0 - inset, jaw_shell / 2.0)
  end

  # The edge of a jaw is cut straight through the shell, and its outer
  # corner, which faces the head, is taken off: the outer part of the shell
  # ends tooth_edge further back.
  tooth_edge = 0.6
  jaw_of = lambda do |peaks, side|
    (jaw.call(side, 0) & edge_of.call(peaks, side, tooth_edge)) + (jaw.call(side, tooth_edge) & edge_of.call(peaks, side, 0))
  end

  # Seen from the side, the body ends just under the spring, and a tab goes
  # on from there to the end of the handle.
  low = -handle_length - ball / 2.0
  shoulder_round = 4.0
  corner = shoulder_round * 1.4
  shoulder = -wall - 0.6
  tab = [tab_width, length - 2 * corner].min
  round = [[tab_round, tab / 2.0, shoulder - low].min, 0.05].max

  # A ruby seen from its side, its point toward the teeth, drawn as [along
  # the jaw, along the clip]. As printed, the roof of a hole in this shape
  # closes at 45 and 50 degrees.
  gem = lambda do |up, along, size|
    [[0, -0.4], [0.5, 0.2], [0.3, 0.4], [-0.3, 0.4], [-0.5, 0.2]].map { |point| [up - point[1] * size, along + point[0] * size] }
  end

  # An arm seen from the side. The body is as long as the clip, from the
  # shoulders to the teeth. The arc of its bottom corner has a larger
  # radius and is cut off by the bed where it leans 45 degrees. The tab is
  # in the middle, with two round corners.
  arc = lambda do |center, radius, from, to|
    (0..10).map do |step|
      angle = (from + (to - from) * step / 10.0) * Math::PI / 180
      [center[0] + radius * Math.cos(angle), center[1] + radius * Math.sin(angle)]
    end
  end
  middle = length / 2.0
  high = top + 5
  outline = [[high, 0], [high, length]] +
            arc.call([shoulder + shoulder_round, length - shoulder_round], shoulder_round, 90, 180) +
            [[shoulder, middle + tab / 2.0]] +
            arc.call([low + round, middle + tab / 2.0 - round], round, 90, 180) +
            arc.call([low + round, middle - tab / 2.0 + round], round, 180, 270) +
            [[shoulder, middle - tab / 2.0]] +
            arc.call([shoulder + corner, corner * 0.7071], corner, 180, 225)
  silhouette = from_side.call(outline)

  # Holes through the walls of both jaws, scattered in two rows: round
  # ones, and some in the shape of a ruby, drawn as [up the jaw, along the
  # clip].
  holes = ((length - 10) / 5.5).to_i
  sides_only = box(40, 200, length).move(x: outer_radius + 20) + box(40, 200, length).move(x: -outer_radius - 20)
  spots = (0...holes).map do |number|
    along = 6 + number * (length - 12) / (holes - 1.0)
    up = base + hair_room * (number % 2 == 0 ? 0.28 : 0.56)
    hole = if number % 3 == 1
             gem.call(up, along, gem_size)
           else
             (0...16).map { |step| [up + dot_size / 2.0 * Math.cos(step * Math::PI / 8), along + dot_size / 2.0 * Math.sin(step * Math::PI / 8)] }
           end
    from_side.call(hole) & sides_only
  end.reduce { |sum, hole| sum + hole }

  # PLA: a print in it with a band that bent 0.88 % came back all but shut.
  part :clip, color: :charcoal do
    left = (handle.call(-1) + left_floor + neck + pin + jaw_of.call(left_peaks, -1) - spots) & silhouette
    right = (handle.call(1) + right_floor + bridge + socket + jaw_of.call(right_peaks, 1) - spots) & silhouette
    arms = left.rotate(z: -shut_angle) + right.rotate(z: shut_angle)
    arms += ring if spring_thickness > 0
    arms & box(200, 200, length)
  end
end
