import 'package:flutter/widgets.dart';

void main() {
  runApp(const LightningStudyApp());
}

class LightningStudyApp extends StatelessWidget {
  const LightningStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Lightning Study',
      debugShowCheckedModeBanner: false,
      color: const Color(0xFFFFD60A),
      builder: (context, _) => const UploadStudioScreen(),
    );
  }
}

class StudySourceFile {
  final String id;
  final String fileName;
  final String badgeText;
  final bool isPastExam;
  final int audioMinutes;
  final double textManChars;

  const StudySourceFile({
    required this.id,
    required this.fileName,
    required this.badgeText,
    this.isPastExam = false,
    this.audioMinutes = 0,
    this.textManChars = 0.0,
  });
}

class UploadStudioScreen extends StatefulWidget {
  const UploadStudioScreen({super.key});

  @override
  State<UploadStudioScreen> createState() => _UploadStudioScreenState();
}

class _UploadStudioScreenState extends State<UploadStudioScreen> {
  int _selectedTopTab = 0;
  bool _isAnalyzing = false;
  String? _bannerMessage;
  bool _bannerIsError = false;
  bool _showWorkspace = false;

  final List<StudySourceFile> _files = [
    const StudySourceFile(
      id: 'f1',
      fileName: '3주차_강의안.pdf',
      badgeText: '추출 완료',
      textManChars: 1.8,
    ),
    const StudySourceFile(
      id: 'f2',
      fileName: '전공서적_p42_스캔.jpg',
      badgeText: 'OCR 완료',
      textManChars: 1.4,
    ),
    const StudySourceFile(
      id: 'f3',
      fileName: '교수님_강의녹음.m4a',
      badgeText: '45분 압축',
      audioMinutes: 45,
    ),
    const StudySourceFile(
      id: 'f4',
      fileName: '작년_중간고사_족보.pdf',
      badgeText: '경향 반영',
      isPastExam: true,
    ),
  ];

  int get _totalAudioMinutes =>
      _files.fold(0, (sum, item) => sum + item.audioMinutes);

  double get _totalManChars =>
      _files.fold(0.0, (sum, item) => sum + item.textManChars);

  void _showNotice(String msg, {bool isError = false}) {
    setState(() {
      _bannerMessage = msg;
      _bannerIsError = isError;
    });
  }

  void _addSampleFile(StudySourceFile file) {
    setState(() {
      _files.add(file);
      _bannerMessage = '${file.fileName} 자료가 추가되었습니다.';
      _bannerIsError = false;
    });
  }

  void _removeFile(String id) {
    setState(() {
      _files.removeWhere((item) => item.id == id);
    });
  }

