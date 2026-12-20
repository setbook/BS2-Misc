# 桩类：让真实 rvdata2 能加载
def stub_classes(path)
  File.binread(path).scan(/RPG::[A-Za-z0-9_]+(?:::[A-Za-z0-9_]+)*/).uniq.each do |name|
    mod = Object
    name.split("::").each do |part|
      mod = mod.const_defined?(part, false) ? mod.const_get(part) : mod.const_set(part, Class.new)
    end
  end
end
class Table
  def xsize; @x; end
  def ysize; @y; end
  def zsize; @z; end
  def initialize(x=1,y=1,z=1); @x,@y,@z=x,y,z; @data=Array.new(x*y*z,0); end
  def [](x,y=0,z=0); @data[x + y*@x + z*@x*@y]; end
  def []=(x,y=0,z=0,v); @data[x + y*@x + z*@x*@y]=v; end
end
class Color; attr_accessor :red,:green,:blue,:alpha
  def initialize; @red=@green=@blue=0.0; @alpha=255.0; end; end
class Tone; attr_accessor :red,:green,:blue,:gray
  def initialize; @red=@green=@blue=@gray=0.0; end; end

src = File.read("/root/workspace/mod/mod_script.rb")
i = src.index("module ConaproMerge"); j = src.index("def load_data(filename)")
eval(src[i...j])

path = "/sdcard/Download/DSH-Go/BSmod/black souls 2/Data/Actors.rvdata2"
stub_classes(path)
base = Marshal.load(File.binread(path))
puts "原版角色数: #{base.size}"

A = Marshal.load(Marshal.dump(base))
B = Marshal.load(Marshal.dump(base))
A[3].instance_variable_set(:@atk, 999)
B[7].instance_variable_set(:@atk, 777)
puts "A改角色3, B改角色7"

sw_base = Table.new(500,1,1); swA = Table.new(500,1,1); swB = Table.new(500,1,1)
swA[5,0,0] = 1
swB[9,0,0] = 1

m1 = ConaproMerge.merge3(base, A, B, "Actors")
m2 = ConaproMerge.merge3(sw_base, swA, swB, "Switches")

ok1 = m1[3].instance_variable_get(:@atk) == 999
ok2 = m1[7].instance_variable_get(:@atk) == 777
ok3 = m2[5,0,0] == 1 && m2[9,0,0] == 1
puts "角色3合并: #{m1[3].instance_variable_get(:@atk)} #{ok1 ? 'PASS' : 'FAIL'}"
puts "角色7合并: #{m1[7].instance_variable_get(:@atk)} #{ok2 ? 'PASS' : 'FAIL'}"
puts "开关5/9: #{m2[5,0,0]}/#{m2[9,0,0]} #{ok3 ? 'PASS' : 'FAIL'}"
puts "冲突记录数: #{ConaproMerge::CONFLICTS.size}"
