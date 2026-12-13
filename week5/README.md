# 05주차 과제: 상태관리와 컨텍스트 구조화

- **학번:** 2025136020 / **이름:** 정승원

## 1. 상태 기록표 (StatefulWidget과 State 분리)
| 상태/계산 항목 | 구분 | 초기값 | 변경 이벤트 (onPressed/onTap) | 읽는 화면 영역 |
| :--- | :--- | :--- | :--- | :--- |
| _done | 원본 상태 (List<bool>) | [false, false] | 완료/취소 버튼 클릭 시 setState로 토글 | 각 할 일 목록 카드의 체크 아이콘·취소선 |
| _remaining | 파생 계산값 (getter) | 2 (_done.where((d) => !d).length) | _done 변경 시 자동 재계산 | 상단 '남은 할 일: ' 텍스트 |
| _highlightEnabled | 원본 상태 (ool) | 	rue | 형광펜 ON/OFF 버튼 탭 | 요약 노트의 키워드 하이라이트 스타일 |
| _selectedAnswers | 원본 상태 (Map<int, int>) | {} | 문제 보기 선택 탭 | 보기 선택 테두리 및 최종 채점 점수 |

## 2. 상태 전환 검증 (2 -> 1 -> 2 왕복 확인)
1. **시작 상태 (AC1):** 초기 _done = [false, false]일 때 상단에 남은 할 일: 2 표시.
2. **첫 항목 완료 클릭 (AC2):** _done[0] = true 변경 후 setState 호출 -> 첫 카드 완료 표시 및 상단 숫자 남은 할 일: 1 갱신.
3. **다시 취소 클릭 (AC3):** _done[0] = false 원복 후 setState 호출 -> 첫 카드 미완료 복귀 및 상단 숫자 남은 할 일: 2 복귀.

## 3. 다음 작업자를 위한 인계 메모
- **완료한 일:** 한 화면 State에서 원본 상태와 계산값을 분리해 setState 기반 동기 상태 전환 검증 완료.
- **미완료/다음 행동:** 6주차에서는 네트워크/API 응답처럼 시간이 걸리는 비동기 작업의 idle -> loading -> success / failure 상태 처리를 구현한다.
