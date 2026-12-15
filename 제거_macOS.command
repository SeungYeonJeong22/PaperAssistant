#!/bin/bash
# PaperAssistant 제거 (macOS): 이 Mac에서 앱과 데이터를 찾아 보여 주고, 맞는지 · 정말로 지울지 물은 뒤 지운다.
# 버전: arm64 최신 버전, Intel Mac v1.0.41
# 찾는 곳과 지우는 일은 디스크 이미지 안 삭제 도구와 같은 tools/uninstall_mac.sh가 한다:
#   앱: 응용 프로그램 폴더, 바탕화면 · 다운로드 · 문서로 옮긴 것, Spotlight (번들 ID가 이 앱인 것만)
#   데이터: ~/Library/Application Support/PaperAssistant (앱이 쓰는 것과 같은 위치)와 이 앱 이름으로 된 macOS 기록
# 시험용: PA_HOME, PA_APPS (uninstall.sh와 같음)
cd "$(dirname "$0")" || exit 1
U=tools/uninstall_mac.sh

finish() {
	echo
	[ -t 0 ] && read -r -p "엔터를 누르면 창을 닫습니다. " _
	exit "$1"
}
yes_no() {   # $1 질문. y면 0
	read -r -p " $1 [y/N] " a || return 1
	case "$a" in y|Y|yes|예|네) return 0 ;; esac
	return 1
}

echo
echo " PaperAssistant 제거"
L=$(bash "$U" list)
if [ -z "$L" ]; then
	echo " 이 Mac에서 지울 PaperAssistant 앱과 데이터를 찾지 못했습니다."
	finish 0
fi
echo " 이 Mac에서 아래 위치를 찾았습니다. 맞는지 확인해 주세요."
echo " 모두 지우며, 논문 · 기록 · 로그인 정보도 함께 지워지고 되돌릴 수 없습니다."
echo
printf '%s\n' "$L"
echo
yes_no "이 위치가 맞습니까?" || { echo " 지우지 않았습니다."; finish 0; }
yes_no "정말로 삭제하시겠습니까?" || { echo " 지우지 않았습니다."; finish 0; }
if [ "$(bash "$U" running)" = yes ]; then
	yes_no "PaperAssistant가 실행 중입니다. 끝내고 삭제할까요?" || { echo " 지우지 않았습니다."; finish 0; }
	bash "$U" quit
fi
left=$(bash "$U" remove)
if [ -n "$left" ]; then   # 응용 프로그램 폴더 권한 때문에 남은 앱은 관리자 암호로 한 번 더 (암호는 사용자가 넣는다)
	while IFS= read -r p; do
		case "$p" in *.app) echo " 관리자 권한으로 지웁니다: $p"; sudo rm -rf "$p" ;; esac
	done <<< "$left"
	still=""
	while IFS= read -r p; do [ -e "$p" ] && still="$still$p"$'\n'; done <<< "$left"
	if [ -n "$still" ]; then
		echo " 다음은 지우지 못했습니다. Finder에서 휴지통으로 옮겨 주세요."
		printf '%s' "$still"
		finish 1
	fi
fi
echo " PaperAssistant를 삭제했습니다. 이 폴더(받은 저장소)는 그냥 지우면 됩니다."
finish 0
