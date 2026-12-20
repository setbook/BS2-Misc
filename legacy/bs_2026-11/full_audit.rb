require_relative "rgss_stub"
def L(p); raw=File.binread(p); stub_classes(raw); Marshal.load(raw); end
def iv(o, k); o && o.instance_variable_get(k); end

COLD = "/sdcard/Download/DSH-Go/BS冷狐/#{ARGV[0]}/Data"
GAME = "/sdcard/MTool/Games/#{ARGV[1]}/Data"
PORT = ARGV[2]

sets = {}
%w[Items Skills States Weapons Armors].each do |f|
  port = File.exist?("#{PORT}/#{f}.rvdata2") ? L("#{PORT}/#{f}.rvdata2") : []
  sets[f] = { cold: L("#{COLD}/#{f}.rvdata2"), game: L("#{GAME}/#{f}.rvdata2"), port: port }
end
avail = ->(f, id) { sets[f][:game][id] || sets[f][:port][id] }

need_skills = []; need_states = []; need_items = []

# 道具效果引用
(995..999).each do |i|
  it = sets["Items"][:cold][i] or next
  (iv(it, :@effects) || []).each do |e|
    case iv(e, :@code)
    when 43 then need_skills << iv(e, :@data_id)
    when 22 then need_states << iv(e, :@data_id)
    when 44 then nil
    end
  end
end
# 技能效果引用
[996, 997, 998, 999].each do |i|
  sk = sets["Skills"][:cold][i] or next
  (iv(sk, :@effects) || []).each do |e|
    case iv(e, :@code)
    when 21, 22 then need_states << iv(e, :@data_id)
    when 43 then need_skills << iv(e, :@data_id)
    end
  end
  an = iv(sk, :@animation_id)
end
# 状态特征引用
(996..999).each do |i|
  st = sets["States"][:cold][i] or next
  (iv(st, :@features) || []).each do |f|
    case iv(f, :@code)
    when 13, 14 then need_states << iv(f, :@data_id)
    when 31 then nil
    end
  end
end

need_skills.uniq!
need_states.uniq!
miss_s = need_skills.reject { |x| avail.call("Skills", x) }
miss_t = need_states.reject { |x| avail.call("States", x) }
puts "需要的技能: #{need_skills.inspect}"
puts "  缺失: #{miss_s.inspect}"
puts "需要的状态: #{need_states.inspect}"
puts "  缺失: #{miss_t.inspect}"
