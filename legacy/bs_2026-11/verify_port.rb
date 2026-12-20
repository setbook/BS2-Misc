require_relative "rgss_stub"
src = File.read("/root/workspace/mod/mod_script.rb")
i = src.index("module ConaproMerge"); j = src.index("def load_data(filename)")
eval(src[i...j])

ORIG = "/sdcard/MTool/Games/black souls/Data"
PORT = "/root/workspace/bs/port/Data"

def loadp(path)
  raw = File.binread(path); stub_classes(raw); Marshal.load(raw)
end

%w[Items Skills States CommonEvents].each do |f|
  b = loadp("#{ORIG}/#{f}.rvdata2")
  m = loadp("#{PORT}/#{f}.rvdata2")
  r = ConaproMerge.merge3(b, b, m, f)
  puts "#{f}: 原版#{b.size} + 模组#{m.size} → 合并#{r.size}  冲突#{ConaproMerge::CONFLICTS.size}"
  ConaproMerge::CONFLICTS.clear
end

items = ConaproMerge.merge3(loadp("#{ORIG}/Items.rvdata2"), loadp("#{ORIG}/Items.rvdata2"), loadp("#{PORT}/Items.rvdata2"), "Items")
ok = (995..999).all? { |k| items[k] && !items[k].instance_variable_get(:@name).to_s.empty? }
puts "道具995-999齐全: #{ok ? 'PASS' : 'FAIL'}"
ad = (995..999).any? { |k| items[k].instance_variable_get(:@description).to_s =~ /lybh|Q群|官网/i }
puts "去广告: #{ad ? 'FAIL 仍有广告' : 'PASS'}"
ev = ConaproMerge.merge3(loadp("#{ORIG}/CommonEvents.rvdata2"), loadp("#{ORIG}/CommonEvents.rvdata2"), loadp("#{PORT}/CommonEvents.rvdata2"), "CE")
[998,999].each do |k|
  e = ev[k]
  next puts "事件#{k}: 缺失" unless e
  ads = e.instance_variable_get(:@list).count { |c| c.instance_variable_get(:@code) == 401 && c.instance_variable_get(:@parameters)[0].to_s =~ /lybh|Q群|官网/i }
  puts "事件#{k} #{e.instance_variable_get(:@name)}: 指令#{e.instance_variable_get(:@list).size} 广告行#{ads}"
end
