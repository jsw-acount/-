# AGENTS.md — 개발 에이전트 및 아키텍처 규칙

## 1. 기술 스택 및 환경 제약 대응
- **Framework:** Flutter (Dart SDK ^3.5.0)
- **Widget Layer:** Windows 한글 사용자 경로(C:\Users\정우재) 환경의 impellerc 셰이더 컴파일 크래시를 원천 차단하기 위해 package:flutter/widgets.dart 기반 순수 코어 위젯(WidgetsApp)으로 구성합니다.
- **Color Palette:**
  - Dark Background: #121212
  - Primary Accent: #FFD60A
  - Light Study Sheet: #F8F9FA
  - Highlight / Past Exam Alert: #E53935

## 2. 상태 관리 및 코드 품질 규칙
- 외부 상태 관리 패키지 없이 StatefulWidget과 setState로 단방향 데이터 흐름을 유지합니다.
- 모든 코드는 lutter analyze 경고 0건(No issues found!)과 lutter test 통과를 기준으로 커밋합니다.
