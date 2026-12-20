require "zlib"
def stub_classes(raw)
  raw = raw.b
  raw.scan(/RPG::[A-Za-z0-9_]+(?:::[A-Za-z0-9_]+)*/).uniq.each do |n|
    m = Object
    n.split("::").each { |x| m = m.const_defined?(x, false) ? m.const_get(x) : m.const_set(x, Class.new) }
  end
end

class Color
  attr_accessor :red, :green, :blue, :alpha
  def self._load(s)
    o = allocate
    r, g, b, a = s.unpack("d4")
    o.instance_variable_set(:@red, r); o.instance_variable_set(:@green, g)
    o.instance_variable_set(:@blue, b); o.instance_variable_set(:@alpha, a)
    o
  end
  def _dump(_level = -1)
    [@red || 0.0, @green || 0.0, @blue || 0.0, @alpha || 0.0].pack("d4")
  end
  def initialize; @red = @green = @blue = 0.0; @alpha = 255.0; end
end

class Tone
  attr_accessor :red, :green, :blue, :gray
  def self._load(s)
    o = allocate
    r, g, b, gr = s.unpack("d4")
    o.instance_variable_set(:@red, r); o.instance_variable_set(:@green, g)
    o.instance_variable_set(:@blue, b); o.instance_variable_set(:@gray, gr)
    o
  end
  def _dump(_level = -1)
    [@red || 0.0, @green || 0.0, @blue || 0.0, @gray || 0.0].pack("d4")
  end
  def initialize; @red = @green = @blue = @gray = 0.0; end
end

class Table
  attr_reader :xsize, :ysize, :zsize, :dim
  def self._load(s)
    o = allocate
    x, y, z, d = s[0, 16].unpack("l<4")
    o.instance_variable_set(:@xsize, x); o.instance_variable_set(:@ysize, y)
    o.instance_variable_set(:@zsize, z); o.instance_variable_set(:@dim, d)
    o.instance_variable_set(:@data, s[16..-1].to_s.unpack("s<*"))
    o
  end
  def _dump(_level = -1)
    [@xsize, @ysize, @zsize, @dim].pack("l<4") + (@data || []).pack("s<*")
  end
  def default; 0; end
end
