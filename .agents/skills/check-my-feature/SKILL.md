---
name: check-my-feature
description: PRD를 기준으로 개인 앱(Lightning Study)의 기능을 AAA 순서로 검사하고 판정을 기록한다.
---

# 개인 앱 기능 검사 워크플로
1. 입력 확인: 검사할 기능, 시작 상태(Arrange), 입력·행동(Act), 기대 결과(Assert)를 확인한다.
2. 규칙 적용: AGENTS.md의 한국어 안내 및 API 키 보호 규칙을 점검한다.
3. 검사 실행: flutter analyze 및 Chrome 실행 환경에서 정상/경계 사례를 확인한다.
4. 비교 및 판정: 기대 결과와 실제 결과를 비교해 통과/실패/미실행으로 판정한다.
5. 기록 갱신: 판정 결과를 과제/13주차/README.md에 기록한다.
