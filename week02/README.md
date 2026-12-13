# 02주차 과제: 첫 Flutter 앱 실행, Hot Reload 실험 및 학습기록

- **학번:** 2025136020 / **이름:** 정승원

## 1. 개발환경 사전 점검 및 실행 대상 기기 (lutter devices)
- lutter --version, git --version, lutter devices 확인 통과
- 대상 기기(device id): chrome (Web, Google Chrome)

## 2. 첫 Flutter 앱 생성 및 실행 결과
- 명령어: lutter create --empty week2_first_app → lutter run -d chrome
- 루트 위젯 트리(MaterialApp -> Scaffold -> Center -> Text('Hello, Flutter!'))가 Chrome 화면 중앙에 정상 출력됨을 확인.

## 3. Hot Reload vs Hot Restart 비교 실험 관찰
| 구분 | 실행 키 | 동작 방식 | 현재 상태(State) | initState() | 선택 기준 |
| :--- | :---: | :--- | :---: | :---: | :--- |
| **Hot reload** |  | 변경된 Dart 라이브러리만 컴파일하여 실행 중 VM에 주입 후 uild() 재호출 | **보존됨** (카운터 3 유지) | 재실행 안 함 | UI 문구·색상·레이아웃 수정 시 |
| **Hot restart** | R | Dart 앱 전체를 처음부터 재시작 | **초기화됨** (카운터 0 복귀) | 재실행함 | 초기 상태값·전역 설정 변경 시 |

## 4. 5줄 학습기록 (목표 · 관찰 · 원인 · 행동 · 결과)
1. **목표:** Windows 환경에서 첫 Flutter 프로젝트를 생성하고 chrome 대상에서 첫 화면 실행과 Hot reload 동작을 검증한다.
2. **관찰:** 기본 프로젝트 생성 후 실행했을 때 웹 디버그 모드로 정상 연결되었으나, 한글 경로 환경에서는 빌드 캐시 경고가 발생할 수 있음을 확인했다.
3. **원인:** Flutter 빌드 파이프라인이 임시 셰이더 및 에셋 경로를 처리할 때 비ASCII 문자가 포함되면 일부 툴체인에서 경로 해석 충돌이 발생하기 때문이다.
4. **행동:** 작업 경로를 영문(C:\dev\-)으로 고정하고 lutter run -d chrome 실행 후 (Hot reload)과 R(Hot restart)을 순차 테스트했다.
5. **결과:** 오류 없이 Hello, Flutter! 화면과 상태 보존/초기화 차이를 재현했으며, 3주차 객체지향 설계 및 요구사항 분석 단계로 연결했다.
