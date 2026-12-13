---
name: prd-check
description: PRD.md와 현재 구현 코드를 대조하고 기능 확인 후 IMPLEMENTATION.md 구현 현황을 갱신할 때 사용한다.
---

# PRD 구현 확인 절차
1. lightning_study/PRD.md의 대상 요구사항 ID와 인수 조건(AC)을 읽는다.
2. lightning_study/lib/main.dart 및 실행 화면에서 해당 조건의 실제 동작을 확인한다.
3. flutter analyze 정적 분석을 실행하고 통과/실패/미실행을 구분한다.
4. lightning_study/IMPLEMENTATION.md에 확인 근거와 다음 작업을 갱신한다.
