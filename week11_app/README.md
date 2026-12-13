# 11주차 과제: 상태와 데이터 · 화면의 변화 및 중간발표 준비

- **학번:** 2025136020 / **이름:** 정승원

## 1. 데이터 모델 및 불변식(Invariant) 검증
- **핵심 엔티티 및 모델 (lib/main.dart):**
  - StudyAnalysisResult: subjectTitle, compressionBanner, ulletPoints, highlightKeywords, 	op10Concepts, questions
  - QuizQuestion: question, options, nswerIndex, explanation, elatedTopic
- **항상 지켜야 할 불변식 (Invariant):**
  1. **입력 검증 불변식:** 파일과 API 키가 모두 유효하지 않으면 외부 API 호출을 시작하지 않고 한국어 안내를 표시한다.
  2. **모의고사 비공개 불변식:** 실전 모의고사 모드(_isExamMode == true)에서는 _examSubmitted == true가 되기 전까지 정답과 해설을 노출하지 않는다.
  3. **점수 일치 불변식:** 실전 모의고사 최종 점수는 항상 ((정답 수 / 전체 문항 수) * 100).round()와 일치한다.

## 2. 12주차 중간발표 자료 구성 (1~3쪽 핵심 요약)
- **주제:** 시험 직전 대학생을 위한 AI 강의자료 압축 및 기출 모의고사 앱 **Lightning Study**
- **문제:** 시험 범위 자료(PDF·필기·기출) 분산으로 인해 단순 정리에 시간의 절반 이상을 소모하는 문제
- **핵심 가치:** 자료 업로드 한 번으로 3쪽 핵심 요약과 즉시/실전 모의고사를 생성하여 정리 없이 바로 암기와 실전 검증 수행
- **15주차 목표 성과:** 실제 강의안 PDF/텍스트 업로드 -> Gemini AI 분석 -> 형광펜 토글 및 실전 모의고사 채점 라이브 시연
