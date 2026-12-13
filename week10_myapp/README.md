# 10주차 과제: PRD 작성과 첫 화면 구현

- **학번:** 2025136020 / **이름:** 정승원
- **상세 PRD 문서:** [lightning_study/PRD.md](../lightning_study/PRD.md)

## 1. 수업용 PRD 6항목 요약
1. **사용자:** 시험 직전 벼락치기 학습이 필요한 대학생
2. **문제 (사실·가정 구분):**
   - *사실:* 본인이 직접 시험 준비 중 전체 시간의 절반 이상을 강의안·필기 재정리에 소모함을 확인.
   - *가정:* 타 전공 학생들에게도 동일한 암기 효율이 나타나는지는 추후 배포 및 설문으로 검증 예정.
3. **핵심 가치:** 자료 업로드 즉시 3페이지 핵심 요약 노트와 기출 스타일 모의고사를 생성하여 정리 시간 없이 암기·문제풀이에 집중.
4. **기능과 범위:** 파일 업로드 스튜디오(UploadStudioScreen), AI 분석 워크스페이스(StudyWorkspaceScreen), 샘플 시연 모드.
5. **ERD 데이터 흐름:** StudySourceFile (1) -> StudyAnalysisResult (1) -> QuizQuestion (N)
6. **완료 기준:** 실제 강의자료 입력 시 요약·Top 10·문제풀이가 정상 렌더링되고 lutter analyze 경고가 0건일 것.

## 2. 첫 화면 구현 및 PRD 대조 결과
- lightning_study/lib/main.dart에 첫 화면(UploadStudioScreen)과 학습 워크스페이스(StudyWorkspaceScreen) 골격을 구현하고, lutter run -d chrome으로 실제 화면 렌더링 및 탭 전환 동작을 PRD 완료 기준과 대조하여 확인 완료.
