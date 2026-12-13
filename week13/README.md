# 13주차 과제: 내 앱을 검사하는 워크플로 및 테스트 사례 검증

- **학번:** 2025136020 / **이름:** 정승원
- **저장된 검사 스킬 경로:** [.agents/skills/check-my-feature/SKILL.md](../.agents/skills/check-my-feature/SKILL.md)
- **검사 대상 앱 코드:** [lightning_study/lib/main.dart](../lightning_study/lib/main.dart)
- **관련 요구사항 문서:** [lightning_study/PRD.md](../lightning_study/PRD.md) / [lightning_study/AGENTS.md](../lightning_study/AGENTS.md)

## 1. 검사 방식의 선택 이유
- **수동 통합 흐름 테스트 + 정적 분석(lutter analyze) 선택 이유:**
  Lightning Study의 핵심 기능은 브라우저 파일 선택(html.FileUploadInputElement), localStorage 기반 API 키 조회, 외부 Gemini REST API 비동기 호출(html.window.fetch)이 결합된 통합 흐름입니다. 따라서 실제 Chrome 실행 환경에서 **준비(Arrange) -> 실행(Act) -> 검증(Assert)** 순서로 정상 사례와 경계(허용하지 않는 입력) 사례를 직접 조작·관찰하고, 코드 품질은 lutter analyze로 정적 검증하는 방식을 선택했습니다.

## 2. AAA 테스트 사례 2건 (정상 사례 & 경계/허용하지 않는 사례)

### 사례 1 (정상 사례): 강의자료 입력 후 AI 요약 및 실전 모의고사 일괄 채점
- **관련 PRD 요구사항:** R-01 (강의자료 업로드 및 AI 요약 생성), R-03 (실전 모의고사 일괄 채점)
- **준비 (Arrange):** Chrome에서 lutter run -d chrome으로 앱 실행 후 유효한 Gemini API 키 저장 및 강의자료 파일 선택
- **실행 (Act):** AI 엑기스 뽑기 시작 클릭 -> 문제풀이 탭 -> ⏱️ 실전 모의고사 선택 -> 문항 보기 선택 후 모의고사 최종 채점하기 클릭
- **기대 결과 (Assert):** 과목명·핵심 요약·Top 5 개념이 렌더링되고, 채점 버튼 클릭 시 정답 개수 기반 총점과 문항별 해설 카드가 일괄 공개됨
- **실제 결과 및 판정:** 기대 결과와 동일하게 요약 노트, Top 5, 최종 성적 및 해설 카드 정상 출력 -> **통과 (PASS)**

### 사례 2 (경계/허용하지 않는 사례): API 키 미입력 상태로 분석 요청 시 차단 및 한국어 안내
- **관련 PRD 요구사항:** R-04 (입력 검증 및 한국어 오류 안내) / AGENTS.md 규칙 1(한국어 오류 안내)
- **준비 (Arrange):** API 키가 저장되지 않은 초기 상태에서 강의 파일만 선택
- **실행 (Act):** AI 엑기스 뽑기 시작 버튼 클릭
- **기대 결과 (Assert):** 외부 네트워크 요청을 보내지 않고 화면 상단에 API 키 입력을 요청하는 한국어 오류 안내 배너 표시
- **실제 결과 및 판정:** 외부 요청 차단 및 상단 한국어 안내 문구 정상 표시 -> **통과 (PASS)**

## 3. 워크플로 스킬 적용 및 개발 기록
- 위 검사 절차를 재사용 가능한 스킬 파일(.agents/skills/check-my-feature/SKILL.md)로 저장함.
- **정적 분석 결과:** lutter analyze -> No issues found!
- **최신 기능 반영 커밋:** cfe6b1 (eat: 실제 PDF·텍스트 업로드 및 Gemini AI 요약·모의고사 분석 기능 구현)
