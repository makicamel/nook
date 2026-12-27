# nook

A shelf for small things to 3D print. Shapes are written in Ruby, previewed in the browser, and exported as 3MF.

## Usage

The site consists of static files only. Serve it locally with Ruby's static server, which needs the webrick gem.

```bash
ruby -run -e httpd . -p 8932
```

Open http://localhost:8932 and choose a model.

- Moving a dimension slider updates the shape
- Each part can be given a filament color
- Switching the display to "Mesh" drops the colors and shows how the surface is split into triangles
- "Upside down" turns the preview over. It starts checked for a model declared with `printed_upside_down`
- "Filament" is a rough weight of the filament the print takes, worked out from the shape and the print settings. The slicer gives the true amount
- "Download 3MF" saves a file to open in a slicer

## Writing a model

Put a model in a file in `models/` and add the file name to `models/index.json`. A file can define several models, such as the pieces of one thing that share their dimensions.

```ruby
model 'ruby' do
  printed_upside_down

  param :diameter, 40, range: 20..80
  param :facets, 8, range: 6..16, step: 2

  part :gem, color: :dark_red do
    face = cylinder(diameter: 24, top_diameter: diameter, height: 8, segments: facets)
    point = cylinder(diameter: diameter, top_diameter: 0, height: 24, segments: facets).up(8)
    face + point
  end
end
```

- `param`
    - An adjustable number with a default and a range. Its value is read through a method of the same name. While the pointer is on its slider, the preview goes back and forth between a little lower and a little higher, which shows what the number changes. A changed number can be put back to its default
- `part`
    - A part printed in one color. The value of the block becomes its shape. A model with several colors has one part per color
- `box(width, depth, height)`, `cylinder(diameter:, height:)`
    - Shapes centered on the x and y axes, with the bottom face on z = 0
- `cylinder(..., top_diameter:, segments:)`
    - Optional arguments. `top_diameter` makes a cone, and a few `segments` make a prism or pyramid
- `screw(diameter:, height:, pitch:, depth:)`
    - A threaded rod. Cutting a slightly wider one out of a shape leaves the thread of a nut
- `prism(points, height:, offset:, corner_radius:)`
    - A flat outline given as `[x, y]` points, raised to `height`. `offset` grows the outline outward, or shrinks it when negative, and `corner_radius` rounds its corners
- `revolve(points, offset:)`
    - A flat outline given as `[radius, height]` points, turned around the z axis. `offset` grows or shrinks the surface
- `+`, `-`, `&`
    - Union, difference, and intersection of shapes
- `skin(rings)`
    - A solid with a free surface, given as closed rings of `[x, y, z]` points listed from the bottom up. Every ring is joined to the next one
- `skin(rings, thin: true)`
    - For a bent sheet: each ring goes along one side of the sheet and back along the other, and the ends are closed across the sheet
- `wrap(shape, ...)`
    - Wraps the given shapes tightly, like stretched film (the convex hull)
- `move(x:, y:, z:)`, `up(distance)`
    - Move a shape
- `rotate(x:, y:, z:)`
    - Rotate a shape around the axes through the origin, in degrees
- `scale(ratio)`
    - Make a shape ratio times as large, measured from the origin
- `printed_upside_down`
    - Declares that the model prints upside down, with its top on the bed. The preview shows it turned over
- `print_settings(layer_height: 0.12, seam_position: 'back')`
    - Print settings for Bambu Studio that belong to the shape of the model, written with Bambu Studio's own setting names. The exported 3MF applies them to the whole object. Only settings that Bambu Studio lets an object override can ride this way. Ones for the whole plate go in `plate_settings`
- `fine_layers(from: 24, to: 33, layer_height: 0.08)`
    - Thinner layers between two heights above the bed, for a place where the steps of the layers show, such as the top of a hole that lies on its side. The rest of the model keeps the `layer_height` given to `print_settings`
- `plate_settings(spiral_mode: 1)`
    - Print settings for the whole plate, which an object cannot override, written with Bambu Studio's own setting names. The exported 3MF writes them into the process of its project settings

Lengths are in millimeters.

## Colors

A part names its color from the list in `colors.yml`.

```yaml
dark_red: { filament: 'PLA Matte', code: '11202', color: '#BB3D43' }
clear: { filament: 'PETG Translucent', code: '32101', color: '#FFFFFF', opacity: 0.3 }
```

`color` and `code` come from Bambu Studio's filament color table. `opacity` is for translucent filaments and defaults to 1.

A color can carry print settings for Bambu Studio under `print`, written with Bambu Studio's own setting names. The exported 3MF applies them to every part of that color.

```yaml
clear:
  filament: 'PETG Translucent'
  print:
    sparse_infill_density: '100%'
    sparse_infill_pattern: alignedrectilinear
```

Settings to tune in the filament's preset in Bambu Studio, such as the flow ratio, go under `preset` as the name Bambu Studio shows and the value to set. The page shows them after a download for the colors the model uses.

## Project settings

The exported 3MF carries Bambu Studio's project settings: the printer (A1 mini, 0.4 mm nozzle), the process (0.20mm Standard), the build plate (Textured PEI) and the filament of each part. Bambu Studio opens it as a project with these settings, and not as bare geometry. Settings changed in Bambu Studio for an earlier file do not carry over.

The values come from the system presets of Bambu Studio, written into `js/presets.json` by a script. Run it again after Bambu Studio updates its presets.

```sh
ruby tools/presets.rb
```

The AMS section of the page records which color sits in each slot. The exported 3MF gives every part the slot of its color, which is the number of the filament in Bambu Studio's list. Spools get swapped, so this is chosen on the page and kept in the browser instead of written in a file.

## Structure

```
lib/nook.rb       DSL for describing models
lib/page.rb       Control panel (a Funicular component)
models/           Models
colors.yml        Filament colors
js/               Mesh calculation, preview, and 3MF export
js/presets.json   Bambu Studio presets for the project settings
tools/presets.rb  Writes js/presets.json
```

Ruby builds a tree of operations such as "subtract a cylinder from a cylinder", and JavaScript turns the tree into meshes. The control panel is written in Ruby as well. Libraries are loaded from a CDN with pinned versions.

- [PicoRuby.wasm](https://www.npmjs.com/package/@picoruby/wasm-wasi)
    - Runs Ruby in the browser
- [Funicular](https://picoruby.org/funicular)
    - Renders the control panel. Bundled with PicoRuby.wasm
- [manifold-3d](https://github.com/elalish/manifold)
    - Calculates the union, difference, and intersection of shapes
- [three.js](https://threejs.org/)
    - Draws the preview
- [js-yaml](https://github.com/nodeca/js-yaml)
    - Reads `colors.yml`
