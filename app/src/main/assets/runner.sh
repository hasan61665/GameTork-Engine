set -Eeuo pipefail
umask 077
ROOT=/sdcard/Download/TorkConverter
MODE=$1
JOB=$2
[[ "$JOB" =~ ^[a-f0-9-]{36}$ ]] || exit 2
[[ "$MODE" == install || "$MODE" == web || "$MODE" == apk ]] || exit 2
DIR="$ROOT/$JOB"
[[ -d "$DIR" ]] || exit 2
exec >"$DIR/log.txt" 2>&1
trap 'printf "FAILED\n" > "$DIR/status.txt"' ERR
printf 'RUNNING\n' > "$DIR/status.txt"
if [[ "$MODE" == install ]]; then
 pkg install -y proot-distro
 if ! proot-distro login debian -- true >/dev/null 2>&1; then proot-distro install debian; fi
fi
proot-distro login debian --bind "$DIR:/mnt/torkjob" -- /bin/bash -s -- "$MODE" <<'INNER'
set -Eeuo pipefail
MODE=$1
D=/mnt/torkjob
V=4.5.1
BASE="https://github.com/godotengine/godot-builds/releases/download/$V-stable"
ENGINE=/opt/tork-godot/godot
TEMPLATES="$HOME/.local/share/godot/export_templates/$V.stable"
if [[ "$MODE" == install ]]; then
 apt-get update
 apt-get install -y ca-certificates curl unzip zip python3 libx11-6 libxcursor1 libxinerama1 libxrandr2 libxi6 libgl1 libfontconfig1 libasound2t64 libudev1 libdbus-1-3
 [[ $(uname -m) == aarch64 ]]
 mkdir -p /opt/tork-godot "$TEMPLATES"
 TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
 curl --fail --location --retry 3 -o "$TMP/engine.zip" "$BASE/Godot_v$V-stable_linux.arm64.zip"
 unzip -q "$TMP/engine.zip" -d "$TMP/engine"
 install -m 755 "$TMP/engine/Godot_v$V-stable_linux.arm64" "$ENGINE"
 curl --fail --location --retry 3 -o "$TMP/templates.tpz" "$BASE/Godot_v$V-stable_export_templates.tpz"
 unzip -j -o "$TMP/templates.tpz" 'templates/web*.zip' 'templates/android_debug.apk' 'templates/android_release.apk' 'templates/version.txt' -d "$TEMPLATES"
 "$ENGINE" --headless --version
 exit 0
fi
[[ -x "$ENGINE" ]] || { echo 'Önce motoru indir.'; exit 1; }
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
python3 - "$D/input.zip" "$WORK" <<'PY'
import pathlib,stat,sys,zipfile,shutil
root=pathlib.Path(sys.argv[2]); total=0
with zipfile.ZipFile(sys.argv[1]) as z:
 for i in z.infolist():
  p=pathlib.PurePosixPath(i.filename)
  if p.is_absolute() or '..' in p.parts or '\\' in i.filename or stat.S_ISLNK(i.external_attr >> 16): raise SystemExit('Güvensiz ZIP yolu')
  total+=i.file_size
  if total>8*1024**3: raise SystemExit('8 GB sınırı')
  out=root.joinpath(*p.parts)
  if i.is_dir(): out.mkdir(parents=True,exist_ok=True); continue
  out.parent.mkdir(parents=True,exist_ok=True)
  with z.open(i) as a,out.open('wb') as b: shutil.copyfileobj(a,b)
PY
mapfile -t PROJECTS < <(find "$WORK" -name project.godot -type f -not -path '*/.godot/*')
[[ ${#PROJECTS[@]} == 1 ]] || { echo 'ZIP içinde tek project.godot gerekli.'; exit 1; }
P=$(dirname "${PROJECTS[0]}")
rm -rf "$P/.godot"
if [[ "$MODE" == web ]]; then
 grep -Eq '^renderer/rendering_method="gl_compatibility"' "$P/project.godot" || { echo 'Web için Compatibility renderer gerekli; proje değiştirilmedi.'; exit 1; }
 PLATFORM=Web
else
 PLATFORM=Android
 [[ -n "${ANDROID_HOME:-}" && -d "$ANDROID_HOME/build-tools" ]] || { echo 'ARM64 uyumlu Android SDK/JDK ve ANDROID_HOME gerekli.'; exit 1; }
fi
PRESET=$(python3 - "$P/export_presets.cfg" "$PLATFORM" <<'PY'
import configparser,sys,pathlib
p=pathlib.Path(sys.argv[1]); platform=sys.argv[2]
c=configparser.ConfigParser(interpolation=None,strict=False); c.read(p)
for s in c.sections():
 if s.startswith('preset.') and not s.endswith('.options') and c.get(s,'platform',fallback='').strip('"')==platform:
  print(c.get(s,'name').strip('"')); break
else:
 name='Tork '+platform
 idx=0
 while c.has_section(f'preset.{idx}'): idx+=1
 with p.open('a') as f:
  f.write(f'\n[preset.{idx}]\nname="{name}"\nplatform="{platform}"\nrunnable=false\nexport_filter="all_resources"\ninclude_filter=""\nexclude_filter=""\n\n[preset.{idx}.options]\n')
  if platform=='Web': f.write('variant/thread_support=false\n')
 print(name)
PY
)
mkdir -p "$WORK/output"
"$ENGINE" --headless --path "$P" --import
if [[ "$MODE" == web ]]; then
 "$ENGINE" --headless --path "$P" --export-release "$PRESET" "$WORK/output/index.html"
 test -s "$WORK/output/index.html"; test -s "$WORK/output/index.wasm"; test -s "$WORK/output/index.pck"
 (cd "$WORK/output" && zip -q -r "$D/result.zip" .)
else
 "$ENGINE" --headless --path "$P" --export-debug "$PRESET" "$WORK/output/game.apk"
 test -s "$WORK/output/game.apk"; cp "$WORK/output/game.apk" "$D/result.apk"
fi
INNER
printf 'DONE\n' > "$DIR/status.txt"
