#!/bin/bash
# PaperAssistant 설치 (macOS): GitHub 릴리스의 최신 .dmg(Apple 실리콘 arm64)를 받아 앱을 응용 프로그램 폴더에 넣는다.
# Intel 맥만 Intel용 마지막 판(v1.0.41)을 받는다.
# 브라우저가 아니라 curl로 받은 파일에는 격리 표시(quarantine)가 붙지 않아 "확인되지 않은 개발자" 경고가 뜨지 않는다.
# 받은 .dmg는 앱을 넣은 뒤 지운다. 시험용: PA_APPS (앱을 넣을 폴더, 기본 /Applications)
cd "$(dirname "$0")" || exit 1
U=tools/uninstall_mac.sh
BID=app.paperassistant
BASE=https://github.com/SeungYeonJeong22/PaperAssistant/releases/latest/download

finish() {   # 터미널 창에서 더블클릭했으면 엔터를 기다린다 (결과를 읽을 수 있게)
	echo
	[ -t 0 ] && read -r -p "엔터를 누르면 창을 닫습니다. " _
	exit "$1"
}
fail() {
	echo
	echo " 설치를 마치지 못했습니다. $1"
	echo " 인터넷 연결을 확인하고 다시 더블클릭하세요."
	echo " 계속 안 되면 https://github.com/SeungYeonJeong22/PaperAssistant/releases/latest 에서 받을 수 있습니다."
	finish 1
}

echo
echo " PaperAssistant 설치"
echo " GitHub 릴리스의 최신 앱을 받아 응용 프로그램 폴더에 넣습니다."
echo

# Apple 실리콘(M1 이후)인지: Rosetta로 열린 터미널에서도 맞게 (uname은 Rosetta에서 x86_64를 말한다)
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ]; then ARCH=arm64; else ARCH=x86_64; fi
if [ "$ARCH" = x86_64 ]; then   # Intel 맥용은 v1.0.41이 마지막 판 (그 뒤 릴리스에는 Apple 실리콘용만 있다)
	BASE=https://github.com/SeungYeonJeong22/PaperAssistant/releases/download/v1.0.41
	echo " Intel 맥: Intel용 마지막 판(v1.0.41)을 설치합니다."
	echo
fi
DMG="PaperAssistant-mac-$ARCH.dmg"
TMP=$(mktemp -d) || fail "임시 폴더를 만들지 못했습니다."
MNT="$TMP/mnt"
cleanup() { hdiutil detach "$MNT" -quiet >/dev/null 2>&1; rm -rf "$TMP"; }
trap cleanup EXIT

echo " [1/2] 받기 ($DMG)"
curl -fL --retry 3 --progress-bar -o "$TMP/$DMG" "$BASE/$DMG" || fail "앱을 받지 못했습니다."
mkdir -p "$MNT"
hdiutil attach "$TMP/$DMG" -nobrowse -readonly -noautoopen -mountpoint "$MNT" -quiet || fail "받은 파일을 열지 못했습니다."
APP="$MNT/PaperAssistant.app"
[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Contents/Info.plist" 2>/dev/null)" = "$BID" ] || fail "받은 파일에 PaperAssistant 앱이 없습니다."

# 응용 프로그램 폴더에 넣기 (실행 중이면 끝내고, 예전 앱은 이 앱일 때만 바꾼다)
echo " [2/2] 응용 프로그램 폴더에 넣기"
if [ "$(bash "$U" running)" = yes ]; then
	read -r -p " PaperAssistant가 실행 중입니다. 끝내고 설치할까요? [y/N] " a
	case "$a" in y|Y|yes|예|네) bash "$U" quit ;; *) finish 1 ;; esac
fi
put() {   # $1 폴더에 앱을 넣는다
	t="$1/PaperAssistant.app"
	if [ -e "$t" ]; then
		id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$t/Contents/Info.plist" 2>/dev/null || true)
		[ "$id" = "$BID" ] || { echo " $t 은(는) 다른 앱이라 바꾸지 않습니다." >&2; return 1; }
		rm -rf "$t" 2>/dev/null || return 1
	fi
	mkdir -p "$1" 2>/dev/null && ditto "$APP" "$t" 2>/dev/null && echo "$t"
}
DEST="${PA_APPS:-/Applications}"
DEST="${DEST%%:*}"
T=$(put "$DEST") || T=$(put "$HOME/Applications") || fail "응용 프로그램 폴더에 넣지 못했습니다."

# 다른 응용 프로그램 폴더에 예전 앱이 남아 있으면 알린다 (그쪽을 열면 예전 버전이 뜬다. 이 앱일 때만)
OLD=""
for d in "$DEST" "$HOME/Applications"; do
	o="$d/PaperAssistant.app"
	if [ "$o" != "$T" ] && [ -d "$o" ] && [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$o/Contents/Info.plist" 2>/dev/null)" = "$BID" ]; then OLD="$o"; fi
done

echo
echo " 설치했습니다: $T"
if [ -n "$OLD" ]; then
	echo " 예전 앱이 다른 곳에도 남아 있습니다: $OLD"
	echo " 그쪽을 열면 예전 버전이 뜹니다. Finder에서 휴지통으로 옮겨 주세요."
fi
echo " 응용 프로그램 폴더(또는 Launchpad)에서 PaperAssistant를 여세요."
echo " 지울 때는 이 폴더의 제거_macOS.command를 더블클릭합니다."
finish 0
