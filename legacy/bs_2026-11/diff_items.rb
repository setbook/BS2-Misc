require_relative "rgss_stub"
def L(p); raw=File.binread(p); stub_classes(raw); Marshal.load(raw); end
SRC = "/sdcard/Download/DSH-Go/BS冷狐/bs1/Data/Items.rvdata2"
DST = "/sdcard/MTool/Games/black souls/Mods/big_mods/冷狐作弊/Data/Items.rvdata2"
a = L(SRC); b = L(DST)
(995..999).each do |i|
  x, y = a[i], b[i]
  next puts "#{i}: 移植缺失" unless y
  x.instance_variables.each do |iv|
    vx = x.instance_variable_get(iv); vy = y.instance_variable_get(iv)
    next if iv.to_s =~ /@effects/ # 单独比
    next if vx.inspect == vy.inspect
    puts "[#{i}] #{iv}: 原=#{vx.inspect[0,50]} 新=#{vy.inspect[0,50]}"
  end
  # effects
  ex = x.instance_variable_get(:@effects) || []
  ey = y.instance_variable_get(:@effects) || []
  if ex.size != ey.size
    puts "[#{i}] effects 数量: 原=#{ex.size} 新=#{ey.size}"
  end
end
