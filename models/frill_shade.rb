# A shade for a clip light in the shape of cloths hanging one inside the
# other from the socket. Each skirt is a cone whose rim waves. The one
# outside is wide and shallow, and the ones inside are narrower and steeper,
# so they hang lower. It prints with the socket end on the bed and the
# skirts opening upward.
#
# The bulb holds the shade. The neck of the bulb, between its metal screw
# and its globe, widens toward the globe, slowly at first and then faster.
# The shade has a sleeve whose hole has the shape of the neck. The screw of
# the bulb goes through the sleeve, and the sleeve is pushed along the neck
# toward the globe until it sits: there the hole lies against the neck
# along its whole length. Nothing but rubbing keeps it from sliding back
# toward the screw, and nothing more was asked for.
#
# CHECKS (recalculate when a size changes)
# - The shape of the neck was read from a photo taken from straight above
#   and scaled to calipers: 54.68 at the globe and 45.89, 42.04, 38.80 and
#   35.44 further up all fall on the outline, 8.2, 12.8, 17.7 and 25.5 from
#   the globe. The globe is 67.4 across at its widest, 22 from the neck.
# - A trial sleeve with a hole in two straight stretches, 37.3 to 50.5 over
#   26, sat on the neck without leaning but stood about 1.5 off it at its
#   narrow end, where the neck is 34.0. The bulb screwed in all the way
#   with it, so a sleeve that begins 31.5 from the globe clears the ring of
#   the socket.
# - A trial sleeve with a hole 0.25 from that outline all along, 34.6 to
#   49.2 from 31.5 to 5.5 from the globe, had no play when pushed toward
#   the globe, so the outline is right. Slid about 5 back toward the
#   screw it was loose by 1.1 at its narrow end, as the outline gives it:
#   the hole printed as wide as drawn.
# - Pushed home, a hole that stands off the neck by the same distance all
#   along meets it where it widens fastest, near the globe, after sliding
#   twice that distance, and stays off it by nearly that distance at the
#   narrow end, where the neck widens by only 0.04 on each side for each 1
#   along. With 0.25 that left 0.23 on each side at the narrow end; with
#   0.1 it leaves 0.09. A hole printed more than 0.1 narrower than drawn
#   on each side would catch at its narrow end first and stop short.
# - On the mesh the hole is 0.1 from the neck all along, to within 0.05.
#   It is 34.2 at its narrow end, wider than the screw (26), and 48.9 at
#   its wide end, narrower than the neck at the globe (54.7): the
#   shade goes on over the screw and cannot come off over the globe.
# - Beyond the sleeve the skirts stay 3.9 or more from the bulb, on the
#   mesh against the outline from the photo. For that the skirts start as far out as the wide end of the
#   sleeve. Starting at its narrow end they touched the globe.
#
# The skirts lean far out over the bed, further than the 45 degrees that
# print well at an ordinary layer height. Thin layers move each line less
# far out over the one below, so the model asks for them. It also asks for
# tree supports under whatever slopes less than 20 degrees from level, which
# is nothing as the model is, and the end of a lifted rim once rim_turn is
# raised to level or above. Two wall loops, the top layers and the infill
# are asked for because turning on spiral mode for another model leaves the
# walls at one loop, no top layers and no infill afterwards.
#
# Each layer starts and ends at the same place around, which shows as a line
# from the socket to the rim, and the smooth surface has no corner to hide
# it in. So the model asks for a scarf seam, where a layer starts thin and
# ends thin over a length and the two ends overlap.
#
# frill_shade_trial is a trial piece: the sleeve alone, with what little of
# the skirts lies within 1 of it, to see how it sits on the neck.
# It prints in thicker layers than the shade, to be done sooner: its fit
# does not depend on them.
%w[frill_shade frill_shade_trial].each do |name|
  model name do
    printed_upside_down
    print_settings layer_height: name == 'frill_shade_trial' ? 0.2 : 0.08,
                   wall_loops: 2,
                   top_shell_layers: 9,
                   sparse_infill_density: '15%',
                   override_filament_scarf_seam_setting: 1,
                   seam_slope_type: 'all',
                   enable_support: 1,
                   support_type: 'tree(auto)',
                   support_threshold_angle: 20

    # How large to make the skirts, in percent of the dimensions below. They
    # grow from the sleeve, which stays as it is and so still fits the
    # bulb, and the wall stays as thick as it is. At 100 the
    # shade is 236 across, and 65 is about the largest that fits a bed of 180.
    param :size_percent, 65, range: 30..100
    param :skirts, 2, range: 1..4
    # How many corners hang down around a skirt.
    param :waves, 4, range: 3..9
    # Across the rim of the outermost skirt, which is the widest, and how much
    # narrower each skirt is than the one outside it.
    param :diameter, 220, range: 120..240
    param :narrowing, 36, range: 0..100
    # How far a skirt falls steeply where it leaves the socket, which rounds
    # the top of the cone.
    param :shoulder, 12, range: 0..30
    # How far the outermost skirt slopes from level below the shoulder, in
    # degrees, and the same for the innermost. The skirts between are in
    # proportion.
    param :slope, 42, range: 20..75
    param :last_slope, 60, range: 20..80
    # How far the rim swings out at a corner and in between two corners, as a
    # ratio of its radius.
    param :swing, 0.08, range: 0.0..0.4, step: 0.02
    # How much lower the rim hangs at a corner than where it is lifted between
    # two corners, for the outermost skirt and for the innermost. Half of it
    # goes down and half goes up.
    param :drop, 30, range: 0..60
    param :last_drop, 28, range: 0..80
    # How far above level the lifted rim points where it ends, in degrees. The
    # last quarter of the way out bends to it. Below 0 the rim still falls
    # where it ends. From 0 up, its end is the lowest place around while
    # printing, so it starts in the air on supports alone, and such a thin
    # start did not hold in a trial print.
    param :rim_turn, -20, range: -30..30
    param :wall, 0.8, range: 0.4..2.4, step: 0.4
    # The sleeve that sits on the neck of the bulb: how far from the globe it
    # ends, how long and how thick it is, and how much wider its hole is than
    # the neck, on each side. A wider hole sits nearer the globe, by about
    # twice as much.
    param :sleeve_to, 5.5, range: 2.0..12.0, step: 0.5
    param :sleeve_length, 26, range: 6..30
    param :sleeve_wall, 2, range: 1.2..4.0, step: 0.4
    param :sleeve_clearance, 0.1, range: 0.0..1.0, step: 0.05

    size = 400
    ratio = size_percent / 100.0
    around = 120
    steps = 24

    # How thick the neck of the bulb is, every 2 from the globe toward the
    # screw. Read from a photo taken from straight above and scaled to
    # diameters measured with calipers. A different bulb needs its own.
    neck = [54.48, 52.38, 50.22, 48.21, 46.11, 44.45, 42.73, 41.16, 39.87, 38.62,
            37.68, 36.71, 35.96, 35.05, 34.73, 34.26, 33.98, 33.82, 33.67]
    neck_at = lambda do |distance|
      place = [[distance / 2.0, 0].max, neck.size - 1.001].min
      neck[place.floor] + (neck[place.floor + 1] - neck[place.floor]) * (place - place.floor)
    end
    # The radius of the hole of the sleeve at a height above the bed. The
    # narrow end of the sleeve is on the bed.
    hole_radius = ->(z) { neck_at.call(sleeve_to + sleeve_length - z) / 2.0 + sleeve_clearance }
    # The skirts start 12 short of the wide end of the sleeve, as far out as the
    # wide end of the sleeve, so they stay clear of the neck and the globe.
    # Below that the outside of the sleeve widens from the bed up to them.
    collar_diameter = (hole_radius.call(sleeve_length) + sleeve_wall) * 2
    skirts_from = [sleeve_length - 12, 0].max

    # One skirt as a solid funnel with a funnel cut out of it. number is 0 for
    # the outermost skirt.
    skirt = lambda do |number|
      foot_radius = collar_diameter / 2.0 - 0.3
      # How far the skirt reaches out from the socket. This and the heights
      # below are the ones size_percent makes smaller.
      run = (diameter / 2.0 - narrowing / 2.0 * number - foot_radius) * ratio
      toward_last = skirts > 1 ? number / (skirts - 1.0) : 0
      steepness = Math.tan((slope + (last_slope - slope) * toward_last) * Math::PI / 180)
      rim_drop = (drop + (last_drop - drop) * toward_last) * ratio
      # How much the lifted rim has to come up at the end to point rim_turn
      # above level: what the cone and the wave still climb there, and the
      # turn itself.
      turn_up = [(run * (steepness + Math.tan(rim_turn * Math::PI / 180)) - 2.5 * rim_drop / 2) / 8, 0].max
      # The corners of each skirt are half a wave around from those of the
      # skirt outside it, so its rim is lifted where the other one hangs.
      turn = Math::PI * number

      # The distance from the middle and the height of the surface, at along
      # from 0 at the socket to 1 at the rim.
      surface = lambda do |along, angle|
        # A second, slower wave keeps the corners from all being alike.
        out = Math.cos(waves * angle + turn) + 0.2 * Math.cos(2 * angle + turn)
        radius = foot_radius + run * along * (1 + swing * along * out)
        cone = shoulder * ratio * (1 - Math.exp(-along / 0.12)) + run * steepness * along
        # The wave is nothing at the socket and grows faster and faster toward
        # the rim, so a corner ends steeper than the cone and the lifted rim
        # ends flatter.
        wave = rim_drop / 2.4 * [along, 0].max**2.5 * out
        # Over the last quarter the lifted rim bends up, most where it is
        # lifted most and not at all at a corner.
        lifted = ((1 - out / 1.2) / 2)**2
        bend = turn_up * lifted * ([along - 0.75, 0].max / 0.25)**2
        [radius, cone + wave - bend]
      end
      point = ->(radius, height, angle) { [(radius * Math.cos(angle)).round(2), (radius * Math.sin(angle)).round(2), height.round(2)] }

      outside = []
      inside = []
      (0..steps).each do |step|
        # The rings crowd toward the rim, where the surface turns quickly.
        along = 1 - (1 - step / steps.to_f)**1.6
        outside_ring = []
        inside_ring = []
        (0...around).each do |index|
          angle = 2 * Math::PI * index / around
          radius, height = surface.call(along, angle)
          outside_ring << point.call(radius, height, angle)
          # The inside is wall away from the outside, square to the surface.
          before = surface.call(along - 0.01, angle)
          after = surface.call(along + 0.01, angle)
          outward = after[0] - before[0]
          upward = after[1] - before[1]
          length = Math.sqrt(outward**2 + upward**2)
          inside_ring << point.call(radius - wall * upward / length, height + wall * outward / length, angle)
        end
        outside << outside_ring
        inside << inside_ring
      end
      # The cut goes on past both ends of the skirt, so that it goes through:
      # straight down at the socket, and three more steps along the surface at
      # the rim.
      below = inside.first.map { |x, y, z| [x, y, z - 5] }
      last = inside[-1]
      previous = inside[-2]
      beyond = (0...around).map { |index| (0..2).map { |axis| (last[index][axis] * 4 - previous[index][axis] * 3).round(2) } }
      skin(outside) - skin([below, *inside, beyond])
    end

    frills = (0...skirts).map { |number| skirt.call(number) }.reduce { |sum, each_skirt| sum + each_skirt }.up(skirts_from)
    # The collar is the sleeve. Its hole follows the neck in stretches of 2,
    # and starts below the bed so that it goes through.
    collar_height = sleeve_length
    collar = cylinder(diameter: collar_diameter, height: collar_height - skirts_from).up(skirts_from)
    if skirts_from > 0
      collar += cylinder(diameter: (hole_radius.call(0) + sleeve_wall) * 2, top_diameter: collar_diameter, height: skirts_from)
    end
    stretches = (collar_height / 2.0).ceil
    collar_hole = (-1..stretches).map do |number|
      from = collar_height * number / stretches.to_f
      to = collar_height * (number + 1) / stretches.to_f
      cylinder(diameter: hole_radius.call(from) * 2, top_diameter: hole_radius.call(to) * 2, height: to - from + 0.01).up(from)
    end.reduce { |sum, stretch| sum + stretch }

    part :shade, color: :ivory_white do
      kept = if name == 'frill_shade_trial'
               cylinder(diameter: collar_diameter + 2, height: collar_height)
             else
               box(size, size, size)
             end
      ((frills + collar) & kept) - collar_hole
    end
  end
end
