#!/usr/bin/env ruby
# Stop hook for nook. When a turn changed a model file, the reply has to
# say in a line whether the model does what it is for (see "形を書く前に
# 機能を決める" in CLAUDE.md), or that nothing about the function changed.
# Otherwise the stop is blocked and the reply has to be redone. The working
# behind that line belongs in the model file, not in the reply.
require 'json'

HEADING = '機能の確認'
NO_CHANGE = '機能に関わる変更なし'
MODEL_FILE = %r{models/[\w-]+\.rb}
WRITES = /open\([^)]*['"]w['"]|\.write\(|>\s*models\/|sed -i/

input = JSON.parse($stdin.read)
rows = File.readlines(input['transcript_path']).map do |line|
  JSON.parse(line)
rescue JSON::ParserError
  nil
end.compact

# A turn starts at the last message the user typed: text, not a tool result
# and not a note from the harness.
typed = lambda do |row|
  next false unless row['type'] == 'user' && !row['isMeta']

  content = row.dig('message', 'content')
  content.is_a?(String) || (content.is_a?(Array) && content.none? { |part| part['type'] == 'tool_result' })
end
start = rows.rindex(&typed) || 0
turn = rows[start..].select { |row| row['type'] == 'assistant' }
parts = turn.flat_map { |row| row.dig('message', 'content') || [] }.select { |part| part.is_a?(Hash) }

changed = parts.select { |part| part['type'] == 'tool_use' }.any? do |use|
  given = use['input'] || {}
  case use['name']
  when 'Edit', 'Write' then given['file_path'].to_s.match?(/#{MODEL_FILE}\z/)
  when 'Bash' then given['command'].to_s.match?(MODEL_FILE) && given['command'].to_s.match?(WRITES)
  else false
  end
end
exit 0 unless changed

reply = input['last_assistant_message'] || parts.select { |part| part['type'] == 'text' }.map { |part| part['text'] }.last.to_s
exit 0 if reply.include?(HEADING) || reply.include?(NO_CHANGE)

puts JSON.generate(
  decision: 'block',
  reason: "このターンでモデルのファイルを変えたのに、返答に「#{HEADING}」がありません。" \
          '変える前に確認した項目をすべて計算し直し、結論を「' + HEADING + '」として 1 行で書いてください（満たす、または満たさない点）。' \
          "計算の中身は返答に並べず、モデルのファイルの先頭のコメントに書きます。機能に関わらない変更の場合は「#{NO_CHANGE}」と書いてください。"
)
