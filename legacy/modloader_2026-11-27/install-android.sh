#!/system/bin/sh
# 用法: sh install-android.sh "/sdcard/.../black souls"
G="$1"
[ -z "$G" ] && { echo "用法: sh install-android.sh <游戏目录>"; exit 1; }
[ -d "$G" ] || { echo "目录不存在: $G"; exit 1; }
D=$(dirname "$0")
cp "$D/mod_script.rb" "$G/mod_script.rb" || exit 1
if grep -q '"mod_script.rb"' "$G/mkxp.json" 2>/dev/null; then
  echo "preloadScript 里已有，跳过"
else
  cp "$G/mkxp.json" "$G/mkxp.json.bak"
  sed -i 's/"preloadScript":\[/"preloadScript":["mod_script.rb",/' "$G/mkxp.json"
  echo "已插入 preloadScript（备份 mkxp.json.bak）"
fi
echo "安装完成: $G"
