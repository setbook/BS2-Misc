require_relative "rgss_stub"
require "fileutils"
G = "/sdcard/MTool/Games/black souls/Data"
DST = "/root/workspace/bs/rifle/Data"
FileUtils.mkdir_p(DST)
def L(p); raw=File.binread(p); stub_classes(raw); Marshal.load(raw); end

# --- 武器：复制一把铳做模板 ---
wp = L("#{G}/Weapons.rvdata2")
tmpl = wp.compact.find { |w| w.instance_variable_get(:@wtype_id) == 10 && w.instance_variable_get(:@id) > 1 }
puts "模板武器: #{tmpl.instance_variable_get(:@name)} id=#{tmpl.instance_variable_get(:@id)}"
gun = Marshal.load(Marshal.dump(tmpl))
gun.instance_variable_set(:@id, 500)
gun.instance_variable_set(:@name, "突击步枪")
gun.instance_variable_set(:@description, "一把来自异界的自动步枪。一次射击倾泻十发子弹。")
gun.instance_variable_set(:@wtype_id, 10)
gun.instance_variable_set(:@params, [0, 0, 120, 0, 0, 0, 0, 0])
gun.instance_variable_set(:@note, "<攻撃ID変更:996>")
gun.instance_variable_set(:@price, 0)
new_w = Array.new(1000)
new_w[500] = gun
File.binwrite("#{DST}/Weapons.rvdata2", Marshal.dump(new_w))
puts "武器已写入"

# --- 技能：10 连击攻击 ---
sk = L("#{G}/Skills.rvdata2")
base = sk[1] # 通常攻撃
puts "模板技能: #{base.instance_variable_get(:@name)} repeats=#{base.instance_variable_get(:@repeats)}"
atk = Marshal.load(Marshal.dump(base))
atk.instance_variable_set(:@id, 996)
atk.instance_variable_set(:@name, "突击步枪·扫射")
atk.instance_variable_set(:@description, "倾泻十发子弹。")
atk.instance_variable_set(:@repeats, 10)
atk.instance_variable_set(:@hit_type, 1)
atk.instance_variable_set(:@scope, 1)
atk.instance_variable_set(:@occasion, 1)
atk.instance_variable_set(:@damage, base.instance_variable_get(:@damage))
atk.instance_variable_get(:@damage).instance_variable_set(:@formula, "a.atk * 2.0 * ConaproRifle.mult(a) - b.def")
new_s = Array.new(1000)
new_s[996] = atk
File.binwrite("#{DST}/Skills.rvdata2", Marshal.dump(new_s))
puts "技能已写入 repeats=#{atk.instance_variable_get(:@repeats)}"
