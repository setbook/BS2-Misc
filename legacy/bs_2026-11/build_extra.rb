require_relative "rgss_stub"
require "fileutils"
COLD = ARGV[0]; GAME = ARGV[1]; DST = ARGV[2]
FileUtils.mkdir_p(DST)
AD = /lybh|Q群|群号|官网|免费游戏请查看|加群|冷月白狐官网/i
def L(p); raw=File.binread(p); stub_classes(raw); Marshal.load(raw); end
def iv(o,k); o && o.instance_variable_get(k); end

files = %w[Items Weapons Armors Skills States]
added = {}
files.each do |f|
  cold = L("#{COLD}/#{f}.rvdata2")
  game = L("#{GAME}/#{f}.rvdata2")
  uniq_idx = []
  cold.each_with_index do |o, i|
    next unless o
    nm = iv(o, :@name).to_s.strip
    next if nm.empty?
    next if game[i]
    uniq_idx << i
  end
  added[f] = uniq_idx
  puts "#{f}: 冷狐独有 #{uniq_idx.size} 个 (原版#{game.size} / 冷狐#{cold.size})"
end

# 构建稀疏数据并做依赖闭包
out = {}
added.each do |f, idxs|
  cold = L("#{COLD}/#{f}.rvdata2")
  arr = Array.new(cold.size)
  idxs.each { |i| arr[i] = Marshal.load(Marshal.dump(cold[i])) }
  # 去广告
  arr.compact.each do |o|
    d = iv(o, :@description)
    next unless d.is_a?(String)
    o.instance_variable_set(:@description, d.split(/\r?\n/).reject { |l| l =~ AD }.join("\r\n"))
  end
  out[f] = arr
end

# 依赖收集
need = { "Skills" => [], "States" => [], "Animations" => [] }
out["Items"].to_a.compact.each do |it|
  (iv(it, :@effects) || []).each do |e|
    case iv(e, :@code)
    when 43 then need["Skills"] << iv(e, :@data_id)
    when 22 then need["States"] << iv(e, :@data_id)
    end
  end
  need["Animations"] << iv(it, :@animation_id)
end
out["Weapons"].to_a.compact.each { |w| need["Animations"] << iv(w, :@animation_id) }
out["Skills"].to_a.compact.each do |s|
  need["Animations"] << iv(s, :@animation_id)
  (iv(s, :@effects) || []).each do |e|
    case iv(e, :@code)
    when 21, 22 then need["States"] << iv(e, :@data_id)
    when 43 then need["Skills"] << iv(e, :@data_id)
    end
  end
end
need.each_value(&:uniq!)
need["Animations"].reject! { |x| x.nil? || x == 0 }

# 补依赖
[["Skills", "Skills"], ["States", "States"], ["Animations", "Animations"]].each do |f, key|
  game = L("#{GAME}/#{f}.rvdata2")
  cold = L("#{COLD}/#{f}.rvdata2")
  have = out[f] || Array.new(cold.size)
  miss = need[key].reject { |i| have[i] || game[i] }
  miss.each { |i| have[i] = Marshal.load(Marshal.dump(cold[i])) if cold[i] }
  out[f] = have
  puts "#{f}: 依赖补充 #{miss.size} 个"
end

out.each do |f, arr|
  next if arr.compact.empty? && (added[f].nil? || added[f].empty?)
  File.binwrite("#{DST}/#{f}.rvdata2", Marshal.dump(arr))
  puts "写入 #{f}.rvdata2: #{arr.compact.size} 个非空"
end
