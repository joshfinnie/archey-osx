#!/bin/bash

# End-to-end tests: run bin/archey with the system commands replaced by stubs.

archey="$(cd "$(dirname "$0")/.." && pwd)/bin/archey"
sandbox=$(mktemp -d)
trap '/bin/rm -rf "$sandbox"' EXIT
failures=0

stub() {
  printf '#!/bin/bash\n%s\n' "$2" > "$sandbox/bin/$1"
  chmod +x "$sandbox/bin/$1"
}

set_macos_version() {
  stub sw_vers "case \$1 in -productName) echo macOS ;; *) echo $1 ;; esac"
}

set_uptime() {
  stub sysctl "case \$2 in
    kern.boottime) echo \"{ sec = \$(( \$(date +%s) - $1 )), usec = 0 } Thu Jan  1 00:00:00 2026\" ;;
    hw.memsize) echo 17179869184 ;;
    machdep.cpu.brand_string) echo 'Intel(R) Core(TM) i5-3210M CPU @ 2.50GHz' ;;
  esac"
}

reset_stubs() {
  /bin/rm -rf "${sandbox:?}/bin" "${sandbox:?}/home"
  mkdir -p "$sandbox/bin" "$sandbox/home"
  set_macos_version 26.1
  set_uptime 277200
  stub whoami 'echo tester'
  stub hostname 'echo mylocalhost.local'
  stub uname 'echo Darwin 25.1.0 arm64'
  stub df 'echo header; echo "/dev/disk3s1s1 1000 10 250 4% 1 1 1% /"'
  stub pmset 'echo " -InternalBattery-0 (id=1234)	56%; discharging; 1:22 remaining present: true"'
  stub route 'echo "  interface: en0"'
  stub ifconfig 'echo "	inet 192.168.1.7 netmask 0xffffff00"'
  # shellcheck disable=SC2016
  stub dig 'echo "$@" >> "$HOME/dig.log"
    case "$*" in *AAAA*) echo 2001:db8::1 ;; *) echo 203.0.113.9 ;; esac'
}

run() {
  output=$(env -i PATH="$sandbox/bin:/usr/bin:/bin:/usr/sbin:/sbin" HOME="$sandbox/home" \
    SHELL=/bin/zsh TERM=xterm-256color TERM_PROGRAM=Apple_Terminal \
    /bin/bash "$archey" "$@" 2>&1)
  status=$?
}

report() {
  if [[ "$1" = t ]]; then
    echo "ok - $2"
  else
    echo "not ok - $2"
    echo "$output"
    failures=$(( failures + 1 ))
  fi
}

contains() {
  if [[ "$output" == *"$1"* ]]; then report t "$2"; else report f "$2"; fi
}

lacks() {
  if [[ "$output" != *"$1"* ]]; then report t "$2"; else report f "$2"; fi
}

equals() {
  if [[ "$1" = "$2" ]]; then report t "$3"; else report f "$3 (got '$1', want '$2')"; fi
}

reset_stubs
run --offline
equals "$status" 0 "exits successfully"
contains "User: tester" "shows the user"
contains "Hostname: mylocalhost"$'\n' "strips only the .local suffix"
contains "Version: macOS 26.1 Tahoe" "shows the version and release name"
contains "Kernel: Darwin 25.1.0 arm64" "shows the kernel"
contains "Uptime: 3 days, 5 hours" "shows the uptime"
contains "Terminal: xterm-256color Apple Terminal" "shows the terminal"
contains "CPU: Intel Core i5-3210M CPU @ 2.50GHz" "strips trademark symbols"
contains "Memory: 16 GB" "shows the memory"
contains "Disk Used: 75%" "counts the whole APFS container"
contains "Battery: 56%" "shows the battery"
lacks "Public" "offline hides public addresses"
lacks $'\033' "has no escape codes without --color"
if [[ ! -e "$sandbox/home/dig.log" ]]; then report t "offline makes no lookup"; else report f "offline makes no lookup"; fi

for release in "10.10.1:Yosemite" "10.1.5:Puma" "11.6:Big Sur" "15.7:Sequoia" "27.0:Golden Gate"; do
  set_macos_version "${release%%:*}"
  run --offline
  contains "macOS ${release%%:*} ${release#*:}"$'\n' "names macOS ${release%%:*}"
done
set_macos_version 99.1
run --offline
contains "Version: macOS 99.1"$'\n' "handles an unknown release"

for uptime in "60:1 min" "7500:2 hours, 5 mins" "90000:1 day, 1 hour"; do
  set_uptime "${uptime%%:*}"
  run --offline
  contains "Uptime: ${uptime#*:}"$'\n' "formats an uptime of ${uptime%%:*} seconds"
done

reset_stubs
stub pmset 'echo "Now drawing from '\''AC Power'\''"'
run --offline
lacks "Battery" "hides the battery on desktops"
contains "Terminal:" "shows the terminal on desktops"

reset_stubs
run --localip
contains "Public IPv4: 203.0.113.9" "shows the public IPv4 address"
contains "Public IPv6: 2001:db8::1" "shows the public IPv6 address"
contains "Local IPv4: 192.168.1.7" "shows the local address"
contains "User: tester" "keeps every field when there are more fields than logo rows"
run
equals "$(wc -l < "$sandbox/home/dig.log" | tr -d ' ')" 2 "caches public addresses"

reset_stubs
stub dig 'echo ";; connection timed out; no servers could be reached"; exit 9'
run
lacks "Public" "hides public addresses when the lookup fails"
if [[ ! -e "$sandbox/home/.cache/archey/ipv4" ]]; then report t "does not cache failures"; else report f "does not cache failures"; fi

stub route 'exit 1'
run --offline --localip
lacks "Local IPv4" "hides the local address without a default route"

run --offline --color
contains $'\033' "--color emits escape codes"

run --offline --bogus
equals "$status" 1 "rejects unknown arguments"
contains "Unknown argument: --bogus" "names the unknown argument"

run --help
equals "$status" 0 "--help exits successfully"
contains "Usage: archey [options]" "--help shows usage"

echo
if (( failures > 0 )); then
  echo "${failures} failed"
  exit 1
fi
echo "All tests passed"
