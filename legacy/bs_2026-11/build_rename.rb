require_relative "rgss_stub"
require "fileutils"
GAME = ARGV[0]; COLD = ARGV[1]; DST = ARGV[2]
FileUtils.mkdir_p(DST)
def L(p); raw=File.binread(p); stub_classes(raw); Marshal.load(raw); end
def iv(o,k); o && o.instance_variable_get(k); end

total = 0
%w[Items Weapons Armors].each do |f|
  a = L("#{GAME}/#{f}.rvdata2")
  b = L("#{COLD}/#{f}.rvdata2")
  arr = Array.new(a.size)
  cnt = 0
  [a.size, b.size].min.times do |i|
    next unless a[i] && b[i]
    na = iv(a[i], :@name).to_s
    nb = iv(b[i], :@name).to_s
    next if na == nb || nb.empty?
    obj = Marshal.load(Marshal.dump(a[i]))  # 保留原版数值
    obj.instance_variable_set(:@name, nb)   # 只换名字
    arr[i] = obj
    cnt += 1
  end
  next if cnt == 0
  File.binwrite("#{DST}/#{f}.rvdata2", Marshal.dump(arr))
  puts "#{f}: #{cnt} 个改名"
  total += cnt
end
puts "合计 #{total} 处"
