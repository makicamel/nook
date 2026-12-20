# A small shelf for a knit hat by the front door. A back plate grows down from
# the back of the shelf and lies against the wall, and two push pins for
# plasterboard hold it there the way screws would. The base of a pin has a
# small boss where its three nails come out, and a flange around it. The
# boss goes through a hole in the back plate and stands on the wall, and the
# flange presses the plate against the wall. The plate is thin around the
# hole, at the bottom of a hollow that the cap of the pin sinks into. A rib
# at each end of the plate holds the shelf level, and a hook for a bag is in
# the middle, close to the wall so that the bag pulls the pins down and not
# out, both alike.
#
# The shelf is written upside down, the way it prints: its top is on the
# bed, and the back plate and ribs stand on it without any overhang. The
# wall is on the +y side.
#
# The lip of a hook would hang over nothing that way, and a prop under it,
# or supports, have to be broken off, which does not always go well. So the
# hook is a piece of its own, hat_shelf_hook, printed lying on its side. It
# goes through a window in the back plate from the wall side, and a tab on
# its back, taller than the window, lies in a hollow between the back plate
# and the wall, which holds it.
#
# hat_shelf_with_hook is the two on one bed.
%w[hat_shelf hat_shelf_hook hat_shelf_with_hook].each do |name|
  model name do
    shelf = name != 'hat_shelf_hook'
    printed_upside_down if shelf
    # The face that shows is the one on the bed, which comes out as smooth as
    # the bed whatever the layers are, so they need not be thin.
    #
    # Turning the spiral mode on for another model leaves the walls at one
    # loop, with no top layers and nothing inside, even after it is turned off
    # again. That prints the shelf as a shell, so the model sets them itself.
    print_settings layer_height: 0.2,
                   wall_loops: 2,
                   top_shell_layers: 5,
                   sparse_infill_density: '15%',
                   enable_support: 0

    if shelf
      # The bed of the printer at hand is 180 mm square.
      param :width, 175, range: 80..178
      param :depth, 150, range: 60..178
      param :thickness, 3, range: 2.0..6.0, step: 0.2
      param :corner_radius, 12, range: 0..40
      # How much is cut off the edges of the shelf, above and below, along the
      # front and the sides.
      param :edge, 1, range: 0.0..2.0, step: 0.2
      param :back_width, 144, range: 60..178
      # Not less than the hook is high.
      param :back_height, 40, range: 25..80
      # Between the two pins, center to center.
      param :pin_spacing, 110, range: 30..150
      # From the underside of the shelf down to the pins, which leaves room for
      # the fingers that push the nails in.
      param :pin_drop, 22, range: 12..60
      # The boss is 5.02 across. The hole is a little wider, and a hole on its
      # side prints a little narrower than it is drawn.
      param :pin_hole_diameter, 5.5, range: 4.0..8.0, step: 0.1
      # The cap is 13.16 across and goes over the flange, which is 10.15.
      param :cap_hollow_diameter, 13.8, range: 12.0..18.0, step: 0.1
      # How thick the plate is under the flange, which is how high the boss
      # is: with a floor of 1 the boss comes level with the back face. Thicker
      # than the boss, the nails go in that much less deep. Thinner, the plate
      # is loose by that much and the shelf hangs its head.
      param :pin_floor, 1, range: 0.6..3.0, step: 0.2
      param :rib_length, 90, range: 20..170
      param :rib_thickness, 4, range: 2.0..8.0, step: 0.4
    end
    # The hook has only the numbers that shape it. The shelf has them as
    # well, for its window.
    param :back_thickness, 3, range: 1.2..6.0, step: 0.2
    param :hook_width, 30, range: 10..60
    # How far the hook reaches out from the back plate to its lip, how far the
    # lip stands up, and how thick the hook is under the strap. The window is
    # as high as the hook is in front, so that it can pass.
    param :hook_reach, 28, range: 8..40
    # How wide the flat seat next to the lip is, which is how thick a strap
    # can be and still sit behind the lip.
    param :hook_seat, 20, range: 4..30
    param :hook_lip, 14, range: 3..20
    param :hook_thickness, 5, range: 3.0..8.0, step: 0.5
    # How much wider and higher the window is than the hook. The edge of the
    # window at the bar is the top of an opening as it prints and sags a
    # little, and with 0.4 a printed hook goes in with a push and stays.
    param :hook_clearance, 0.4, range: 0.0..1.0, step: 0.1

    # The hook, drawn from the side as [out from the wall, up], lying on
    # the bed as it prints. The strap sits on a flat seat next to the lip,
    # and from there the hook thickens toward the back plate along a slope.
    # The tab is the part against the wall, and reaches past the window
    # above and below.
    seat = [hook_seat, hook_reach].min
    slope = hook_reach - seat
    tab = 1.4
    tab_reach = 4
    window_height = hook_thickness + hook_lip + hook_clearance
    out = back_thickness + hook_reach
    # Inside the window the hook is as high as its lip all the way, so that
    # it fills the window and is level with the face of the back plate.
    hook_top = [hook_thickness + hook_lip, hook_thickness + slope].max
    hook = prism([[0, -tab_reach], [tab, -tab_reach], [tab, 0], [out + hook_thickness, 0],
                  [out + hook_thickness, hook_thickness + hook_lip], [out, hook_thickness + hook_lip],
                  [out, hook_thickness], [back_thickness + slope, hook_thickness],
                  [back_thickness, hook_thickness + slope], [back_thickness, hook_top], [tab, hook_top],
                  [tab, window_height + tab_reach], [0, window_height + tab_reach]],
                 height: hook_width)

    if shelf
      # A hole that lies on its side is closed by layers that are nearly level
      # at its top, so its top prints flat, wider the thicker the layers are.
      # The layers are thin from the middle of the pin holes to above the
      # hollows.
      fine_layers from: thickness + pin_drop - 1, to: thickness + pin_drop + cap_hollow_diameter / 2.0 + 2, layer_height: 0.08

      wall = depth / 2.0
      # Only the front corners are rounded. The back edge stays straight along
      # the wall, so the shelf is the rounded outline and a square back half. A
      # slice is the two of them drawn in from the front and the sides by inset.
      #
      # The edges are cut at 45 degrees and not rounded: a round edge on the bed
      # would begin almost level, which does not print cleanly.
      cut = [edge, thickness / 2.0 - 0.2].min
      plate_of = lambda do |plate_width, plate_depth|
        slice = lambda do |inset, height|
          half = plate_width / 2.0 - inset
          [prism([[-half, wall - plate_depth + inset], [half, wall - plate_depth + inset], [half, wall], [-half, wall]],
                 height: height, corner_radius: [corner_radius - inset, 0].max),
           box(half * 2, plate_depth / 2.0, height).move(y: wall - plate_depth / 4.0)]
        end
        wrap(*slice.call(cut, thickness), *slice.call(0, thickness - cut * 2).map { |piece| piece.up(cut) })
      end
      plate = plate_of.call(width, depth)

      back = box(back_width, back_thickness, back_height).move(y: wall - back_thickness / 2.0, z: thickness)
      # A cylinder lies along -y after the turn, so it starts behind the wall face.
      hole = cylinder(diameter: pin_hole_diameter, height: back_thickness + 2)
             .rotate(x: 90).move(y: wall + 1, z: thickness + pin_drop)
      pin_with = lambda do |floor|
        hole + cylinder(diameter: cap_hollow_diameter, height: back_thickness)
               .rotate(x: 90).move(y: wall - [floor, back_thickness].min, z: thickness + pin_drop)
      end
      pin = pin_with.call(pin_floor)

      # A triangle from the foot of the back plate forward along the shelf. The
      # outline is drawn as [-z, y] and turned upright, which leaves it
      # rib_thickness wide from x = 0. It starts inside the plate so that the two
      # join.
      root = thickness - 0.5
      back_end = thickness + back_height
      rib = prism([[-root, wall], [-back_end, wall], [-root, wall - [rib_length, depth].min]], height: rib_thickness)
            .rotate(y: 90)

      # The window and the hollow for the tab behind it. A bar of the back
      # plate is left below the window for the hook to stand on.
      bar = 6
      window_width = hook_width + hook_clearance
      hollow_height = window_height + tab_reach * 2 + 0.6
      window = box(window_width, back_thickness + 2, window_height)
               .move(y: wall - back_thickness / 2.0, z: back_end - bar - window_height) +
               box(window_width, tab + 0.2, hollow_height)
               .move(y: wall - (tab + 0.2) / 2.0, z: back_end - bar - window_height - tab_reach - 0.3)

      part :shelf, color: :ivory_white do
        plate + back - pin.move(x: pin_spacing / 2.0) - pin.move(x: -pin_spacing / 2.0) - window +
          rib.move(x: back_width / 2.0 - rib_thickness) + rib.move(x: -back_width / 2.0)
      end
      # The hook lies in front of the shelf, as close as prints apart, which
      # is what fits on the bed with a shelf 150 deep.
      if name == 'hat_shelf_with_hook'
        part :hook, color: :ivory_white do
          hook.move(x: -(out + hook_thickness) / 2.0, y: wall - depth - 1.2 - window_height - tab_reach)
        end
      end
    else
      part(:hook, color: :ivory_white) { hook.move(x: -out / 2.0, y: -window_height / 2.0) }
    end
  end
end
