require_relative "rgss_stub"
def L(p); raw=File.binread(p); stub_classes(raw); Marshal.load(raw); end

SRC = "/sdcard/Download/DSH-Go/BS冷狐/bs1/Data"
GAME = "/sdcard/MTool/Games/black souls/Data"

ev = L("#{SRC}/CommonEvents.rvdata2")
refs = { events: [], items: [], weapons: [], armors: [], states: [], skills: [], maps: [], scripts: [], sw: [], vr: [] }
[998, 999].each do |eid|
  e = ev[eid] or next
  (e.instance_variable_get(:@list) || []).each do |c|
    code = c.instance_variable_get(:@code)
    par = c.instance_variable_get(:@parameters)
    case code
    when 117 then refs[:events] << par[0]
    when 126 then refs[:items] << par[0]
    when 127 then refs[:weapons] << par[0]
    when 128 then refs[:armors] << par[0]
    when 313 then refs[:states] << par[3]
    when 314 then refs[:states] << par[3]
    when 315, 316 then refs[:skills] << par[4] if code == 315
    when 201 then refs[:maps] << par[0]
    when 355 then refs[:scripts] << par[0].to_s[0, 100]
    when 121 then refs[:sw] << [par[0], par[1]]
    when 122 then refs[:vr] << [par[0], par[1]]
    end
  end
end
refs.each { |k, v| v.uniq! }

items = L("#{GAME}/Items.rvdata2"); weapons = L("#{GAME}/Weapons.rvdata2")
armors = L("#{GAME}/Armors.rvdata2"); states = L("#{GAME}/States.rvdata2")
skills = L("#{GAME}/Skills.rvdata2"); ce = L("#{GAME}/CommonEvents.rvdata2")
maps = Dir.glob("#{GAME}/Map*.rvdata2").map { |f| File.basename(f)[/Map(\d+)/, 1].to_i }

check = ->(name, list, arr, idx = :index) do
  missing = list.reject { |i| arr[i] }
  puts "#{name}: 引用 #{list.size} 个, 原版缺失 #{missing.size} → #{missing.first(12).inspect}"
end
check.call("道具", refs[:items], items)
check.call("武器", refs[:weapons], weapons)
check.call("防具", refs[:armors], armors)
check.call("状态", refs[:states], states)
check.call("公共事件", refs[:events], ce)
miss_maps = refs[:maps].reject { |m| maps.include?(m) }
puts "地图: 引用 #{refs[:maps].size} 张, 缺失 #{miss_maps.size} → #{miss_maps.first(10).inspect}"
puts "脚本调用 #{refs[:scripts].size} 处: #{refs[:scripts].first(3).inspect}"
puts "开关段: #{refs[:sw].inspect}"
puts "变量段: #{refs[:vr].inspect}"
