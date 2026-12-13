---
name: check-my-feature
description: PRD를 기준으로 개인 앱(Lightning Study)의 기능을 AAA 순서로 검사하고 판정을 기록한다.
---

# 개인 앱 기능 검사 워크플로
1. 입력 확인: 검사할 기능, 시작 상태(Arrange), 입력·행동(Act), 기대 결과(Assert)를 lightning_study/PRD.md와 대조한다.
2. 규칙 적용: lightning_study/AGENTS.md의 규칙(한국어 오류 안내, API 키 노출 금지)을 준수하는지 확인한다.
3. 검사 실행: flutter analyze 정적 분석과 Chrome 실행 환경에서 정상 사례 및 경계 사례를 각각 수행한다.
4. 비교 및 판정: 기대 결과와 실제 관찰 결과를 비교해 통과 / 실패 / 미실행으로 판정한다.
5. 기록 갱신: 검증 결과와 커밋 해시를 week13/README.md와 lightning_study/IMPLEMENTATION.md에 기록한다.
