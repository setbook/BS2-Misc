def stub(p)
  File.binread(p).scan(/RPG::[A-Za-z0-9_]+(?:::[A-Za-z0-9_]+)*/).uniq.each do |n|
    m = Object
    n.split("::").each { |x| m = m.const_defined?(x, false) ? m.const_get(x) : m.const_set(x, Class.new) }
  end
end
class Table; def self._load(s); allocate; end; end
class Color; def self._load(s); allocate; end; end
class Tone; def self._load(s); allocate; end; end
def load_items(p); stub(p); Marshal.load(File.binread(p)); end

orig = load_items(ARGV[0]); mod = load_items(ARGV[1])
on = {}; orig.each_with_index { |it,i| next unless it; on[it.instance_variable_get(:@name).to_s] = i }
mn = []
mod.each_with_index do |it,i|
  next unless it
  n = it.instance_variable_get(:@name).to_s
  next if n.empty?
  mn << [i, n, it.instance_variable_get(:@description).to_s.gsub(/\n/," ")]
end
puts "原版有名道具 #{on.size} / 冷狐有名道具 #{mn.size}"
only = mn.reject { |(i,n,d)| on.key?(n) }
puts "冷狐独有 #{only.size} 个:"
only.first(40).each { |(i,n,d)| puts "  [#{i}] #{n} | #{d[0,40]}" }
