cd C:\dev\-

2..13 | ForEach-Object {
  $w = "{0:D2}" -f $_
  New-Item -ItemType Directory -Force -Path "과제\${w}주차" | Out-Null
}
New-Item -ItemType Directory -Force -Path "과제\03주차\week03_goal_lab\lib" | Out-Null
New-Item -ItemType Directory -Force -Path ".agents\skills\check-my-feature" | Out-Null
New-Item -ItemType Directory -Force -Path ".agents\skills\prd-check" | Out-Null

@'
# 앱프로그래밍기초 (2026-2) 개인 프로젝트 및 주차별 과제 저장소

- **학번:** 2025136020
- **이름:** 정승원
- **학과:** 신구대학교 컴퓨터소프트웨어학과
- **개인 앱 프로젝트명:** **Lightning Study** (시험 직전 대학생을 위한 AI 강의자료 압축 및 기출 모의고사 플랫폼)
- **실행 프로젝트 루트:** [`lightning_study/`](./lightning_study/)

---

## 주차별 과제 제출 및 산출물 인덱스 (02주차 ~ 13주차)

| 주차 | 강의 주제 | 제출 폴더 | 핵심 산출물 및 완료 조건 충족 여부 |
| :--- | :--- | :--- | :--- |
| **02주차** | 개발환경 구성과 첫 Flutter 앱 · Hot Reload | [`과제/02주차`](./과제/02주차/README.md) | `flutter doctor -v` 진단, 첫 실행 화면·`device id`·commit 기록, Hot Reload 실험, 5줄 학습기록 |
| **03주차** | 요구사항 컨텍스트와 객체지향 설계 | [`과제/03주차`](./과제/03주차/README.md) | `FEATURE_CONTEXT.md`, `lib/main.dart`(캡슐화·SOLID·`StudyGoal`), AC1~AC3 검증 및 `flutter analyze` 0건 |
| **04주차** | 위젯 레이아웃과 권위 컨텍스트 | [`과제/04주차`](./과제/04주차/README.md) | 위젯 선택표, 공식 문서 결정 근거표, AC1~AC3 UI 검증 기록 |
| **05주차** | 상태관리와 컨텍스트 구조화 | [`과제/05주차`](./과제/05주차/README.md) | `StatefulWidget`/`setState` 상태 기록표, 완료/취소 토글 및 남은 수 계산(`_remaining`), 다음 작업 인계 메모 |
| **06주차** | 비동기 처리와 도구 컨텍스트 | [`과제/06주차`](./과제/06주차/README.md) | `Future`/`async-await` 상태 전환(`idle→loading→success/failure`), 프롬프트 A/B 비교, 도구 계약서 |
| **07주차** | 개인 앱 기획과 컨텍스트 엔지니어링 | [`과제/07주차`](./과제/07주차/README.md) | 개인 앱 제안서, 작업 컨텍스트 5요소(목표·근거·제약·현재 상태·확인 기준), 인계 기록 |
| **08주차** | 중간고사 (1~7주차 핵심 이해 평가) | [`과제/08주차`](./과제/08주차/README.md) | 1~7주차 핵심 이론 및 Flutter/Dart 아키텍처·컨텍스트 엔지니어링 복습 정리 |
| **09주차** | 개인 프로젝트 주제 선정과 분석 | [`과제/09주차`](./과제/09주차/README.md) | 5W1H · JTBD · 유사 앱 관찰 근거 · MoSCoW 우선순위 · KISS/YAGNI 검토 · AC 4개 이상 정의 |
| **10주차** | PRD 작성과 첫 화면 구현 | [`과제/10주차`](./과제/10주차/README.md) | 6항목 수업용 `PRD.md`(사실·가정·미정 구분), 첫 화면 구현 및 PRD 완료 기준 대조 |
| **11주차** | 상태와 데이터 · 화면의 변화 | [`과제/11주차`](./과제/11주차/README.md) | 엔티티/데이터 모델, 불변식 검증, 12주차 중간발표 1~3쪽 시각 자료 구성 |
| **12주차** | 규칙과 자동화 · AI Agent 실습 | [`과제/12주차`](./과제/12주차/README.md) | `AGENTS.md` · `SKILL.md` · `PRD.md` · `IMPLEMENTATION.md` 체계 및 `flutter analyze` 정적 분석 검증 |
| **13주차** | 내 앱을 검사하는 워크플로 (평가 과제 · 5점) | [`과제/13주차`](./과제/13주차/README.md) | AAA 테스트 2사례(정상·경계) 판정, `.agents/skills/check-my-feature/SKILL.md` 워크플로 저장 |
| **14주차** | 내 앱의 최종 점검과 시연 준비 | - | 별도 과제 없음 (최종 시연 영상 45초 및 30점 만점 루브릭 기반 발표 준비 완료) |
'@ | Set-Content "README.md" -Encoding utf8

@'
# 02주차 과제: 첫 Flutter 앱 실행, Hot Reload 실험 및 학습기록

- **학번:** 2025136020
- **이름:** 정승원
- **제출 기한 기준:** 3주차 수업 시작 전 (Week 02 Evidence Pack)

---

## 1. 개발환경 체크리스트 및 `flutter doctor -v` 요약
- `flutter --version` / `git --version` / `flutter devices` 사전 점검(Preflight) 통과
- 실행 대상 기기(`device id`): `chrome` (Web, Chrome 브라우저) 및 Windows 데스크톱

```text
PS C:\dev\-> flutter devices
Found 3 connected devices:
  Windows (desktop) • windows • windows-x64    • Microsoft Windows 11
  Chrome (web)      • chrome  • web-javascript • Google Chrome
  Edge (web)        • edge    • web-javascript • Microsoft Edge