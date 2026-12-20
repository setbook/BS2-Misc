require_relative "rgss_stub"

SRC = "/sdcard/Download/DSH-Go/BS冷狐/bs2/Data"
DST = "/root/workspace/bs/port2/Data"
require "fileutils"
FileUtils.mkdir_p(DST)

AD_PAT = /lybh|Q群|群号|官网|免费游戏请查看|加群|冷月白狐官网/i

def clean_text(s)
  return s if s.nil?
  s.to_s.split(/\r?\n/).reject { |l| l =~ AD_PAT }.join("\r\n")
end

def load_file(name)
  raw = File.binread(File.join(SRC, name))
  stub_classes(raw)
  Marshal.load(raw)
end

def save_file(name, obj)
  File.binwrite(File.join(DST, name), Marshal.dump(obj))
  puts "写入 #{name}: #{File.size(File.join(DST, name))} 字节"
end

# 1) 道具 995-999
items = load_file("Items.rvdata2")
new_items = Array.new(1000)
(995..999).each { |i| new_items[i] = items[i] }
new_items.compact.each do |it|
  it.instance_variable_set(:@description, clean_text(it.instance_variable_get(:@description)))
end
save_file("Items.rvdata2", new_items)

# 2) 技能 997-998
skills = load_file("Skills.rvdata2")
new_skills = Array.new(1000)
(997..998).each { |i| new_skills[i] = skills[i] }
new_skills.compact.each do |s|
  s.instance_variable_set(:@description, clean_text(s.instance_variable_get(:@description)))
end
save_file("Skills.rvdata2", new_skills)

# 3) 状态 996-999
states = load_file("States.rvdata2")
new_states = Array.new(1000)
(996..999).each { |i| new_states[i] = states[i] }
save_file("States.rvdata2", new_states)

# 4) 公共事件 998-999，删除广告行(401)
ev = load_file("CommonEvents.rvdata2")
new_ev = Array.new(1000)
GOLD_VAL = 1_000_000_000
LEVEL_VAL = 500
[998, 999].each do |i|
  e = ev[i]
  next unless e
  lst = e.instance_variable_get(:@list)
  clean = lst.reject do |c|
    c.instance_variable_get(:@code) == 401 && c.instance_variable_get(:@parameters)[0].to_s =~ AD_PAT
  end
  clean.each do |c|
    code = c.instance_variable_get(:@code)
    par = c.instance_variable_get(:@parameters)
    case code
    when 125
      # 金币：增加/减少都放大到 10 亿
      par[2] = GOLD_VAL if par[2].is_a?(Numeric) && par[2] > 0
    when 316
      # 等级：一次 +500 / -500
      par[4] = LEVEL_VAL if par[4].is_a?(Numeric) && par[4] > 0
    when 102
      par[0] = par[0].map { |x| x.to_s.gsub("+99", "+#{LEVEL_VAL}").gsub("-99", "-#{LEVEL_VAL}") }
    when 402
      par[1] = par[1].to_s.gsub("+99", "+#{LEVEL_VAL}").gsub("-99", "-#{LEVEL_VAL}") if par[1].is_a?(String)
    when 401
      par[0] = par[0].to_s.gsub("2,000,000", "10亿").gsub("1,000,000", "10亿")
    end
  end
  e.instance_variable_set(:@list, clean)
  new_ev[i] = e
end
save_file("CommonEvents.rvdata2", new_ev)

puts "\n清理后的道具描述:"
new_items.compact.each_with_index do |it, i|
  puts "  [#{it.instance_variable_get(:@id)}] #{it.instance_variable_get(:@name)}"
  puts "      #{it.instance_variable_get(:@description).inspect[0,90]}"
end
