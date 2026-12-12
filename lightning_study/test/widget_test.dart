import 'package:flutter_test/flutter_test.dart';
import 'package:lightning_study/main.dart';

void main() {
  testWidgets('Lightning Study 핵심 사용자 플로우 통합 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const LightningStudyApp());

    // 1. 초기 업로드 스튜디오 화면 확인
    expect(find.text('Lightning Study'), findsOneWidget);
    expect(find.text('1. 시험 범위 (4)'), findsOneWidget);

    // 2. 교재 스캔 추가 시 파일 개수 증가 확인
    await tester.tap(find.text('📷 교재 스캔'));
    await tester.pump();
    expect(find.text('1. 시험 범위 (5)'), findsOneWidget);

    // 3. AI 엑기스 뽑기 시작 -> 학습 워크스페이스 전환 확인
    await tester.tap(find.text('AI 엑기스 뽑기 시작'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('운영체제 중간고사'), findsOneWidget);
    expect(find.text('운영체제 핵심 요약 (3p)'), findsOneWidget);

    // 4. 예상 문제 바로 풀기 -> 모의고사 채점 결과 확인
    await tester.tap(find.text('예상 문제 바로 풀기'));
    await tester.pump();
    expect(find.text('기출 스타일 모의고사'), findsOneWidget);

    await tester.tap(find.text('모의고사 최종 채점하기'));
    await tester.pump();
    expect(find.textContaining('채점 결과: 정답입니다!'), findsOneWidget);
  });
}
