# A plain box, open at the top. width, depth and height are its outside.
model 'box' do
  # For smooth walls: thin layers, and one seam at the back that slopes into
  # itself instead of ending in a step. The outer wall prints first, so that
  # the inner one does not push it out of line.
  print_settings layer_height: 0.12,
                 seam_position: 'back',
                 seam_slope_type: 'all',
                 wall_sequence: 'outer wall/inner wall'
  # The spiral mode prints the wall as one line that climbs without a seam,
  # as thick as that line whatever wall is.
  set_by_hand 'スパイラル' => 'オン（プロセスを「全般」にして、「その他」の「特別モード」。継ぎ目をなくすとき）'

  param :width, 73, range: 30..200
  param :depth, 54, range: 30..200
  param :height, 78, range: 20..200
  # The wall and the floor are both this thick. 0.8 is two lines of a 0.4 mm nozzle.
  param :wall, 0.8, range: 0.8..3.2, step: 0.4
  param :corner_radius, 4, range: 0..15, step: 0.5

  outline = [[-width / 2.0, -depth / 2.0], [width / 2.0, -depth / 2.0], [width / 2.0, depth / 2.0], [-width / 2.0, depth / 2.0]]
  # The inside corners are rounded around the same centers as the outside.
  inner_radius = corner_radius > wall ? corner_radius - wall : 0

  part :box, color: :clear do
    prism(outline, height: height, corner_radius: corner_radius) -
      prism(outline, height: height, offset: -wall, corner_radius: inner_radius).up(wall)
  end
end
