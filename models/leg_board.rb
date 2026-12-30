# A SKADIS-compatible pegboard on the lowest stage of a desk leg (FlexiSpot
# E3, thickest stage at the bottom), on the face that looks at the other
# leg.
#
# Three rails cross the column and carry eight tiles, four across and two
# up. A rail is longer than the bed, so it is two rows of bars screwed on
# each other, with their ends 80 apart: one row runs through everywhere.
# Behind each rail a yoke goes round the column and is screwed to the rail
# from the front, before the tiles are on. The lowest yoke stands on the
# foot, so nothing relies on friction to stay up. Ribs hold the tiles off
# the rails, between two columns of slots, to leave room for hooks.
#
# The head of a tile screw sits in a seat in the front of the tile, under a
# cap held by the fit of its ring. A flush cap fills the seat and comes out
# with strong adhesive tape. A button cap is wider and lies on the tile, with
# two gaps under its rim for a fingernail or tweezers.
#
# piece 0 is the board on a stand-in of the leg, piece 1 the same without
# the tiles. As printed: 2 a tile (8), 3 an upper bar (6), 4 an upper bar
# beside the column (6), 5 a lower bar (6), 6 the lower bar in front of the
# column (3), 7 a lower bar at the end (6), 8 a yoke (3), 9 a flush cap,
# 10 a button cap (32 of the two together). The bars right of the column
# are the ones left of it turned upside down.
#
# Screws: 4 mm pan head tapping screws, 40 long in the bars and flanges, 16
# long with a head 7 across in the tiles. They take best in a hole of 3.6
# that lies on its side in the print, and of 3.9 in an upright one.
#
# Measured: column 100.9 along the foot and 61.2 across, foot 680 long,
# 81.2 wide and 27 thick, its top 36 above the floor. The stage ends 492
# above the floor, and has a hole or screw head on a narrow face about 25
# below that.
#
# Not measured:
#   - room behind the board: 12
#   - slot pattern: 5 x 15 slots, 40 apart in a column, the next column 20
#     over and 20 up, in a board 5 thick, as makers of compatible boards have
#     it
#   - load: 2 kg of tools, a push of 50 N on the outer edge
#   - stiffness of the print: 2500 MPa
#
# To recompute when a size changes:
#   - a tile and a bar fit the 180 bed
#   - a tile is a multiple of 40, so the slots run on across the seams
#   - a tile turned upside down has the same slots, and its screws, 18 and
#     148 up, meet the middle of a bar in every rail
#   - a rib is narrower than the 15 between two columns of slots
#   - the board clears the foot: 30 to 350 above the floor, 37 in front of
#     the column
#   - a push of 50 N on the outer edge moves the board about 3, puts 125 N
#     on each screw where a row ends and pulls each flange screw with 22 N
#   - a flange screw clears the screws that join the rows by 10, its head is
#     sunk in the bar, and its tip, 19 in, stays inside the flange
#   - the yoke is 1 shallower than the column, so its screws can be tightened
#   - an upright corner of a yoke is rounded by less than half its wall, or
#     the wall is left out of the mesh
#   - the corner of a tile is rounded by no more than the 6 to the nearest
#     bar, or the bar shows
#   - 1.2 of tile is left under a screw head, which holds 200 N, 1.3 of it all
#     round the hole
#   - the ring of a cap clears the screw head by 0.2 and is 0.2 narrower
#     than the seat. 0.1 is too tight to pull out in PLA Matte and PLA Pure
#   - a button is less than 15 wide, or it covers a slot. It stands 2.4 out,
#     so a screw behind a holder or a hook takes a flush cap
model 'leg_board' do
  param :piece, 0, range: 0..10, step: 1

  print_settings layer_height: 0.2
  plate_settings wall_loops: 4, sparse_infill_density: '25%'

  column_along = 100.9
  column_across = 61.2
  stage_top = 492.0
  foot = [680.0, 81.2, 27.0]
  foot_top = 36.0

  tile = 160.0
  across = 4
  rows = 2
  board_thick = 5.0
  corner = 6.0
  edge_round = 2.5
  bar_corner = 3.0
  yoke_corner = 2.8
  rib_round = 1.2
  slot_wide = 5.0
  slot_high = 15.0
  pitch = 40.0
  behind = 12.0
  screws_from_seam = [30.0, 130.0]
  screws_up = [18.0, 148.0]
  screw_hole = 4.5
  tile_hole = 4.3
  seat = 10.0
  seat_deep = 3.8
  cap_wide = 9.8
  cap_face = 0.8
  cap_ring = 1.2
  cap_round = 1.2
  button_wide = 14.6
  button_thick = 2.4
  button_round = 1.0
  nail_high = 1.2
  nail_deep = 2.0
  pilot = 3.6
  pilot_upright = 3.9

  bar_deep = 25.0
  bar_high = 24.0
  rib_wide = 10.0
  lap = 80.0
  rail_from_edge = 30.0
  yoke_wall = 6.0
  yoke_slack = 0.5
  flange = 12.0
  flange_thick = 21.0
  flange_hole = 19.5
  head = 9.0
  head_deep = 4.0
  flange_gap = 1.0

  half_wide = tile * across / 2.0
  board_from = foot_top - (rail_from_edge - bar_high)
  rails_at = [board_from + rail_from_edge, board_from + tile, board_from + tile * rows - rail_from_edge]
  yoke_inside = column_along / 2.0 + yoke_slack
  yoke_outside = yoke_inside + yoke_wall
  flange_screws_at = [-(yoke_outside + 5), yoke_outside + 5]
  upright = ->(shape) { shape.rotate(x: 90) }
  sum = ->(shapes) { shapes.reduce { |all, one| all + one } }

  # A box centred like box, with every edge rounded
  rounded_by = lambda do |wide, deep, high, upright_round, edge|
    square = [[-wide / 2.0, -deep / 2.0], [wide / 2.0, -deep / 2.0], [wide / 2.0, deep / 2.0], [-wide / 2.0, deep / 2.0]]
    rings = nil
    (0..6).each do |n|
      turn = Math::PI / 2 * n / 6
      inset = edge - edge * Math.sin(turn)
      rise = edge - edge * Math.cos(turn)
      ring = prism(square, height: 0.01, offset: -inset, corner_radius: upright_round - inset)
      rings = rings ? wrap(rings, ring.up(rise)) : ring.up(rise)
      rings = wrap(rings, ring.up(high - rise - 0.01))
    end
    rings
  end
  rounded = ->(wide, deep, high, upright_round) { rounded_by.call(wide, deep, high, upright_round, edge_round) }

  slot = lambda do |u, v|
    half = [slot_wide / 2.0, slot_high / 2.0]
    prism([[-half[0], -half[1]], [half[0], -half[1]], [half[0], half[1]], [-half[0], half[1]]],
          height: board_thick + 2, corner_radius: slot_wide / 2.0 - 0.1).move(x: u - tile / 2.0, y: v - tile / 2.0, z: -1)
  end
  half_pitch = pitch / 2.0
  cuts = []
  (1...(tile / half_pitch).to_i).each do |column|
    first = column % 2 == 0 ? pitch : half_pitch
    (0...(tile / pitch).to_i).each do |n|
      v = first + n * pitch
      cuts << slot.call(column * half_pitch, v) if v < tile - slot_high / 2.0
    end
  end
  screws_from_seam.each do |u|
    screws_up.each do |v|
      cuts << cylinder(diameter: tile_hole, height: board_thick).move(x: u - tile / 2.0, y: v - tile / 2.0, z: seat_deep + 0.2)
      cuts << cylinder(diameter: seat, height: seat_deep + 1).move(x: u - tile / 2.0, y: v - tile / 2.0, z: -1)
    end
  end
  flat_tile = lambda do
    rounded.call(tile, tile, board_thick, corner) - sum.call(cuts)
  end

  # The ends of the bars of one row, from one side of the board to the other
  upper_ends = (0..across).map { |n| -half_wide + n * tile }
  lower_ends = [-half_wide] + (0...across).map { |n| -half_wide + lap + n * tile } + [half_wide]
  ribs_at = []
  (0...across).each do |n|
    screws_from_seam.each { |u| ribs_at << -half_wide + n * tile + u }
  end
  joins_at = []
  (0...(half_wide * 2 / lap).to_i).each do |n|
    [8.0, lap - 8.0].each { |along| joins_at << -half_wide + n * lap + along }
  end

  bar = lambda do |from, to, join_hole|
    shapes = [rounded.call(to - from - 0.4, bar_deep, bar_high - 0.2, bar_corner).move(x: (from + to) / 2.0, y: bar_deep / 2.0)]
    ribs_at.each do |x|
      shapes << rounded_by.call(rib_wide, behind + 3, bar_high - 0.2, rib_round, rib_round).move(x: x, y: bar_deep + behind / 2.0 - 1.5) if x > from && x < to
    end
    tile_screws = ribs_at.map do |x|
      upright.call(cylinder(diameter: pilot, height: behind + 10)).move(x: x, y: bar_deep + behind + 1, z: bar_high / 2.0)
    end
    joins = joins_at.map { |x| cylinder(diameter: join_hole, height: bar_high + 2).move(x: x, y: bar_deep / 2.0, z: -1) }
    flange_screws = flange_screws_at.map do |x|
      upright.call(cylinder(diameter: screw_hole, height: bar_deep + 2)).move(x: x, y: bar_deep + 1, z: bar_high / 2.0) +
        upright.call(cylinder(diameter: head, height: head_deep + 1)).move(x: x, y: bar_deep + 1, z: bar_high / 2.0)
    end
    sum.call(shapes) - sum.call(tile_screws + joins + flange_screws)
  end
  row_of_bars = lambda do |ends, lift, join_hole|
    sum.call((0...ends.size - 1).map { |n| bar.call(ends[n], ends[n + 1], join_hole) }).move(z: lift)
  end
  # A bar as it lies on the bed, moved to the middle of it
  laid = lambda do |from, to, join_hole|
    bar.call(from, to, join_hole).move(x: -(from + to) / 2.0, y: -(bar_deep + behind) / 2.0)
  end

  yoke = lambda do
    far = yoke_outside + flange
    back = -column_across
    front = -flange_gap
    high = bar_high * 2
    walls = [rounded.call(yoke_outside * 2, yoke_wall, high, yoke_corner).move(y: back - yoke_wall / 2.0)]
    [-1, 1].each do |side|
      walls << rounded.call(yoke_wall, front - back + yoke_wall, high, yoke_corner)
               .move(x: side * (yoke_inside + yoke_wall / 2.0), y: (front + back - yoke_wall) / 2.0)
      walls << rounded.call(far - yoke_inside, flange_thick, high, yoke_corner)
               .move(x: side * (far + yoke_inside) / 2.0, y: front - flange_thick / 2.0)
    end
    holes = []
    [bar_high / 2.0, bar_high * 1.5].each do |z|
      flange_screws_at.each do |x|
        holes << upright.call(cylinder(diameter: pilot, height: flange_hole + 1)).move(x: x, y: front + 1, z: z)
      end
    end
    sum.call(walls) - sum.call(holes)
  end
  round_edge = lambda do |wide, edge|
    (0..8).map do |n|
      turn = Math::PI / 2 * n / 8
      [wide / 2.0 - edge + edge * Math.sin(turn), edge - edge * Math.cos(turn)]
    end
  end
  # As printed: the face that shows lies on the bed
  cap = lambda do |wide|
    edge = round_edge.call(wide, cap_round)
    revolve([[0, 0]] + edge + [[wide / 2.0, seat_deep], [wide / 2.0 - cap_ring, seat_deep], [wide / 2.0 - cap_ring, cap_face], [0, cap_face]])
  end
  button = lambda do
    top = button_thick + seat_deep - cap_round
    ring = cap_wide / 2.0
    disc = revolve([[0, 0]] + round_edge.call(button_wide, button_round) +
                   [[button_wide / 2.0, button_thick], [ring, button_thick], [ring, top], [ring - cap_ring, top],
                    [ring - cap_ring, button_thick], [0, button_thick]])
    gap = box(button_wide, 10, nail_high + 1).move(y: button_wide / 2.0 - nail_deep + 5, z: button_thick - nail_high)
    disc - (gap + gap.rotate(z: 180))
  end
  yoke_middle = -(column_across + yoke_wall + flange_gap) / 2.0

  if piece == 2
    part(:tile, color: :ivory_white) { flat_tile.call }
  elsif piece == 3
    part(:bar, color: :ivory_white) { laid.call(upper_ends[0], upper_ends[1], screw_hole) }
  elsif piece == 4
    part(:bar, color: :ivory_white) { laid.call(-tile, 0, screw_hole) }
  elsif piece == 5
    part(:bar, color: :ivory_white) { laid.call(lower_ends[1], lower_ends[2], pilot_upright) }
  elsif piece == 6
    part(:bar, color: :ivory_white) { laid.call(-lap, lap, pilot_upright) }
  elsif piece == 7
    part(:bar, color: :ivory_white) { laid.call(lower_ends[0], lower_ends[1], pilot_upright) }
  elsif piece == 9
    part(:cap, color: :dark_red) { cap.call(cap_wide) }
  elsif piece == 10
    part(:cap, color: :dark_red) { button.call }
  elsif piece == 8
    part(:yoke, color: :ivory_white) { yoke.call.move(y: -yoke_middle) }
  else
    if piece == 0
      part :tile, color: :ivory_white do
        tiles = []
        (0...rows).each do |row|
          (0...across).each do |n|
            turned = row == 0 ? flat_tile.call : flat_tile.call.rotate(z: 180)
            tiles << upright.call(turned).move(x: -half_wide + (n + 0.5) * tile, y: bar_deep + behind + board_thick,
                                               z: board_from + (row + 0.5) * tile)
          end
        end
        sum.call(tiles)
      end
    end

    part(:upper_bars, color: :dark_red) { sum.call(rails_at.map { |z| row_of_bars.call(upper_ends, z, screw_hole) }) }
    part(:lower_bars, color: :ivory_white) { sum.call(rails_at.map { |z| row_of_bars.call(lower_ends, z - bar_high, pilot_upright) }) }
    part(:yoke, color: :dark_red) { sum.call(rails_at.map { |z| yoke.call.move(z: z - bar_high) }) }

    part :leg, color: :charcoal do
      box(column_along, column_across, stage_top - foot_top).move(y: -column_across / 2.0, z: foot_top) +
        box(foot[0], foot[1], foot[2]).move(y: -column_across / 2.0, z: foot_top - foot[2])
    end
  end
end
