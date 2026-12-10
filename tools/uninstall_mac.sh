#!/bin/bash
# PaperAssistant 삭제 도구의 본체 (macOS). 디스크 이미지 안 "Uninstall PaperAssistant.app"의 창이 부른다.
#   list     지울 것을 한 줄에 하나 ("• 이름: 위치 (크기)"). 없으면 빈 출력
#   running  PaperAssistant가 실행 중이면 yes, 아니면 no
#   quit     실행 중인 PaperAssistant를 끝낸다
#   remove   지운다. 지우지 못한 위치를 한 줄에 하나 (모두 지웠으면 빈 출력)
# 지우는 곳: 이 앱(번들 ID가 app.paperassistant인 것만)과 이 앱 이름으로 된 폴더 · 파일뿐. 다른 것은 건드리지 않는다
# 시험용: PA_HOME(기본 $HOME), PA_APPS(기본 /Applications:~/Applications, ':'로 구분)
set -u
BID=app.paperassistant
H="${PA_HOME:-$HOME}"
APPS="${PA_APPS:-/Applications:$H/Applications}"
[ -n "$H" ] || exit 2
L="$H/Library"

candidates() {   # 응용 프로그램 폴더, 그리고 (시험이 아니면) 다른 곳으로 옮긴 앱: 바탕화면 · 다운로드 · 문서, Spotlight
	printf '%s\n' "$APPS" | tr ':' '\n' | while IFS= read -r d; do [ -n "$d" ] && printf '%s\n' "$d/PaperAssistant.app"; done
	[ -n "${PA_APPS:-}" ] && return 0
	find "$H/Desktop" "$H/Downloads" "$H/Documents" -maxdepth 4 -type d -name '*.app' -prune 2>/dev/null
	mdfind "kMDItemCFBundleIdentifier == '$BID'" 2>/dev/null
}

apps() {   # PaperAssistant.app 가운데 번들 ID가 맞는 것만 (디스크 이미지 · 휴지통 · 소스 빌드 폴더는 빼고)
	candidates | awk '!seen[$0]++' | while IFS= read -r a; do
		case "$a" in /Volumes/*|"$H"/.Trash/*|*/build/dist/*|*/build/work*) continue ;; esac
		[ -d "$a" ] || continue
		id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$a/Contents/Info.plist" 2>/dev/null || true)
		[ "$id" = "$BID" ] && printf '%s\n' "$a"
	done
}

items() {   # 이름<TAB>위치 (있는 것만)
	apps | while IFS= read -r a; do printf '앱\t%s\n' "$a"; done
	for x in "논문 · 기록 · 로그인 정보|$L/Application Support/PaperAssistant" \
		"화면 저장소|$L/WebKit/$BID" \
		"캐시|$L/Caches/$BID" \
		"macOS가 만든 기록|$L/HTTPStorages/$BID" \
		"macOS가 만든 기록|$L/HTTPStorages/$BID.binarycookies" \
		"macOS가 만든 기록|$L/Saved Application State/$BID.savedState" \
		"macOS가 만든 기록|$L/Preferences/$BID.plist"; do
		p="${x#*|}"
		[ -e "$p" ] && printf '%s\t%s\n' "${x%%|*}" "$p"
	done
}

size() {
	du -sk "$1" 2>/dev/null | awk '{k=$1; if (k >= 1048576) printf "%.1f GB", k/1048576; else if (k >= 1024) printf "%.0f MB", k/1024; else printf "%d KB", k}'
}

case "${1:-}" in
list)
	items | while IFS="$(printf '\t')" read -r n p; do
		case "$p" in "$H"/*) d="~${p#"$H"}" ;; *) d="$p" ;; esac
		printf '• %s: %s (%s)\n' "$n" "$d" "$(size "$p")"
	done
	;;
running)
	if pgrep -x PaperAssistant >/dev/null 2>&1; then echo yes; else echo no; fi
	;;
quit)
	pkill -TERM -x PaperAssistant 2>/dev/null
	for _ in 1 2 3 4 5 6 7 8 9 10; do pgrep -x PaperAssistant >/dev/null 2>&1 || exit 0; sleep 0.5; done
	pkill -KILL -x PaperAssistant 2>/dev/null
	sleep 1
	;;
remove)
	items | while IFS="$(printf '\t')" read -r n p; do
		rm -rf "$p" 2>/dev/null
		[ -e "$p" ] && printf '%s\n' "$p"
	done
	;;
*)
	echo "usage: $0 list|running|quit|remove" >&2
	exit 2
	;;
esac
exit 0
