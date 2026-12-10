---
name: school-booster-fix
description: '학교 업무 부스터'(에듀파인 맞춤법·기안문 도우미)가 Chrome·Edge 확장 화면에서 "연결 안됨"으로 뜰 때 고친다. "부스터 연결 안 돼", "업무 부스터 연결 안됨", "부스터 확장이 프로그램을 못 찾아" 같은 요청에 사용.
---

# 학교 업무 부스터 "연결 안됨" 고치기

## 증상
- PC에 '학교 업무 부스터'가 설치되어 있고 실행 중인데, 브라우저(K-에듀파인 탭)의 부스터 확장은 "연결 안됨"으로 나온다.

## 원인 (한 줄)
부스터는 Microsoft Store(MSIX) 앱이라서 브라우저 연결 정보(네이티브 메시징 호스트 `kr.edufine.booster.desktop`)를
**앱 전용 가상 공간**에만 기록한다. 그래서 Chrome·Edge가 그 정보를 찾지 못한다.
- 앱이 쓴 파일: `%LOCALAPPDATA%\Packages\055EAB5B.2038188C544B_7p8780gqh9e2j\LocalCache\Local\EdufineBooster\desktop\kr.edufine.booster.desktop.json`
- 브라우저가 찾는 곳: `HKCU\Software\Google\Chrome\NativeMessagingHosts\kr.edufine.booster.desktop` (Edge는 `...\Microsoft\Edge\...`) → 비어 있음

## 해결
이 폴더의 `fix-booster.ps1` 실행. 스크립트가 하는 일:
1. 부스터 패키지와 실행 파일(`%LOCALAPPDATA%\Microsoft\WindowsApps\edufinebooster.exe`)이 있는지 확인한다.
2. 앱이 쓴 연결 정보 파일을 `%USERPROFILE%\EdufineBooster\`로 복사한다(실제 폴더, AppData 밖).
3. Chrome·Edge 레지스트리(HKCU)에 그 파일 위치를 등록한다.
여러 번 실행해도 안전하다. 관리자 권한은 필요 없다.

사람이 직접 할 때는 README.md 참고. 실행 명령:
`powershell -NoProfile -ExecutionPolicy Bypass -File "<경로>\fix-booster.ps1" [-CheckOnly]`

### AI(Claude 등)가 할 때 — 반드시 지킬 것
- **Claude 데스크톱 앱 자체도 MSIX 앱이다.** 그 안의 셸이나 파일 쓰기 도구로 AppData·HKCU에 쓰면 **Claude 전용 가상 공간에 들어가서 효과가 없다**(같은 원인을 되풀이하게 된다).
  → 스크립트는 반드시 **사용자 실제 터미널**에서 돌린다: `run_in_terminal`(Terminal 패널), 또는 사용자에게 위 명령을 붙여 넣어 달라고 한다.
- 스크립트 파일 자체는 AppData 밖(예: `%USERPROFILE%\.claude\skills\...`)에 두어야 실제 위치에 남는다.
- 순서:
  1. `-CheckOnly`로 먼저 상태 확인(실제 터미널에서) → `[MISSING]`이면 원인 확정.
  2. 옵션 없이 실행해 등록.
  3. 사용자에게 에듀파인 탭 새로고침 후 "연결됨" 여부를 물어 확인한다. 브라우저 확장 화면은 AI가 직접 확인하지 못할 수 있으니 결과를 꼭 사용자에게 받는다.
- `[FAIL] package is not installed` → 부스터 설치부터 안내. `[FAIL] Host executable missing` → 앱 재설치 안내.

앱 업데이트·재설치 뒤 다시 끊기면 앱을 한 번 실행하고 스크립트를 다시 돌린다.
확인: 부스터 1.5.6.0, Windows 11 (2026-12-10).
