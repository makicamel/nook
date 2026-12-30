# Holders for the SKADIS-compatible board of leg_board.
#
# clip: hangs every holder below but the hooks. Its tab goes through a slot
# and its latch hangs behind the board, so it comes out only when lifted.
# Its base slides up an undercut groove in the back of a holder, which
# rests on the end of the groove. A latch on the holder itself would start
# in the air.
#
# hook: a plate with two latches, one slot above the other, and an arm.
# Clips and hooks print on their side, so the lines of the print run round
# the latches and along the arm.
#
# fork: holds a caliper by its jaws. The slider goes in the slot, flat
# against the back, and the jaws sit on the prongs.
#
# piece 0 is everything on a board. As printed: 1 a clip, 2 the tester
# tray, 3 to 6 the hooks for cloth tape, a coiled cord, gel tape and
# nippers, 7 the shelf for a glasses case, 8 the shelf for a remote, 9 the
# cup for a rolled mat, 10 the measure tray, 11 all 14 clips, 12 the
# caliper fork, 13 the charger tray.
#
# Fits found on trial prints: a tab 0.4 narrower than the slot (0.2 does
# not go in), a groove 0.08 wider all round than the base (0.05 is too
# tight, 0.1 a little loose).
#
# Measured: glasses case 175 x 67 x 51, remote 145.5 x 56.9 x 17.9, tape
# measure 68.8 x 68.3 x 30.2, 39.6 thick with its belt clip.
#
# Not measured:
#   - from the makers' sheets: tester 70 x 128 x 30, 135 g; charger
#     49 x 49 x 32, 105 g
#   - cloth tape: 125 across, 50 wide, a core of 76, 500 g
#   - gel tape: a core of 25 or more, 40 wide or less
#   - coiled cord: a bundle 35 thick, 500 g
#   - caliper: slider 30 wide and 17 thick, with jaws that reach past it on
#     one side at least
#   - nippers: under 12 thick, 10 between the handles below the joint, 60 g
#   - rolled mat: under 70 across, 250 long, 300 g
#   - load: a push of 50 N down on the front edge of a holder or the tip of
#     a hook
#
# To recompute when a size changes:
#   - clips and hooks rest 0.45 above the bottom of the slot, whose ends are
#     half circles, and go in lifted by 7 to 9
#   - latch and gap, 10.3, fit the 12 behind the board
#   - stress under the load: 17 MPa at the root of a latch of the tape hook
#     and 15 in its arm, 14 at a latch of the case shelf and 6 across the
#     layers at the foot of its back, 6 at a latch of the tester tray
#   - the top of an arm is flat from plate to tip, or a roll as wide as the
#     room does not lie level
#   - hook_round and shelf_round are less than half the thinnest piece, and
#     rim_round less than half a wall
#   - the round inside a floor is no more than tray_slack plus the round of
#     the thing's own edge, or it lifts the thing
#   - a holder is at least 26.5 high, the base of a clip and stop_from_top
#   - the groove leaves 2 of back wall
#   - the base is wider than the tab, which would overhang it on the bed
model 'board_hooks' do
  param :piece, 0, range: 0..13, step: 1

  print_settings layer_height: 0.2
  plate_settings wall_loops: 4, sparse_infill_density: '25%'

  slot_wide = 5.0
  slot_high = 15.0
  board_thick = 5.0
  pitch = 40.0

  tab_wide = 4.6
  tab_high = 5.5
  board_gap = 5.3
  latch_thick = 5.0
  latch_drop = 6.5
  clip_round = 0.6
  seat_rise = 0.45
  base_wide = 5.0
  base_deep = 3.0
  base_neck = 1.0
  base_below = 14.0
  groove_slack = 0.08
  back_wall = 5.0

  tester = [70.0, 30.0, 128.0]
  measure = [68.8, 39.6, 68.3]
  measure_high = 35.0
  charger = [49.0, 32.0, 49.0]
  charger_high = 30.0
  tray_slack = 1.0
  tray_wall = 3.0
  tray_high = 50.0
  tray_corner = 6.0
  bed_round = 2.0
  floor_round = 2.0
  rim_round = 1.4
  round_steps = 10

  plate_thick = 4.5
  hook_round = 1.5
  hook_bottom = -16.0
  # wide, top of the arm, room on the arm, thickness of the tip, its rise
  tape_hook = [10.0, -4.0, 56.0, 5.0, 7.0]
  cord_hook = [10.0, -6.0, 36.0, 5.0, 20.0]
  gel_hook = [10.0, -6.0, 40.0, 5.0, 5.0]
  nipper_hook = [10.0, -6.0, 14.0, 5.0, 6.0]
  caliper_fork = [60.0, 20.0, 4.0]
  fork_slot = 32.0

  shelf_round = 1.2
  shelf_back = 40.0
  # wide, room from the back to the lip, height of the lip
  case_shelf = [160.0, 69.0, 12.0]
  remote_shelf = [140.0, 59.0, 8.0]
  shelf_clips_at = [-pitch * 1.5, pitch * 1.5]

  cup_inside = 70.0
  cup_high = 70.0
  cup_back = 54.0
  stop_from_top = 7.0

  # Joined two by two: a long chain of joins nests too deep for the page
  sum = lambda do |shapes|
    list = shapes
    while list.size > 1
      pairs = []
      n = 0
      while n < list.size
        pairs << (n + 1 < list.size ? list[n] + list[n + 1] : list[n])
        n += 2
      end
      list = pairs
    end
    list[0]
  end
  # An outline of [y, z] points, as wide as given from x = 0
  side = ->(points, wide) { prism(points, height: wide).rotate(x: 90).rotate(z: 90) }
  # An outline of [x, z] points, from one y to another
  along = lambda do |points, from, to, corner_radius|
    prism(points, height: to - from, corner_radius: corner_radius).rotate(x: 90).move(y: to)
  end
  # As printed: the side at x = 0 lies on the bed
  laid = ->(shape) { shape.rotate(y: -90).rotate(z: 90) }

  behind = board_gap + latch_thick
  base_flare = base_deep - base_neck
  base_outline = [[0, 0], [base_wide, 0], [base_wide, -base_neck], [base_wide + base_flare, -base_deep], [0, -base_deep]]

  # An outline of [y, z] points, as wide as given from x = 0, with every
  # edge round. The sizes are cut short because the page fails on a model of
  # more than about 500 KB of JSON
  slab = lambda do |points, wide, edge|
    wrap(*(0..round_steps).map do |n|
      turn = Math::PI / 2 * n / round_steps
      inset = (edge - edge * Math.sin(turn)).round(3)
      rise = (edge - edge * Math.cos(turn)).round(3)
      prism(points, height: (wide - rise * 2).round(3), offset: -inset, corner_radius: (edge - inset).round(3)).up(rise)
    end).rotate(x: 90).rotate(z: 90)
  end
  rect = ->(from, to, low, high) { [[from, low], [to, low], [to, high], [from, high]] }
  # As it hangs: the front of the board at y = 0, the bottom of the slot at
  # z = 0, the tab from x = 0. The tab starts root deep in what carries it,
  # deeper than the round edge it crosses there
  latch = lambda do |root|
    slab.call(rect.call(-root, behind, 0, tab_high), tab_wide, hook_round) +
      slab.call(rect.call(board_gap, behind, -latch_drop, tab_high), tab_wide, hook_round)
  end
  # A convex outline raised to height, with the edges of both its ends round.
  # Convex pieces that overlap past an inner corner of an outline join into
  # that outline with its edges round
  round_ends = lambda do |points, height|
    wrap(*(0..round_steps).map do |n|
      turn = Math::PI / 2 * n / round_steps
      rise = (clip_round - clip_round * Math.cos(turn)).round(3)
      prism(points, height: (height - rise * 2).round(3), offset: (clip_round * Math.sin(turn) - clip_round).round(3)).up(rise)
    end)
  end
  # The base keeps its section in the groove, and its two ends are round.
  # The upper end stays flat where the holder rests on it
  base = lambda do
    long = base_below + tab_high
    neck = [[0, 0], [base_wide, 0], [base_wide, -base_deep], [0, -base_deep]]
    flare = [[0, 0], [base_wide - base_neck, 0], [base_wide + base_flare, -base_deep], [0, -base_deep]]
    (round_ends.call(neck, long) + round_ends.call(flare, long)).up(-base_below)
  end
  clip = -> { latch.call(2.0) + base.call }

  # Cut from the back of a holder whose back face is at y = 0: the base of
  # a clip with its tab from x = 0 slides up to the height given
  groove = lambda do |stop, slack|
    open = [[0, 1], [base_wide, 1]] + base_outline[1, 4]
    prism(open, height: stop + slack + 1, offset: slack).up(-1)
  end

  tray_inside = [tester[0] + tray_slack * 2, tester[1] + tray_slack * 2]
  tray_wide = tray_inside[0] + tray_wall * 2
  tray_deep = back_wall + tray_inside[1] + tray_wall
  tray_stop = tray_high - stop_from_top
  clips_at = [-pitch / 2.0, pitch / 2.0]
  # An outline raised to top, with its bottom edge round
  bowl = lambda do |points, radius, edge, top|
    wrap(prism(points, height: 0.01, corner_radius: radius).up(top), *(0..round_steps).map do |n|
      turn = Math::PI / 2 * n / round_steps
      inset = (edge - edge * Math.sin(turn)).round(3)
      prism(points, height: 0.01, offset: -inset, corner_radius: (radius - inset).round(3)).up((edge - edge * Math.cos(turn)).round(3))
    end)
  end
  # How far the round top of a wall is set back and how far it lies below the
  # top, from the side of the wall up
  rim = (0..round_steps).map do |n|
    turn = Math::PI / 2 * n / round_steps
    [(rim_round - rim_round * Math.cos(turn)).round(3), (rim_round - rim_round * Math.sin(turn)).round(3)]
  end
  # What is cut from the inside of a wall to make its top round. The cut
  # curves inward, so each step is wrapped by itself: one wrap over all of
  # them leaves a flat slope
  rim_cut = lambda do |points, radius, high|
    sheets = rim.map { |set_back, drop| prism(points, height: 0.01, offset: set_back, corner_radius: radius + set_back).up((high - drop).round(3)) }
    sheets << sheets[-1].up(1)
    sum.call((0...sheets.size - 1).map { |n| wrap(sheets[n], sheets[n + 1]) })
  end
  # A tray as it hangs: its back face at y = 0, its bottom at z = 0
  holder = lambda do |wide, deep, high, cuts|
    half = wide / 2.0
    inside = half - tray_wall
    outline = [[-half, -deep], [half, -deep], [half, 0], [-half, 0]]
    pocket = [[-inside, -deep + tray_wall], [inside, -deep + tray_wall], [inside, -back_wall], [-inside, -back_wall]]
    outside = wrap(bowl.call(outline, tray_corner, bed_round, high - rim_round), *rim.map do |set_back, drop|
      prism(outline, height: 0.01, offset: -set_back, corner_radius: tray_corner - set_back).up((high - drop - 0.01).round(3))
    end)
    hollow = bowl.call(pocket, tray_corner - tray_wall, floor_round, high).up(tray_wall)
    flare = rim_cut.call(pocket, tray_corner - tray_wall, high)
    outside - hollow - flare - sum.call(cuts)
  end
  tray = lambda do
    holder.call(tray_wide, tray_deep, tray_high,
                clips_at.map { |x| groove.call(tray_stop, groove_slack).move(x: x - tab_wide / 2.0) })
  end
  seat = tray_stop - tab_high - seat_rise
  measure_tray = lambda do
    holder.call(measure[0] + tray_slack * 2 + tray_wall * 2, back_wall + measure[1] + tray_slack * 2 + tray_wall, measure_high,
                clips_at.map { |x| groove.call(measure_high - stop_from_top, groove_slack).move(x: x - tab_wide / 2.0) })
  end
  measure_seat = measure_high - stop_from_top - tab_high - seat_rise
  measure_tray_at = -pitch * 2
  charger_tray = lambda do
    holder.call(charger[0] + tray_slack * 2 + tray_wall * 2, back_wall + charger[1] + tray_slack * 2 + tray_wall, charger_high,
                clips_at.map { |x| groove.call(charger_high - stop_from_top, groove_slack).move(x: x - tab_wide / 2.0) })
  end
  charger_seat = charger_high - stop_from_top - tab_high - seat_rise
  charger_tray_at = [-pitch * 2, pitch * 2]

  board = lambda do
    half = [slot_wide / 2.0, slot_high / 2.0]
    slot = along.call([[-half[0], -half[1]], [half[0], -half[1]], [half[0], half[1]], [-half[0], half[1]]],
                      -1, board_thick + 1, slot_wide / 2.0 - 0.1)
    slots = []
    (-6..9).each do |column|
      (-6..2).each { |row| slots << slot.move(x: column * pitch / 2.0, z: slot_high / 2.0 + row * pitch + (column % 2 == 0 ? pitch / 2.0 : 0)) }
    end
    box(pitch * 8, board_thick, pitch * 7.6).move(x: pitch * 0.75, y: board_thick / 2.0, z: -pitch * 6) - sum.call(slots)
  end

  # As it hangs: the front of the board at y = 0, the bottom of the upper
  # slot at z = 0, the latches from x = 0
  hook = lambda do |sizes|
    wide = sizes[0]
    arm_top = sizes[1]
    front = -plate_thick - sizes[2]
    tip_front = front - sizes[3]
    shapes = [slab.call(rect.call(-plate_thick, 0, -pitch - latch_drop - 2, tab_high + 2), wide, hook_round),
              slab.call(rect.call(tip_front, -2, hook_bottom, arm_top), wide, hook_round),
              slab.call(rect.call(tip_front, front, hook_bottom, arm_top + sizes[4]), wide, hook_round),
              slab.call([[-3, hook_bottom + 2], [-3 - 11, hook_bottom + 2], [-3, hook_bottom - 9]], wide, hook_round)]
    [0, -pitch].each { |z| shapes << latch.call(plate_thick - hook_round).move(z: z) }
    sum.call(shapes)
  end
  # As it hangs: its back face at y = 0, its bottom at z = 0
  shelf = lambda do |sizes|
    front = -back_wall - sizes[1]
    shapes = [rect.call(-back_wall, 0, 0, shelf_back), rect.call(front - tray_wall, 0, 0, tray_wall),
              rect.call(front - tray_wall, front, 0, tray_wall + sizes[2])].map { |points| slab.call(points, sizes[0], shelf_round) }
    sum.call(shapes).move(x: -sizes[0] / 2.0) -
      sum.call(shelf_clips_at.map { |x| groove.call(shelf_back - stop_from_top, groove_slack).move(x: x - tab_wide / 2.0) })
  end
  # A cup as it hangs: its flat back at y = 0, its bottom at z = 0
  cup = lambda do
    reach = cup_inside / 2.0 + tray_wall
    middle = -back_wall - cup_inside / 2.0
    ring = ->(radius) { (0...64).map { |n| [radius * Math.cos(Math::PI * n / 32), middle + radius * Math.sin(Math::PI * n / 32)] } }
    back = rect.call(-cup_back / 2.0, cup_back / 2.0, -back_wall, 0)
    round_both = lambda do |points, centre|
      low = bowl.call(points, bed_round, bed_round, cup_high / 2.0)
      wrap(low, low.rotate(x: 180).move(y: centre * 2, z: cup_high))
    end
    outside = wrap(round_both.call(ring.call(reach), middle), round_both.call(back, -back_wall / 2.0))
    inside = ring.call(cup_inside / 2.0)
    outside - bowl.call(inside, floor_round, floor_round, cup_high).up(tray_wall) - rim_cut.call(inside, 0, cup_high) -
      sum.call(clips_at.map { |x| groove.call(cup_high - stop_from_top, groove_slack).move(x: x - tab_wide / 2.0) })
  end
  cup_seat = cup_high - stop_from_top - tab_high - seat_rise
  cup_at = [pitch * 3.5, -pitch * 2.5]

  shelf_seat = shelf_back - stop_from_top - tab_high - seat_rise
  shelves = [case_shelf, remote_shelf]
  shelves_from = [-pitch * 5, -pitch * 3]
  hooks = [tape_hook, cord_hook, gel_hook, nipper_hook]
  hooks_at = [5, 3, 9, 7]
  # As it hangs: its back face at y = 0, its bottom at z = 0
  fork = lambda do
    front = -back_wall - caliper_fork[1]
    prong = (caliper_fork[0] - fork_slot) / 2.0
    floor = slab.call(rect.call(front - tray_wall, 0, 0, tray_wall), prong, shelf_round) +
            slab.call(rect.call(front - tray_wall, front, 0, tray_wall + caliper_fork[2]), prong, shelf_round)
    slab.call(rect.call(-back_wall, 0, 0, shelf_back), caliper_fork[0], shelf_round).move(x: -caliper_fork[0] / 2.0) +
      floor.move(x: -caliper_fork[0] / 2.0) + floor.move(x: fork_slot / 2.0) -
      sum.call(clips_at.map { |x| groove.call(shelf_back - stop_from_top, groove_slack).move(x: x - tab_wide / 2.0) })
  end
  fork_at = [pitch * 2, pitch * 2]

  if piece == 1
    part(:clip, color: :ivory_white) { laid.call(clip.call) }
  elsif piece == 2
    part(:tray, color: :dark_green) { tray.call }
  elsif piece == 13
    part(:tray, color: :dark_green) { charger_tray.call }
  elsif piece == 12
    part(:shelf, color: :dark_green) { fork.call }
  elsif piece == 11
    # Two each for three trays, two shelves, the cup and the fork
    part :clip, color: :dark_green do
      sum.call((0...14).map { |n| laid.call(clip.call).move(x: (n % 7 - 3) * 18, y: (n / 7) * 26 - 17) })
    end
  elsif piece == 10
    part(:tray, color: :dark_green) { measure_tray.call }
  elsif piece == 9
    part(:cup, color: :dark_green) { cup.call }
  elsif piece >= 7
    part(:shelf, color: :dark_green) { shelf.call(shelves[piece - 7]) }
  elsif piece >= 3
    part(:hook, color: :dark_green) { laid.call(hook.call(hooks[piece - 3])) }
  else
    part(:board, color: :ivory_white) { board.call }
    part :clip, color: :dark_red do
      clips = clips_at.map { |x| clip.call.move(x: x - tab_wide / 2.0, z: seat_rise) }
      shelves_from.each do |z|
        shelf_clips_at.each { |x| clips << clip.call.move(x: x - tab_wide / 2.0, z: z + seat_rise) }
      end
      clips_at.each { |x| clips << clip.call.move(x: cup_at[0] + x - tab_wide / 2.0, z: cup_at[1] + seat_rise) }
      clips_at.each { |x| clips << clip.call.move(x: measure_tray_at + x - tab_wide / 2.0, z: seat_rise) }
      clips_at.each { |x| clips << clip.call.move(x: fork_at[0] + x - tab_wide / 2.0, z: fork_at[1] + seat_rise) }
      clips_at.each { |x| clips << clip.call.move(x: charger_tray_at[0] + x - tab_wide / 2.0, z: charger_tray_at[1] + seat_rise) }
      sum.call(clips)
    end
    part(:cup, color: :dark_green) { cup.call.move(x: cup_at[0], z: cup_at[1] - cup_seat) }
    part :tray, color: :dark_green do
      tray.call.move(z: -seat) + measure_tray.call.move(x: measure_tray_at, z: -measure_seat) +
        charger_tray.call.move(x: charger_tray_at[0], z: charger_tray_at[1] - charger_seat)
    end
    part :shelf, color: :dark_green do
      sum.call((0...shelves.size).map { |n| shelf.call(shelves[n]).move(z: shelves_from[n] - shelf_seat) }) +
        fork.call.move(x: fork_at[0], z: fork_at[1] - shelf_seat)
    end
    part :hook, color: :dark_green do
      hung = (0...hooks.size).map { |n| hook.call(hooks[n]).move(x: hooks_at[n] * pitch / 2.0 - tab_wide / 2.0, z: seat_rise) }
      sum.call(hung)
    end
  end
end
