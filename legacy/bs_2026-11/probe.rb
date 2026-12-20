def stub(p)
  File.binread(p).scan(/RPG::[A-Za-z0-9_]+(?:::[A-Za-z0-9_]+)*/).uniq.each do |n|
    m = Object
    n.split("::").each { |x| m = m.const_defined?(x, false) ? m.const_get(x) : m.const_set(x, Class.new) }
  end
end
class Table
  attr_reader :xsize
  def self._load(s)
    o = allocate
    o.instance_variable_set(:@x, s[0,4].unpack1("l<"))
    o
  end
  def [](i); nil; end
end
class Color; def self._load(s); allocate; end; end
class Tone; def self._load(s); allocate; end; end
def L(p); stub(p); Marshal.load(File.binread(p)); end

o = ARGV[0]; m = ARGV[1]
so = L("#{o}/Data/System.rvdata2"); sm = L("#{m}/Data/System.rvdata2")
puts "开关名对比:"
[313, 477, 478, 503].each do |i|
  a = so.switches[i] rescue nil
  b = sm.switches[i] rescue nil
  puts "  #{i}: 原版=#{a.inspect}  冷狐=#{b.inspect}"
end
sk_o = L("#{o}/Data/Skills.rvdata2"); sk_m = L("#{m}/Data/Skills.rvdata2")
puts "技能数 原版 #{sk_o.size} / 冷狐 #{sk_m.size}"
[996, 997].each do |i|
  a = sk_o[i]; b = sk_m[i]
  puts "  技能#{i}: 原版=#{a && a.instance_variable_get(:@name).inspect} 冷狐=#{b && b.instance_variable_get(:@name).inspect}"
end
