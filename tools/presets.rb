# Writes js/presets.json from the system presets of the Bambu Studio
# installed on this machine: the printer, the process and each filament in
# colors.yml, with what they inherit filled in. A 3MF carries them as its
# project settings, which Bambu Studio needs to load the file as a project
# and not as bare geometry.
#
#   ruby tools/presets.rb
#
# Run it again after Bambu Studio updates its presets.
require 'json'
require 'yaml'

ROOT = File.expand_path('..', __dir__)
SYSTEM = File.expand_path('~/Library/Application Support/BambuStudio/system/BBL')
APP = '/Applications/BambuStudio.app/Contents/Info.plist'
PRINTER = 'Bambu Lab A1 mini 0.4 nozzle'
PROCESS = '0.20mm Standard @BBL A1M'
# The build plate on the printer. A project sets Bambu Studio's plate type,
# which is Cool Plate when the project does not name one.
PLATE = 'Textured PEI Plate'
# Where the prime tower for a model of more than one filament starts, at
# the back left of the 180 mm bed. A project without it puts the tower at
# y 220, off the bed. The tower is 35 wide and grows toward the back.
PRIME_TOWER = { 'wipe_tower_x' => ['15'], 'wipe_tower_y' => ['140'] }.freeze
# Not settings: what a preset file says about itself.
OWN = %w[type name from inherits include setting_id instantiation filament_id base_id].freeze

# A preset takes its values from the one it inherits, then from the ones it
# includes, then from itself. The start and end G-code of the printer are in
# presets it includes: without them it gets those of another printer.
def preset(kind, name)
  own = JSON.parse(File.read(File.join(SYSTEM, kind, "#{name}.json")))
  parent = own['inherits'].to_s.empty? ? {} : preset(kind, own['inherits'])
  included = Array(own['include']).map { |other| preset(kind, other) }
  [parent, *included, own].reduce(:merge)
end

def settings(kind, name)
  preset(kind, name).reject { |key, _| OWN.include?(key) }
end

version = File.read(APP)[%r{<key>CFBundleShortVersionString</key>\s*<string>([^<]+)</string>}, 1]
filaments = YAML.load_file(File.join(ROOT, 'colors.yml')).values.map { |entry| entry['filament'] }.uniq
presets = {
  version: version,
  printer: PRINTER,
  process: PROCESS,
  settings: settings('machine', PRINTER).merge(settings('process', PROCESS), { 'curr_bed_type' => PLATE }, PRIME_TOWER),
  filaments: filaments.to_h do |filament|
    name = "Bambu #{filament} @BBL A1M"
    [filament, { name: name, id: preset('filament', name)['filament_id'], settings: settings('filament', name) }]
  end
}
File.write(File.join(ROOT, 'js/presets.json'), "#{JSON.generate(presets)}\n")
puts "Bambu Studio #{version}: #{filaments.join(', ')}"
