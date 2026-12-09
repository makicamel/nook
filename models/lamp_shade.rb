# A closed shade around the whole bulb of a clip light, lit through its wall.
# Its outline is a superellipse, the curve between an ellipse and a
# rectangle, turned around the axis of the lamp: a superegg. It reads as a
# cylinder, but has no straight line or plain arc in it, and like an egg it
# can be a little narrower at one end. The white ring on the socket cannot
# come off, so the shade is held by three pieces that screw together.
# - base: two halves that close around the socket from the sides, between
#   the black cover and the ring
# - back: passes over the ring and screws onto the base, which holds the
#   halves together
# - front: goes over the bulb and screws onto the back
#
# lamp_shade shows them put together, to look at the shape. The other three
# models are one piece each in the position it prints in, and the dimensions
# have to be set to the same values on each of them.
%w[lamp_shade lamp_shade_front lamp_shade_back lamp_shade_base].each do |name|
  model name do
    param :body_diameter, 148, range: 110..176
    param :length, 150, range: 130..176
    # 2 is an ellipsoid, and the higher the closer to a cylinder.
    param :squareness, 3.2, range: 2.0..6.0, step: 0.1
    # How much narrower the front is than the middle, as a ratio.
    param :front_taper, 0.05, range: -0.15..0.15, step: 0.01
    # How much is cut off each pointed end, which leaves a flat face to
    # print on and to sit against the base.
    param :end_cut, 2.5, range: 0.5..8.0, step: 0.5
    param :wall, 1.2, range: 0.8..3.2, step: 0.4
    # Where the back ends and the front begins, from the back face.
    param :back_height, 45, range: 10..80
    param :joint_height, 10, range: 6..20
    param :socket_diameter, 40, range: 30..50, step: 0.5
    # The back has to pass over the ring, so its thread is wider than the ring.
    param :ring_diameter, 50, range: 40..60, step: 0.5
    # From the black cover to the ring pushed as far forward as it goes.
    param :base_length, 20, range: 10..40, step: 0.5
    param :flange_height, 2, range: 1..4, step: 0.2
    param :thread_pitch, 4, range: 2..6, step: 0.5
    param :thread_depth, 1.5, range: 0.5..2.5, step: 0.1
    param :thread_clearance, 0.3, range: 0.1..0.8, step: 0.05
    param :socket_clearance, 0.2, range: 0.0..1.0, step: 0.05

    size = 400
    # A box stands on z = 0, so it keeps what is above the height it is raised to.
    above = ->(z) { box(size, size, size).up(z) }
    below = ->(z) { box(size, size, size).up(z - size) }
    thread = ->(diameter, height) { screw(diameter: diameter, height: height, pitch: thread_pitch, depth: thread_depth) }

    # The ridge of the front's thread is one millimeter longer than the ring
    # of the back, so that the front closes on the back before the ring runs
    # out of thread.
    ridge_height = joint_height + 1

    # The radius of the outline at a height from the back face. The superegg
    # is end_cut longer than the shade at both ends, where it is cut flat.
    half_length = length / 2.0 + end_cut
    radius_at = lambda do |z|
      t = (z + end_cut) / half_length - 1
      body_diameter / 2.0 * (1 - front_taper * t) * (1 - t.abs**squareness)**(1.0 / squareness)
    end
    # The points crowd toward the ends, where the outline turns quickly.
    steps = 240
    outline = (0..steps).map do |step|
      z = length / 2.0 * (1 - Math.cos(Math::PI * step / steps))
      [radius_at.call(z), z]
    end
    profile = [[0, 0], *outline, [0, length]]
    outer = revolve(profile)
    hollow = revolve(profile, offset: -wall)

    base_thread_diameter = ring_diameter + thread_depth * 2 + 1
    base_whole = cylinder(diameter: base_thread_diameter + 6, height: flange_height) +
                 thread.call(base_thread_diameter, base_length - flange_height).up(flange_height) -
                 cylinder(diameter: socket_diameter + socket_clearance * 2, height: base_length + 2).up(-1)
    # Each half stops short of the middle, which leaves room for the back to
    # press them onto the socket.
    base_half = ->(sign) { base_whole & box(size, size / 2.0, base_length).move(y: sign * (size / 4.0 + 0.2)) }

    # The collar inside the back face screws onto the base. Its hole starts
    # below the face so that it goes through.
    collar_height = base_length - flange_height
    nut_diameter = base_thread_diameter + thread_clearance * 2
    collar = cylinder(diameter: nut_diameter + 4, height: collar_height)
    collar_hole = thread.call(nut_diameter, collar_height + 2).up(-1)

    # The joint between the back and the front. A threaded ring stands on the
    # back inside the wall of the front, so the outside stays one surface
    # with a single line where the two meet. Where the wall is further out
    # than a thread, the gap is filled, and the hollow narrows to the thread
    # along a 45 degree slope, which prints without support.
    # The threads are as wide as the hollow where the two pieces meet. The
    # wall leans there, so it is thicker across than its thickness.
    lean = (radius_at.call(back_height + 0.5) - radius_at.call(back_height - 0.5)).abs
    inner_diameter = (radius_at.call(back_height) - wall * Math.sqrt(1 + lean**2)) * 2
    slope_height = 15
    ring_thread_diameter = inner_diameter - thread_clearance * 2
    ring_hole_diameter = ring_thread_diameter - thread_depth * 2 - 2.4
    ring = thread.call(ring_thread_diameter, joint_height) - cylinder(diameter: ring_hole_diameter, height: joint_height)
    back_hollow = hollow & (below.call(back_height - slope_height) +
                            cylinder(diameter: ring_hole_diameter + slope_height * 2, top_diameter: ring_hole_diameter, height: slope_height)
                              .up(back_height - slope_height))
    back = (outer & below.call(back_height)) - back_hollow + ring.up(back_height) + collar - collar_hole

    ridge_diameter = inner_diameter - thread_depth * 2
    ridge_top = back_height + ridge_height
    front_hollow = hollow & (cylinder(diameter: ridge_diameter, height: ridge_height).up(back_height) +
                             cylinder(diameter: ridge_diameter, top_diameter: ridge_diameter + slope_height * 2, height: slope_height).up(ridge_top) +
                             above.call(ridge_top + slope_height))
    front = (outer & above.call(back_height)) - front_hollow - thread.call(inner_diameter, ridge_height).up(back_height)

    case name
    when 'lamp_shade'
      part(:front, color: :ivory_white) { front }
      part(:back, color: :ivory_white) { back }
      part(:base, color: :charcoal) { (base_half.call(1) + base_half.call(-1)).up(-flange_height) }
    when 'lamp_shade_front'
      part(:front, color: :ivory_white) { front.rotate(x: 180).up(length) }
    when 'lamp_shade_back'
      part(:back, color: :ivory_white) { back }
    when 'lamp_shade_base'
      part(:base, color: :charcoal) { base_half.call(1).move(y: 3) + base_half.call(-1).move(y: -3) }
    end
  end
end
