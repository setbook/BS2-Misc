require_relative "rgss_stub"
def L(p); raw=File.binread(p); stub_classes(raw); Marshal.load(raw); end
a = L("/sdcard/Download/DSH-Go/BS冷狐/bs1/Data/CommonEvents.rvdata2")
b = L("/sdcard/MTool/Games/black souls/Mods/big_mods/冷狐作弊/Data/CommonEvents.rvdata2")
[998, 999].each do |i|
  la = a[i].instance_variable_get(:@list)
  lb = b[i].instance_variable_get(:@list)
  sig = ->(l) { l.map { |c| [c.instance_variable_get(:@code), c.instance_variable_get(:@parameters).inspect] } }
  sa, sb = sig.call(la), sig.call(lb)
  removed = sa - sb
  added = sb - sa
  puts "=== 事件#{i}: 原#{la.size} → 新#{lb.size}"
  puts "  删除 #{removed.size} 条:"
  removed.first(8).each { |c| puts "    code#{c[0]} #{c[1][0,60]}" }
  puts "  新增/改动 #{added.size} 条:"
  added.first(8).each { |c| puts "    code#{c[0]} #{c[1][0,60]}" }
end
