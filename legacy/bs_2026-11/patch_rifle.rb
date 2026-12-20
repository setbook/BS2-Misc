require_relative "rgss_stub"
def L(p); raw=File.binread(p); stub_classes(raw); Marshal.load(raw); end
P = "/root/workspace/bs/port/Data"

# 1) 道具 994：改造套件（effect 44 → 公共事件 997）
items = L("#{P}/Items.rvdata2")
tmpl = items.compact.first
kit = Marshal.load(Marshal.dump(tmpl))
kit.instance_variable_set(:@id, 994)
kit.instance_variable_set(:@name, "突击步枪改造套件")
kit.instance_variable_set(:@description, "使用后强化一次突击步枪。")
kit.instance_variable_set(:@icon_index, 122)
kit.instance_variable_set(:@consumable, true)
kit.instance_variable_set(:@occasion, 2)
kit.instance_variable_set(:@scope, 0)
eff = RPG::UsableItem::Effect.new
eff.instance_variable_set(:@code, 44)
eff.instance_variable_set(:@data_id, 997)
eff.instance_variable_set(:@value1, 0.0)
eff.instance_variable_set(:@value2, 0.0)
kit.instance_variable_set(:@effects, [eff])
items[994] = kit
File.binwrite("#{P}/Items.rvdata2", Marshal.dump(items))
puts "道具 994 已加入"

# 2) 公共事件 997：强化脚本
ev = L("#{P}/CommonEvents.rvdata2")
e = ev[999] || ev.compact.first
newev = Marshal.load(Marshal.dump(e))
newev.instance_variable_set(:@id, 997)
newev.instance_variable_set(:@name, "强化突击步枪")
cmd = ->(code, indent, params) { c = RPG::EventCommand.new; c.instance_variable_set(:@code, code); c.instance_variable_set(:@indent, indent); c.instance_variable_set(:@parameters, params); c }
list = [
  cmd.call(101, 0, ["", 0, 0, 2]),
  cmd.call(355, 0, ["a = $game_party.members[0]\nif a && ConaproRifle.rifle_equipped?(a)\n  lv = ConaproRifle.upgrade(a)\n  $game_variables[900] = lv\nelse\n  $game_variables[900] = 0\nend"]),
  cmd.call(121, 0, [1, 1, 0]),  # 占位，保持结构
  cmd.call(0, 0, []),
]
newev.instance_variable_set(:@list, list)
ev[997] = newev
File.binwrite("#{P}/CommonEvents.rvdata2", Marshal.dump(ev))
puts "事件 997 已加入"
