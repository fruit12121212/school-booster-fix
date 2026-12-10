# 학교 업무 부스터 "연결 안됨" 고치기

'학교 업무 부스터'(에듀파인 맞춤법 검사·기안문 도우미)를 설치하고 실행했는데도
Chrome·Edge의 부스터 확장 화면에 **"연결 안됨"** 이 뜰 때 쓰는 복구 스크립트입니다.

## 왜 안 되나요?
부스터는 Microsoft Store(MSIX) 방식으로 설치됩니다. 그런데 브라우저와 연결하는 등록 정보
(네이티브 메시징 호스트 `kr.edufine.booster.desktop`)를 **앱 전용 가상 공간**에만 기록해서,
Chrome·Edge가 그 정보를 찾지 못합니다.

## 고치는 방법 (1분)
1. 학교 업무 부스터를 한 번 실행합니다.
2. 이 저장소의 [`fix-booster.ps1`](fix-booster.ps1)을 내려받습니다 (파일 열기 → 오른쪽 위 다운로드 버튼).
3. 시작 메뉴에서 **Windows PowerShell**을 열고, 내려받은 경로로 아래 명령을 실행합니다.
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\fix-booster.ps1"
   ```
4. K-에듀파인 탭을 새로고침합니다. 그래도 안 되면 브라우저를 완전히 껐다 켭니다.

- 관리자 권한은 필요 없고, 여러 번 실행해도 안전합니다.
- 상태만 확인하려면 명령 끝에 `-CheckOnly`를 붙입니다.

## 스크립트가 하는 일
1. 부스터 앱과 실행 파일이 설치돼 있는지 확인합니다.
2. 앱이 만든 연결 정보 파일을 `%USERPROFILE%\EdufineBooster\`로 복사합니다. **이 폴더는 지우지 마세요.**
3. 현재 사용자 레지스트리(HKCU)의 Chrome·Edge 항목에 그 파일 위치를 등록합니다.

## AI 도우미(Claude Code)로 쓰기
이 폴더를 통째로 `%USERPROFILE%\.claude\skills\school-booster-fix\`에 넣으면,
"부스터 연결 안 돼"라고 할 때 Claude가 [`SKILL.md`](SKILL.md)의 순서대로 처리합니다.

> 주의: Claude 데스크톱 앱 안의 셸에서 실행하면 등록 정보가 Claude 앱 전용 공간에만 기록되어 효과가 없습니다.
> 반드시 실제 PowerShell(또는 Claude의 Terminal 패널)에서 실행하세요.

## 확인된 환경
학교 업무 부스터 1.5.6.0, Windows 11, Chrome·Edge (2026-12)

이 저장소는 앱 제작자와 관계없는 비공식 임시 해결책입니다. 앱 업데이트로 문제가 고쳐지면 더 이상 필요 없습니다.
