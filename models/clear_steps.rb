# A strip for comparing how clearly marks show through clear filament of
# different thicknesses. Like ruby_plate it prints face down. From the bed: a
# clear front that gets thicker step by step, black bars, and a clear back.
# Step n has n bars, so that the steps can be told apart after printing.
model 'clear_steps' do
  printed_upside_down

  param :steps, 5, range: 2..6
  param :first_thickness, 0.2, range: 0.2..0.6, step: 0.2
  param :thickness_step, 0.2, range: 0.2..0.4, step: 0.2
  param :step_width, 10, range: 10..16
  param :depth, 14, range: 10..30
  param :bar_width, 0.8, range: 0.4..1.2, step: 0.1
  param :bar_thickness, 0.4, range: 0.2..1.0, step: 0.2
  param :back_thickness, 0.8, range: 0.4..2.0, step: 0.2

  count = steps.to_i
  front = ->(step) { first_thickness + thickness_step * step }
  # The back is flat: every step is as high as the thickest one.
  height = front.call(count - 1) + bar_thickness + back_thickness
  bar_length = depth - 4

  bars = []
  (0...count).each do |step|
    center = (step - (count - 1) / 2.0) * step_width
    (0..step).each do |bar|
      x = center + (bar - step / 2.0) * bar_width * 2
      bars << box(bar_width, bar_length, bar_thickness).move(x: x, z: front.call(step))
    end
  end
  bars = bars.inject(:+)

  part :clear, color: :clear do
    box(step_width * count, depth, height) - bars
  end

  part :bars, color: :charcoal do
    bars
  end
end
