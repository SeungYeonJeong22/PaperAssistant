@echo off
chcp 65001 >nul
setlocal EnableExtensions
cd /d "%~dp0"
title PaperAssistant 제거
rem PaperAssistant 제거 (Windows): 설치된 프로그램 폴더를 찾아 "이 위치가 맞습니까?"를 묻고, 그 폴더의 Uninstall.exe를 연다.
rem 버전: 최신 버전
rem 찾는 순서: 이 폴더 아래 PaperAssistant(기본 설치 위치) → 바탕화면 → 다운로드 · 문서 · 사용자 폴더 → 이 폴더의 위.
rem 프로그램 폴더 = Uninstall.exe와 _internal이 있고, paths.json의 프로그램 ID가 app.paperassistant인 곳 (tools\find_windows.ps1).
rem Uninstall.exe가 지울 곳(실행 파일 · _internal이 든 폴더 · 데이터 위치 · 옮긴 실행 파일 · 바로 가기)을 보여 주고
rem 동의해야 지운다. 이 스크립트 자신은 아무것도 지우지 않는다. 시험용: PA_SCAN_ROOTS (찾을 폴더, ;로 구분)

set "H=%~dp0PaperAssistant"
if not exist "%H%\Uninstall.exe" goto search
if not exist "%H%\_internal" goto search
call :confirm "%H%"
if not errorlevel 1 goto run

:search
echo.
echo  바탕화면부터 설치된 PaperAssistant를 찾는 중...
for /f "usebackq delims=" %%d in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\find_windows.ps1"`) do (
  if /i not "%%d"=="%~dp0PaperAssistant" (
    call :confirm "%%d"
    if not errorlevel 1 (
      set "H=%%d"
      goto run
    )
  )
)

:pick
echo.
echo  설치한 폴더를 직접 고르세요 (Uninstall.exe와 _internal이 있는 폴더).
set "H="
for /f "usebackq delims=" %%d in (`powershell -NoProfile -STA -Command "[Console]::OutputEncoding = [Text.Encoding]::UTF8; Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'PaperAssistant를 설치한 폴더'; if ($f.ShowDialog() -eq 'OK') { $f.SelectedPath }"`) do set "H=%%d"
if not defined H goto none
if exist "%H%\PaperAssistant\Uninstall.exe" set "H=%H%\PaperAssistant"
if not exist "%H%\Uninstall.exe" goto notours
if exist "%H%\_internal" goto run
:notours
echo  고른 폴더에 설치된 PaperAssistant가 없습니다: %H%
goto none

:run
echo.
echo  제거 창을 엽니다: %H%
echo  지울 곳이 맞는지 확인하고 "삭제"를 누르세요. 이 폴더(받은 저장소)는 그 뒤 그냥 지우면 됩니다.
start "" "%H%\Uninstall.exe"
exit /b 0

:none
echo.
pause
exit /b 1

:confirm
echo.
echo  설치된 PaperAssistant를 찾았습니다: %~1
echo  이 위치가 맞습니까?
choice /c YN /n /m "  [Y/N] "
if errorlevel 2 exit /b 1
exit /b 0
