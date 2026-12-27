# Describes printable models as trees of shape operations. The trees are plain
# hashes so that the JavaScript side can turn them into meshes.
module Nook
  REGISTRY = {}

  def self.define(name, &block)
    REGISTRY[name] = Definition.new(name, block)
  end

  def self.build(name, values = {})
    REGISTRY.fetch(name).build(values)
  end

  class Definition
    def initialize(name, block)
      @name = name
      @block = block
    end

    def build(values)
      builder = Builder.new(values)
      builder.instance_eval(&@block)
      { name: @name, params: builder.params, parts: builder.parts, print: builder.print_settings, plate: builder.plate_settings, printed_upside_down: builder.printed_upside_down? }
    end
  end

  class Builder
    attr_reader :params, :parts

    def initialize(values)
      @values = values
      @params = []
      @parts = []
      @printed_upside_down = false
      @print_settings = {}
      @plate_settings = {}
    end

    # A model is written in the position it prints in. This marks one that
    # prints with its top on the bed.
    def printed_upside_down
      @printed_upside_down = true
    end

    def printed_upside_down?
      @printed_upside_down
    end

    # Print settings for Bambu Studio that belong to the shape of the model,
    # such as the layer height, written with Bambu Studio's own setting
    # names. The exported 3MF applies them to the whole object. Without
    # arguments it returns the settings given so far.
    def print_settings(settings = {})
      settings.each { |key, value| @print_settings[key.to_s] = value }
      @print_settings
    end

    # Thinner layers between two heights above the bed, for a place where
    # the steps of the layers show, such as the top of a hole that lies on
    # its side. The rest of the model keeps the layer_height given to
    # print_settings.
    def fine_layers(from:, to:, layer_height:)
      bands = @print_settings['fine_layers'] ? "#{@print_settings['fine_layers']}|" : ''
      @print_settings['fine_layers'] = "#{bands}#{from};#{to};#{layer_height}"
    end

    # Print settings for the whole plate, which an object cannot override,
    # such as the spiral mode. The exported 3MF writes them into the process
    # of its project settings. Without arguments it returns the settings
    # given so far.
    def plate_settings(settings = {})
      settings.each { |key, value| @plate_settings[key.to_s] = value }
      @plate_settings
    end

    # Declares an adjustable number and defines a reader with the same name.
    def param(name, default, range:, step: 1)
      value = @values.fetch(name.to_s, default)
      @params << { name: name.to_s, value: value, default: default, min: range.first, max: range.last, step: step }
      define_singleton_method(name) { value }
    end

    # One part is printed with one filament. color is a name in colors.yml.
    def part(name, color:)
      @parts << { name: name.to_s, color: color.to_s, shape: yield.tree }
    end

    # Shapes are centered on the x and y axes and stand on z = 0.
    def box(width, depth, height)
      Shape.new(op: 'box', size: [width, depth, height])
    end

    # top_diameter makes a cone, and a few segments make a prism or pyramid.
    def cylinder(diameter:, height:, top_diameter: diameter, segments: nil)
      Shape.new(op: 'cylinder', diameter: diameter, top_diameter: top_diameter, height: height, segments: segments)
    end

    # A threaded rod. diameter is across the crests, and the grooves are depth
    # deep. The sides of the thread slope at 45 degrees when depth is 0.375
    # times pitch, and steeper ones need support. Cutting a slightly wider
    # screw out of a shape leaves the thread of a nut.
    def screw(diameter:, height:, pitch:, depth:)
      Shape.new(op: 'screw', diameter: diameter, height: height, pitch: pitch, depth: depth)
    end

    # A flat outline given as [x, y] points, raised to height. offset grows the
    # outline outward by that distance, or shrinks it when negative, keeping its
    # corners sharp, and corner_radius then rounds the outward corners.
    def prism(points, height:, offset: 0, corner_radius: 0)
      Shape.new(op: 'prism', points: points, height: height, offset: offset, corner_radius: corner_radius)
    end

    # A flat outline given as [radius, height] points from the axis and back
    # to it, turned around the z axis. offset grows the surface outward by
    # that distance, or shrinks it when negative, which gives the hollow of a
    # shell with a wall of one thickness.
    def revolve(points, offset: 0)
      Shape.new(op: 'revolve', points: points, offset: offset)
    end

    # A solid with a free surface, given as closed rings of [x, y, z] points
    # with the same number of points in each. Every ring is joined to the
    # next one, and the first and the last are closed with a face. The rings
    # run counterclockwise seen from above, and are listed from the bottom up.
    # A ring that is a thin loop, one side of a sheet and then the other
    # side back, is closed with thin: true: the face then joins each point
    # to the one across the sheet, not to the middle of the ring, which
    # lies off a sheet that bends.
    def skin(rings, thin: false)
      Shape.new(op: 'skin', rings: rings, thin: thin)
    end

    # Wraps the given shapes tightly, like stretched film: the convex hull.
    # Slices of different sizes stacked inside it make a slanted or rounded edge.
    def wrap(*shapes)
      Shape.new(op: 'wrap', children: shapes.map(&:tree))
    end
  end

  class Shape
    attr_reader :tree

    def initialize(tree)
      @tree = tree
    end

    def +(other)
      combine('union', other)
    end

    def -(other)
      combine('difference', other)
    end

    def &(other)
      combine('intersection', other)
    end

    def move(x: 0, y: 0, z: 0)
      Shape.new(op: 'move', offset: [x, y, z], child: @tree)
    end

    def up(distance)
      move(z: distance)
    end

    def rotate(x: 0, y: 0, z: 0)
      Shape.new(op: 'rotate', degrees: [x, y, z], child: @tree)
    end

    # The same shape, ratio times as large, measured from the origin.
    def scale(ratio)
      Shape.new(op: 'scale', ratio: ratio, child: @tree)
    end

    private

    def combine(op, other)
      Shape.new(op: op, children: [@tree, other.tree])
    end
  end
end

def model(name, &block)
  Nook.define(name, &block)
end
