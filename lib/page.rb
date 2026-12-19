require 'js'

module Nook
  # The side panel. Every change of a control rebuilds the model and hands it
  # to the JavaScript host, which makes the meshes and draws them.
  class Page < Funicular::Component
    def initialize_state
      { model: initial_model, values: {}, colors: {}, ams: JSON.parse(host[:ams]), display: 'color', upside_down: nil, reminding: false }
    end

    def component_mounted
      show
    end

    def component_updated
      show
    end

    def render
      @built = build
      div do
        h1 { 'nook' }
        model_field
        if @built[:error]
          p(id: 'message') { @built[:error] }
        else
          param_section(@built[:params])
          part_section(@built[:parts])
        end
        ams_section
        display_section
        button(disabled: !@built[:error].nil?, onclick: -> { download }) { 'Download 3MF' }
        reminder if state[:reminding]
      end
    end

    private

    def host
      JS.global[:nookHost]
    end

    def palette
      @palette ||= JSON.parse(host[:palette])
    end

    # A model file is edited by hand, so a mistake in it or a color name
    # missing from colors.yml is shown on the page instead of the model.
    def build(values = state[:values])
      model = Nook.build(state[:model], values)
      model[:parts].each do |part|
        part[:color] = state[:colors][part[:name]] || part[:color]
        entry = palette.fetch(part[:color])
        part[:hex] = entry['color']
        part[:opacity] = entry['opacity'] || 1
        part[:print] = entry['print'] || {}
        part[:filament] = entry['filament']
        part[:preset] = entry['preset'] || {}
        slot = state[:ams].index(part[:color])
        part[:slot] = slot + 1 if slot
      end
      model
    rescue StandardError => error
      { error: "#{error.class}: #{error.message}" }
    end

    def show
      return if @built[:error]

      fit_camera = @shown_model != state[:model]
      @shown_model = state[:model]
      host.show(JSON.generate(@built), state[:display], upside_down?, fit_camera)
    end

    # Until the checkbox is used, a model that prints upside down is shown turned over.
    def upside_down?
      state[:upside_down].nil? ? @built[:printed_upside_down] : state[:upside_down]
    end

    # The chosen model is kept in the URL fragment, so that a reload or a
    # shared link opens the same model.
    def initial_model
      name = JS.global[:location][:hash].to_s.delete_prefix('#')
      Nook::REGISTRY.key?(name) ? name : Nook::REGISTRY.keys.first
    end

    def choose_model(name)
      JS.global[:location][:hash] = name
      patch(model: name, values: {}, colors: {}, upside_down: nil)
    end

    def model_field
      label(class: 'field') do
        span { 'Model' }
        select(onchange: ->(event) { choose_model(event.target[:value]) }) do
          Nook::REGISTRY.keys.each do |name|
            option(value: name, selected: name == state[:model]) { name }
          end
        end
      end
    end

    def param_section(params)
      section do
        div(class: 'heading') do
          h2 { 'Dimensions' }
          button(class: 'reset', onclick: -> { patch(values: {}) }) { 'Reset all' } if params.any? { |param| param[:value] != param[:default] }
        end
        params.each do |param|
          # The slider comes before the reset button, so that a click on the
          # name goes to the slider.
          label(class: 'param', key: "#{state[:model]}/#{param[:name]}",
                onmouseenter: -> { try_out(param) }, onmouseleave: -> { end_try_out }) do
            span { param[:name] }
            span(class: 'param-value') { param[:value].to_s }
            input(type: 'range', min: param[:min], max: param[:max], step: param[:step], value: param[:value],
                  oninput: ->(event) { patch(values: state[:values].merge(param[:name] => number(event.target[:value]))) })
            if param[:value] != param[:default]
              button(class: 'reset', onclick: -> { patch(values: state[:values].reject { |name, _| name == param[:name] }) }) { "Reset to #{param[:default]}" }
            end
          end
        end
      end
    end

    # While the pointer is on a slider, the preview goes back and forth
    # between the model with the number a little lower, the model as it is,
    # and the model with the number a little higher, which shows what the
    # number changes. A little is a fifth of the slider, on a step of it and
    # no further than its ends. A number the model cannot be built at is
    # left out. Building takes a moment, so it waits until the
    # pointer has rested on the slider, and a pointer on its way past starts
    # nothing.
    def try_out(param)
      @trying = param[:name]
      sleep 0.3
      return unless @trying == param[:name]

      reach = (param[:max] - param[:min]) * 0.2
      nearby = [-1, 1].map do |side|
        steps = ((param[:value] + side * reach - param[:min]) / param[:step].to_f).round
        # PicoRuby has no clamp. Rounding takes away what adding steps of 0.02
        # leaves behind, such as 0.16000000000000003.
        within = [[param[:min] + steps * param[:step], param[:min]].max, param[:max]].min
        number(((within * 10_000).round / 10_000.0).to_s)
      end
      ends = nearby.reject { |value| value == param[:value] }.map do |value|
        model = build(state[:values].merge(param[:name] => value))
        model[:error] ? nil : { label: "#{param[:name]} #{value}", parts: model[:parts] }
      end
      host.tryOut(JSON.generate(ends.compact), "#{param[:name]} #{param[:value]}")
    end

    def end_try_out
      @trying = nil
      host.endTryOut
    end

    def part_section(parts)
      section do
        h2 { 'Parts' }
        ul(id: 'parts') do
          parts.each do |part|
            li(key: "#{state[:model]}/#{part[:name]}") do
              span(class: 'swatch', style: "background: #{part[:hex]}; opacity: #{part[:opacity]}")
              span { part[:slot] ? "#{part[:name]} (AMS #{part[:slot]})" : "#{part[:name]} (not in AMS)" }
              select(onchange: ->(event) { patch(colors: state[:colors].merge(part[:name] => event.target[:value])) }) do
                palette.each_key do |name|
                  option(value: name, selected: name == part[:color]) { name }
                end
              end
            end
          end
        end
      end
    end

    # Which color sits in each AMS slot. Spools get swapped, so this is chosen
    # here and remembered by the browser. The exported 3MF gives each part the
    # slot of its color.
    def ams_section
      section do
        h2 { 'AMS' }
        ul(id: 'ams') do
          state[:ams].each_with_index do |color, index|
            entry = palette[color]
            li(key: "ams/#{index}") do
              span(class: 'swatch', style: entry ? "background: #{entry['color']}; opacity: #{entry['opacity'] || 1}" : 'visibility: hidden')
              span { (index + 1).to_s }
              select(onchange: ->(event) { load_spool(index, event.target[:value]) }) do
                option(value: '', selected: color == '') { '-' }
                palette.each_key do |name|
                  option(value: name, selected: name == color) { name }
                end
              end
            end
          end
        end
      end
    end

    def load_spool(slot, color)
      ams = []
      state[:ams].each_with_index { |loaded, index| ams << (index == slot ? color : loaded) }
      host.saveAms(JSON.generate(ams))
      patch(ams: ams)
    end

    def display_section
      section do
        h2 { 'Display' }
        div(class: 'choices') do
          { 'color' => 'Color', 'mesh' => 'Mesh' }.each do |mode, text|
            label do
              input(type: 'radio', name: 'display', value: mode, checked: mode == state[:display],
                    onchange: ->(_event) { patch(display: mode) })
              span { text }
            end
          end
        end
        label(class: 'choices') do
          input(type: 'checkbox', checked: upside_down?, onchange: ->(event) { patch(upside_down: event.target[:checked]) })
          span { 'Upside down' }
        end
      end
    end

    def download
      host.download
      patch(reminding: true) unless presets.empty? && @built[:by_hand].empty?
    end

    # The parts whose color asks for filament preset settings, one per color.
    def presets
      listed = {}
      @built[:parts].each { |part| listed[part[:color]] = part unless part[:preset].empty? }
      listed
    end

    # Shown over the page after a download: what to set by hand in Bambu
    # Studio before printing, because the 3MF cannot carry it.
    def reminder
      div(id: 'reminder') do
        div do
          unless @built[:by_hand].empty?
            h2 { 'Set in the process in Bambu Studio' }
            ul do
              @built[:by_hand].each do |name, value|
                li(key: "by_hand/#{name}") { "#{name} #{value}" }
              end
            end
          end
          h2 { 'Set in the filament preset in Bambu Studio' } unless presets.empty?
          presets.each do |color, part|
            p { "#{part[:filament]} (#{color})" }
            ul do
              part[:preset].each do |name, value|
                li(key: "preset/#{color}/#{name}") { "#{name} #{value}" }
              end
            end
          end
          button(onclick: -> { patch(reminding: false) }) { 'OK' }
        end
      end
    end

    # A range input reports "30" or "2.2". Whole numbers stay integers so that
    # the page shows 30 instead of 30.0.
    def number(text)
      value = text.to_f
      value == value.to_i ? value.to_i : value
    end
  end
end

Funicular.start(Nook::Page, container: 'panel')
