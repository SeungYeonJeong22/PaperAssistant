@echo off
chcp 65001 >nul
setlocal EnableExtensions
cd /d "%~dp0"
title PaperAssistant 설치
rem PaperAssistant 설치 (Windows): GitHub 릴리스의 최신 설치 파일을 이 폴더로 받아 설치 창을 연다.
rem 버전: 최신 버전
rem 브라우저가 아니라 curl로 받은 파일에는 "인터넷에서 받음" 표시가 붙지 않아 "알 수 없는 게시자" 경고가 뜨지 않는다.
rem 받는 것은 이 폴더의 PaperAssistant_Setup.exe 하나뿐. 기본 설치 위치는 이 폴더 아래 PaperAssistant.
rem 시험용: PA_DOWNLOAD_ONLY=1 이면 받기만 하고 설치 창은 열지 않는다.

set "URL=https://github.com/SeungYeonJeong22/PaperAssistant/releases/latest/download/PaperAssistant_Setup.exe"
set "OUT=%~dp0PaperAssistant_Setup.exe"

echo.
echo  PaperAssistant 설치
echo  GitHub 릴리스의 최신 설치 파일을 받아 설치 창을 엽니다.
echo.
echo  [1/2] 설치 파일 받기
if exist "%OUT%" del /f /q "%OUT%" >nul 2>&1
if exist "%OUT%" goto busy
curl.exe -fL --retry 3 --progress-bar -o "%OUT%" "%URL%"
if errorlevel 1 goto faildl
if not exist "%OUT%" goto faildl
if defined PA_DOWNLOAD_ONLY goto downloaded

echo  [2/2] 설치 창 열기
echo.
echo  프로그램 위치와 데이터 위치를 확인하고 "설치"를 누르세요.
echo  지울 때는 이 폴더의 제거_Windows.cmd를 더블클릭합니다.
start "" "%OUT%" --dir "%~dp0PaperAssistant"
echo.
pause
exit /b 0

:downloaded
echo  받았습니다: %OUT%
exit /b 0

:busy
echo.
echo  설치 창이 이미 열려 있습니다. 그 창을 닫은 뒤 다시 더블클릭하세요.
echo.
pause
exit /b 1

:faildl
echo.
echo  설치 파일을 받지 못했습니다. 인터넷 연결을 확인하고 다시 더블클릭하세요.
echo  계속 안 되면 https://github.com/SeungYeonJeong22/PaperAssistant/releases/latest 에서 받을 수 있습니다.
echo.
pause
exit /b 1
