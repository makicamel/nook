# A spacer under a touchpad board that stands on a breadboard by a row of
# pins along one side: the Switch Science IQS525 touchpad board (8079).
#
# The black body of the pin header lies between the board and the
# breadboard, so the side with the pins stands that far off the breadboard
# and the other side sinks, and the board leans. The spacer is a plate as
# thick as that body and as large as the board, with a notch around the
# body of the pin header. It lies on the breadboard and the board lies on
# it, level.
#
# Four pegs go up into the four mounting holes of the board. They are a
# little wider at the foot than the holes, so they wedge in: the spacer
# stays on the board when the board is pulled out, and goes back in with
# it. Held by the board, the plate cannot slide under a finger. Nothing of
# it reaches into the breadboard, so it fits wherever the board is put.
#
# Above the board the pegs go on, narrower, into the holes of the acrylic
# cover that comes with the board, in place of its screws. They keep the
# cover from sliding off the pad; it lies there by its weight and lifts off
# if the board is turned over. A peg cannot also wedge in the cover: the
# whole peg passes up through the hole of the board first.
#
# Drawn seen from the pad, with the pins to the right, as the drawing on
# the product page shows the board.
#
# From that drawing, not measured on the board:
# - The mounting holes are 3.2 wide, 43 apart across and 36 apart along.
#   The edges of the board run through their middles, and around each hole
#   the board is a round ear.
# - The row of pins is 39.5 from the holes on the left. Its five pins, 2.54
#   apart, reach from 6.9 to 17.1 above the lower holes.
#
# Measured by the owner: the body of the pin header is 2.51 high.
#
# From photos, not measured:
# - Nothing but the pin header stands out on the back of the board.
# - Put with its pins in the last five rows of a breadboard 30 rows long,
#   the board reaches past the breadboard on the left and at the end. The
#   plate lies on the breadboard under most of the pad.
# - The board is 1.2 to 1.6 thick and the cover 1.5 to 3. The holes of the
#   cover pass an M3 screw, so they are 3.0 wide or more.
#
# CHECKS (recalculate all of them when a size changes)
# - On the mesh the plate is 2.5 thick and the pegs are 43 and 36 apart.
# - The notch stays 0.6 from the body of the pin header on three sides and
#   is open toward the edge of the board. Beside the pins the plate covers
#   the breadboard up to 3.5 from them, one hole of the row; the next
#   holes stay free for wires.
# - Sliced, the top of the plate is at 2.5: with layers of 0.1, not the
#   2.4 or 2.6 that layers of 0.2 would give. 0.01 less than the header
#   does not lean the board, which now lies on the plate all around.
# - The pegs with a foot of 3.3 and a top of 2.9 hold in the holes of the
#   board. Take the spacer off the bed when it has cooled: taken off warm,
#   it bent and then shifted.
# - The pegs end 3.1 above the plate. For a board of 1.2 to 1.6 and a
#   cover of 1.5 to 3 they reach 1.5 or more into the cover and do not
#   stand out of it. The part in the cover, 2.9 wide, passes its holes.
model 'touchpad_spacer' do
  print_settings layer_height: 0.1,
                 wall_loops: 3,
                 top_shell_layers: 5,
                 sparse_infill_density: '100%'

  # How thick the plate is: as high as the black body of the pin header.
  param :thickness, 2.5, range: 1.5..4.0, step: 0.1
  # The pegs: how wide at the foot and at the top, and how high. The holes
  # are 3.2 wide. A foot wider than that wedges in.
  param :peg_foot, 3.3, range: 2.8..3.6, step: 0.05
  param :peg_top, 2.9, range: 2.4..3.2, step: 0.05
  param :peg_height, 1.2, range: 0.6..2.0, step: 0.1
  # How high the pegs reach above the plate, through the board and into
  # the acrylic cover.
  param :peg_reach, 3.1, range: 2.0..5.0, step: 0.1
  # How far the notch stays from the body of the pin header.
  param :pin_clearance, 0.6, range: 0.3..2.0, step: 0.1

  holes_across = 43.0
  holes_along = 36.0
  ear = 3.5
  pins_at = 39.5
  pins_from = 6.9
  pins_to = 17.1
  pitch = 2.54

  # The origin is the lower hole on the left.
  plate = box(holes_across, holes_along, thickness).move(x: holes_across / 2.0, y: holes_along / 2.0)
  pegs = [[0, 0], [holes_across, 0], [0, holes_along], [holes_across, holes_along]].map do |across, along|
    cylinder(diameter: ear * 2, height: thickness).move(x: across, y: along) +
      cylinder(diameter: peg_foot, top_diameter: peg_top, height: peg_height).move(x: across, y: along).up(thickness) +
      cylinder(diameter: peg_top, height: peg_reach - peg_height).move(x: across, y: along).up(thickness + peg_height)
  end.reduce { |sum, peg| sum + peg }
  notch_from = pins_at - pitch / 2.0 - pin_clearance
  notch_low = pins_from - pitch / 2.0 - pin_clearance
  notch_high = pins_to + pitch / 2.0 + pin_clearance
  notch = box(20, notch_high - notch_low, thickness + 2).move(x: notch_from + 10, y: (notch_high + notch_low) / 2.0, z: -1)

  part :spacer, color: :charcoal do
    (plate + pegs - notch).move(x: -holes_across / 2.0, y: -holes_along / 2.0)
  end
end
