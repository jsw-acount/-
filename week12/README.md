# 12주차 과제: 규칙과 자동화 · AI Agent 실습

- **학번:** 2025136020 / **이름:** 정승원

## 1. 프로젝트 4대 컨텍스트 문서 체계
| 문서 경로 | 담당 질문 | 프로젝트 내 구체적 적용 내용 |
| :--- | :--- | :--- |
| [lightning_study/PRD.md](../lightning_study/PRD.md) | 무엇을 만들까? | 요구사항 R-01~R-04, ERD 데이터 모델(1:1:N), 인수 조건 정의 |
| [lightning_study/AGENTS.md](../lightning_study/AGENTS.md) | 어떤 규칙을 지킬까? | 모든 오류 안내 한국어 출력, WidgetsApp 코어 위젯 사용, API 키 코드 노출 금지 |
| [lightning_study/SKILL.md](../lightning_study/SKILL.md) | 반복 작업을 어떻게 할까? | PRD 대조 -> lutter analyze 자동 검사 -> IMPLEMENTATION.md 갱신 워크플로 |
| [lightning_study/IMPLEMENTATION.md](../lightning_study/IMPLEMENTATION.md) | 무엇을 실제로 확인했나? | 요구사항별 구현 상태(통과/실패/미실행) 및 API 연동 트러블슈팅 근거 기록 |

## 2. 트러블슈팅 및 자동 정적 분석 검증
- **오류 증거 및 수정:** 초기 html.HttpRequest 호출 시 HTTP 오류 응답이 [object ProgressEvent]로만 출력되던 문제를 표준 html.window.fetch 및 모델 폴백(gemini-3.8-flash) 구조로 수정하여 상세 한국어 오류 진단 및 정상 JSON 파싱 해결.
- **자동 검사 실행 결과:** lutter analyze -> **No issues found!** 달성
