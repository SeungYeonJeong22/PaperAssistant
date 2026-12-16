# 함께 쓰는 소프트웨어

PaperAssistant 자체는 저작권자의 사용권을 따릅니다 (`LICENSE`). 아래는 프로그램에 함께 들어가거나 프로그램이 부르는 것들입니다.
설치된 프로그램 안 `licenses` 폴더에 각 라이선스 원문이 함께 들어갑니다 (빌드가 모음).
Windows: `PaperAssistant\_internal\licenses` · macOS: `PaperAssistant.app/Contents/Resources/licenses`

## 프로그램에 함께 들어가는 것

| 이름 | 라이선스 | 쓰는 곳 |
|---|---|---|
| PDF.js (Mozilla) | Apache-2.0 | PDF 보기 (`pc/web/vendor`, 파일 머리에 고지 포함) |
| pywebview | BSD-3-Clause | 프로그램 창 |
| bottle, proxy_tools | MIT | 창이 쓰는 작은 서버 |
| truststore | MIT | HTTPS 인증서를 운영체제의 목록으로 확인 |
| typing_extensions | PSF-2.0 | pywebview가 씀 |
| Python | PSF License | 실행 환경 |
| PyInstaller (부트로더) | GPL-2.0-or-later + 배포 예외 | 실행 파일 만들기 (예외 조항으로 배포에 제약 없음) |
| Windows만: pythonnet, clr_loader | MIT | 창과 Windows 연결 |
| Windows만: cffi | MIT-0 | clr_loader가 씀 |
| Windows만: pycparser | BSD-3-Clause | cffi가 씀 |
| Windows만: Microsoft Edge WebView2 SDK (pywebview에 포함된 DLL) | Microsoft (BSD-3-Clause 형식) | 화면 표시 |
| macOS만: PyObjC (pyobjc-core, Cocoa, Quartz, WebKit, Security, UniformTypeIdentifiers) | MIT | 창과 macOS 연결 |

## 프로그램이 부르는 것 (함께 들어가지 않음)

| 이름 | 조건 |
|---|---|
| OpenAI 모델 (Sign in with ChatGPT) | 각자의 ChatGPT 플랜과 OpenAI 약관 |
| OpenAlex | 공개 학술 DB (CC0 데이터) |
| Noto Sans KR (Google Fonts) | SIL Open Font License 1.1 |

PaperAssistant는 OpenAI가 만들거나 보증한 프로그램이 아닙니다.