  Future<void> _startAnalysis() async {
    if (_files.isEmpty) {
      _showNotice('분석할 자료를 최소 1개 이상 추가해 주세요.', isError: true);
      return;
    }
    if (_isAnalyzing) return;
    setState(() {
      _isAnalyzing = true;
      _bannerMessage = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    setState(() {
      _isAnalyzing = false;
      _showWorkspace = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showWorkspace) {
      return StudyWorkspaceScreen(
        onBack: () => setState(() => _showWorkspace = false),
      );
    }

    final bool hasPastExam = _files.any((f) => f.isPastExam);

    return Container(
      color: const Color(0xFF121212),
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'Lightning Study',
                style: TextStyle(
                  color: Color(0xFFFFD60A),
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTopTab = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTopTab == 0
                              ? const Color(0xFFFFD60A)
                              : const Color(0xFF2C2C2E),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '1. 시험 범위 (${_files.length})',
                          style: TextStyle(
                            color: _selectedTopTab == 0
                                ? const Color(0xFF000000)
                                : const Color(0xB3FFFFFF),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTopTab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTopTab == 1
                              ? const Color(0xFFFFD60A)
                              : const Color(0xFF2C2C2E),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          hasPastExam ? '2. 기출 스타일 ✓' : '2. 기출 스타일',
                          style: TextStyle(
                            color: _selectedTopTab == 1
                                ? const Color(0xFF000000)
                                : const Color(0xB3FFFFFF),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FA),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _addSampleFile(
                              StudySourceFile(
                                id: DateTime.now().toIso8601String(),
                                fileName: '교재_추가스캔_${_files.length + 1}.jpg',
                                badgeText: 'OCR 완료',
                                textManChars: 0.6,
                              ),
                            ),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 13),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFFFF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFFD0D5DD)),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                '📷 교재 스캔',
                                style: TextStyle(
                                  color: Color(0xFF1D2939),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _addSampleFile(
                              StudySourceFile(
                                id: DateTime.now().toIso8601String(),
                                fileName:
                                    '실시간_강의녹음_${_files.length + 1}.m4a',
                                badgeText: '15분 압축',
                                audioMinutes: 15,
                              ),
                            ),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 13),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFFFF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFFD0D5DD)),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                '🎙️ 실시간 녹음',
                                style: TextStyle(
                                  color: Color(0xFF1D2939),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _files.isEmpty
                          ? const Center(
                              child: Text(
                                '첨부된 자료가 없습니다.\n상단 버튼으로 교재 스캔 또는 녹음을 추가하세요.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF667085),
                                  fontSize: 14,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _files.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final file = _files[index];
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 13),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFFFFF),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: file.isPastExam
                                          ? const Color(0xFFE53935)
                                          : const Color(0xFFE4E7EC),
                                      width: file.isPastExam ? 1.6 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          file.fileName,
                                          style: const TextStyle(
                                            color: Color(0xFF101828),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            decoration: TextDecoration.none,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        file.badgeText,
                                        style: TextStyle(
                                          color: file.isPastExam
                                              ? const Color(0xFFE53935)
                                              : const Color(0xFF667085),
                                          fontWeight: file.isPastExam
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          fontSize: 13,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () => _removeFile(file.id),
                                        child: const Text(
                                          '✕',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF98A2B3),
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    if (_bannerMessage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 12),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: _bannerIsError
                              ? const Color(0xFFE53935)
                              : const Color(0xFF1D2939),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _bannerMessage!,
                          style: const TextStyle(
                            color: Color(0xFFFFFFFF),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      margin: const EdgeInsets.only(bottom: 12, top: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '첨부 자료 ${_files.length}개 · 음성 $_totalAudioMinutes분 · ${_totalManChars.toStringAsFixed(1)}만 자 분석 준비',
                        style: const TextStyle(
                          color: Color(0xFF475467),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _isAnalyzing ? null : _startAnalysis,
                      child: Container(
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD60A),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _isAnalyzing
                              ? 'AI가 핵심 요약 및 기출문제 분석 중...'
                              : 'AI 엑기스 뽑기 시작',
                          style: const TextStyle(
                            color: Color(0xFF000000),
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StudyWorkspaceScreen extends StatefulWidget {
  final VoidCallback onBack;

  const StudyWorkspaceScreen({super.key, required this.onBack});

  @override
  State<StudyWorkspaceScreen> createState() => _StudyWorkspaceScreenState();
}

class _StudyWorkspaceScreenState extends State<StudyWorkspaceScreen> {
  int _currentTab = 0;
  bool _isExamMode = true;
  int _selectedOptionIndex = 3;
  bool _highlightEnabled = true;
  bool _showGradeResult = false;

  String get _appBarTitle {
    if (_currentTab == 2) return '기출 스타일 모의고사';
    return '운영체제 중간고사';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF121212),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onBack,
                    child: const Text(
                      '‹ 뒤로',
                      style: TextStyle(
                        color: Color(0xFFFFFFFF),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        _appBarTitle,
                        style: const TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _currentTab == 2
                  ? Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isExamMode = false),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 11),
                              decoration: BoxDecoration(
                                color: !_isExamMode
                                    ? const Color(0xFFFFD60A)
                                    : const Color(0xFF2C2C2E),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '즉시 학습',
                                style: TextStyle(
                                  color: !_isExamMode
                                      ? const Color(0xFF000000)
                                      : const Color(0xB3FFFFFF),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isExamMode = true),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 11),
                              decoration: BoxDecoration(
                                color: _isExamMode
                                    ? const Color(0xFFFFD60A)
                                    : const Color(0xFF2C2C2E),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '실전 모의고사 (14:20)',
                                style: TextStyle(
                                  color: _isExamMode
                                      ? const Color(0xFF000000)
                                      : const Color(0xB3FFFFFF),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        _buildStudyTabButton('요약 노트', 0),
                        const SizedBox(width: 8),
                        _buildStudyTabButton('예상 Top 10', 1),
                        const SizedBox(width: 8),
                        _buildStudyTabButton('문제풀이', 2),
                      ],
                    ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FA),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: _currentTab == 2
                    ? _buildQuizView()
                    : _buildSummaryAndTop10View(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudyTabButton(String label, int index) {
    final bool active = _currentTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color:
                active ? const Color(0xFFFFD60A) : const Color(0xFF2C2C2E),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active
                  ? const Color(0xFF000000)
                  : const Color(0xB3FFFFFF),
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryAndTop10View() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF101828), width: 1.2),
          ),
          child: const Column(
            children: [
              Text(
                '200쪽 분량 → 모바일 3페이지 압축',
                style: TextStyle(
                  color: Color(0xFFE53935),
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 4),
              Text(
                '운영체제 핵심 요약 (3p)',
                style: TextStyle(
                  color: Color(0xFF000000),
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE4E7EC)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '1. 프로세스 동기화와 임계구역',
                          style: TextStyle(
                            color: Color(0xFF000000),
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(
                              () => _highlightEnabled = !_highlightEnabled),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _highlightEnabled
                                  ? const Color(0xFFFFE4E6)
                                  : const Color(0xFFF2F4F7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _highlightEnabled ? '🖍️ 형광펜 ON' : '형광펜 OFF',
                              style: const TextStyle(
                                color: Color(0xFF1D2939),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Color(0xFF1D2939),
                          fontSize: 13.5,
                          height: 1.55,
                          decoration: TextDecoration.none,
                        ),
                        children: [
                          const TextSpan(
                            text: '• 경쟁 상태(Race Condition): ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: '공유 자원 동시 접근 시',
                            style: TextStyle(
                              backgroundColor: _highlightEnabled
                                  ? const Color(0xFFFFD6D9)
                                  : const Color(0x00000000),
                              color: _highlightEnabled
                                  ? const Color(0xFFD32F2F)
                                  : const Color(0xFF1D2939),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(text: ' 결과 변동\n'),
                          const TextSpan(
                            text: '• 해결 3조건: ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: '상호 배제',
                            style: TextStyle(
                              color: _highlightEnabled
                                  ? const Color(0xFFD32F2F)
                                  : const Color(0xFF1D2939),
                              fontWeight: FontWeight.w700,
                              decoration: _highlightEnabled
                                  ? TextDecoration.underline
                                  : TextDecoration.none,
                              decorationColor: const Color(0xFFD32F2F),
                            ),
                          ),
                          const TextSpan(text: ' · 진행 · 한정 대기'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFFE53935), width: 1.5),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '출제 유력 개념 Top 1',
                      style: TextStyle(
                        color: Color(0xFFE53935),
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '교착상태(Deadlock) 4가지 필요조건',
                      style: TextStyle(
                        color: Color(0xFF000000),
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '기출 3번 보기 변형 최빈출 단골 항목',
                      style: TextStyle(
                        color: Color(0xFF667085),
                        fontSize: 13,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => setState(() => _currentTab = 2),
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD60A),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Text(
              '예상 문제 바로 풀기',
              style: TextStyle(
                color: Color(0xFF000000),
                fontWeight: FontWeight.w800,
                fontSize: 16,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizView() {
    final List<String> options = [
      '① 상호 배제는 단일 프로세스 진입 보장',
      '② 진행 조건은 진입 연기 방지를 의미',
      '③ 한정된 대기는 기아 현상 방지 조건',
      '④ 세마포어로 바쁜 대기 완전 제거 ✓',
    ];

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF101828), width: 1.2),
          ),
          child: const Column(
            children: [
              Text(
                '교수님 출제 비율 반영 완료',
                style: TextStyle(
                  color: Color(0xFFE53935),
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 4),
              Text(
                '객관식 60% · 단답형 20% · 서술형 20%',
                style: TextStyle(
                  color: Color(0xFF000000),
                  fontWeight: FontWeight.w900,
                  fontSize: 15.5,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE4E7EC)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          color: Color(0xFF000000),
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          decoration: TextDecoration.none,
                        ),
                        children: [
                          TextSpan(text: 'Q1. 임계구역 해결 조건으로 '),
                          TextSpan(
                            text: '옳지 않은',
                            style: TextStyle(color: Color(0xFFE53935)),
                          ),
                          TextSpan(text: ' 것은?'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(options.length, (idx) {
                      final bool selected = _selectedOptionIndex == idx;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedOptionIndex = idx;
                            _showGradeResult = false;
                          }),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFFFF5F5)
                                  : const Color(0xFFF2F4F7),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFFE53935)
                                    : const Color(0x00000000),
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              options[idx],
                              style: TextStyle(
                                color: selected
                                    ? const Color(0xFFD32F2F)
                                    : const Color(0xFF1D2939),
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                fontSize: 13.5,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (_showGradeResult)
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFFD60A)),
                  ),
                  child: Text(
                    _selectedOptionIndex == 3
                        ? '✅ 채점 결과: 정답입니다! (100점)\n해설: 초기 스핀락 기반 세마포어는 바쁜 대기(Busy Waiting)가 발생합니다.'
                        : '❌ 채점 결과: 오답입니다. 정답은 ④번입니다.\n해설: 초기 스핀락 기반 세마포어는 바쁜 대기(Busy Waiting)가 발생합니다.',
                    style: const TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 13,
                      height: 1.45,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              GestureDetector(
                onTap: () => setState(() => _currentTab = 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFD0D5DD)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '요약 노트 [1. 임계구역] 파트 즉시 연결',
                        style: TextStyle(
                          color: Color(0xFF1D2939),
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      Text(
                        '›',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF667085),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => setState(() => _showGradeResult = true),
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD60A),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Text(
              '모의고사 최종 채점하기',
              style: TextStyle(
                color: Color(0xFF000000),
                fontWeight: FontWeight.w800,
                fontSize: 16,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
