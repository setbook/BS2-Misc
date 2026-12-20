def stub(p)
  File.binread(p).scan(/RPG::[A-Za-z0-9_]+(?:::[A-Za-z0-9_]+)*/).uniq.each do |n|
    m = Object
    n.split("::").each { |x| m = m.const_defined?(x, false) ? m.const_get(x) : m.const_set(x, Class.new) }
  end
end
class Table; def self._load(s); o=allocate; o.instance_variable_set(:@raw,s); o; end; end
class Color; def self._load(s); allocate; end; end
class Tone; def self._load(s); allocate; end; end

src = File.read("/root/workspace/mod/mod_script.rb")
i = src.index("module ConaproMerge"); j = src.index("def load_data(filename)")
eval(src[i...j])

game = "/sdcard/Download/DSH-Go/BSmod/black souls"
%w[Items Map053].each do |f|
  bp = "#{game}/Data/#{f}.rvdata2"
  mp = ARGV[0] + "/Data/#{f}.rvdata2"
  next puts("#{f}: 模组没有此文件") unless File.exist?(mp)
  stub(bp); stub(mp)
  base = Marshal.load(File.binread(bp))
  mod  = Marshal.load(File.binread(mp))
  mm = ConaproMerge.merge3(base, base, mod, f)
  eq = Marshal.dump(mm) == Marshal.dump(mod)
  puts "#{f}: 合并结果与模组一致? #{eq}  冲突 #{ConaproMerge::CONFLICTS.size}"
  unless eq
    puts "  长度 base=#{base.size} mod=#{mod.size} merged=#{mm.size}"
  end
end

sp = ARGV[0] + "/Data/Scripts.rvdata2"
if File.exist?(sp)
  scripts = Marshal.load(File.binread(sp))
  puts "模组脚本数: #{scripts.size}"
  puts "脚本名: #{scripts.map { |x| x[1] }.first(10).inspect}"
end
