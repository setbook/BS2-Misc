def stub_classes(path)
  data = File.binread(path)
  data.scan(/RPG::[A-Za-z0-9_]+(?:::[A-Za-z0-9_]+)*/).uniq.each do |name|
    mod = Object
    name.split("::").each do |part|
      if mod.const_defined?(part, false)
        mod = mod.const_get(part)
      else
        nxt = name.split("::").last(1)[0]
        mod.const_set(part, Class.new)
        mod = mod.const_get(part)
      end
    end
  end
end

class Color
  attr_accessor :raw
  def self._load(s); o = allocate; o.raw = s; o; end
end
class Tone
  attr_accessor :raw
  def self._load(s); o = allocate; o.raw = s; o; end
end
class Table
  attr_accessor :raw
  def self._load(s); o = allocate; o.raw = s; o; end
end

def load_d(path)
  stub_classes(path)
  Marshal.load(File.binread(path))
end

base = ARGV[0]
%w[Actors Items Armors Weapons Skills Classes Enemies Troops States System CommonEvents].each do |f|
  p = File.join(base, "Data", "#{f}.rvdata2")
  next unless File.exist?(p)
  begin
    o = load_d(p)
    sz = o.respond_to?(:size) ? o.size : "-"
    first = o.is_a?(Array) ? o.compact.first : o
    puts "#{f.ljust(13)} #{o.class.to_s.ljust(20)} 条数=#{sz.to_s.ljust(5)} 元素=#{first.class}"
    puts "    开关=#{o.switches.size} 变量=#{o.variables.size}" if f == "System"
  rescue => e
    puts "#{f.ljust(13)} 失败: #{e.class}: #{e.message[0,50]}"
  end
end
