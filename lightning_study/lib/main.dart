import 'dart:async';
import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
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
  final String? textContent;
  final String? base64Data;
  final String? mimeType;

  const StudySourceFile({
    required this.id,
    required this.fileName,
    required this.badgeText,
    this.isPastExam = false,
    this.audioMinutes = 0,
    this.textManChars = 0.0,
    this.textContent,
    this.base64Data,
    this.mimeType,
  });
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String relatedTopic;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.relatedTopic,
  });
}

class TopConceptItem {
  final String rank;
  final String title;
  final String desc;

  const TopConceptItem({
    required this.rank,
    required this.title,
    required this.desc,
  });
}

class StudyAnalysisResult {
  final String subjectTitle;
  final String compressionBanner;
  final String sectionTitle;
  final List<String> bulletPoints;
  final List<String> highlightKeywords;
  final List<TopConceptItem> top10Concepts;
  final String examRatioSummary;
  final List<QuizQuestion> questions;

  const StudyAnalysisResult({
    required this.subjectTitle,
    required this.compressionBanner,
    required this.sectionTitle,
    required this.bulletPoints,
    required this.highlightKeywords,
    required this.top10Concepts,
    required this.examRatioSummary,
    required this.questions,
  });

  factory StudyAnalysisResult.demo() {
    return const StudyAnalysisResult(
      subjectTitle: '운영체제 중간고사 (샘플)',
      compressionBanner: '200쪽 분량 → 모바일 3페이지 압축',
      sectionTitle: '1. 프로세스 동기화와 임계구역',
      bulletPoints: [
        '경쟁 상태(Race Condition): 공유 자원 동시 접근 시 실행 순서에 따라 결과 변동',
        '해결 3조건: 상호 배제 · 진행 · 한정 대기 충족 필수',
        '세마포어(Semaphore): P/V 연산으로 동기화 수행, 초기 스핀락은 바쁜 대기 발생',
      ],
      highlightKeywords: ['공유 자원 동시 접근 시', '상호 배제', '바쁜 대기'],
      top10Concepts: [
        TopConceptItem(
          rank: 'Top 1',
          title: '교착상태(Deadlock) 4가지 필요조건',
          desc: '상호배제·점유대기·비선점·환형대기 최빈출 항목',
        ),
        TopConceptItem(
          rank: 'Top 2',
          title: '임계구역 해결 3대 조건',
          desc: '상호 배제·진행·한정 대기 개념 구분',
        ),
        TopConceptItem(
          rank: 'Top 3',
          title: 'CPU 스케줄링 선점 vs 비선점',
          desc: 'Round Robin, SRTF 평균 대기시간 계산',
        ),
      ],
      examRatioSummary: '객관식 60% · 단답형 20% · 서술형 20%',
      questions: [
        QuizQuestion(
          question: 'Q1. 임계구역 해결 조건 및 동기화 설명으로 옳지 않은 것은?',
          options: [
            '① 상호 배제는 단일 프로세스 진입 보장',
            '② 진행 조건은 진입 연기 방지를 의미',
            '③ 한정된 대기는 기아 현상 방지 조건',
            '④ 세마포어로 바쁜 대기 완전 제거',
          ],
          answerIndex: 3,
          explanation:
              '초기 스핀락 기반 세마포어는 임계구역 진입 전 루프를 도는 바쁜 대기(Busy Waiting)가 발생합니다.',
          relatedTopic: '1. 프로세스 동기화와 임계구역',
        ),
      ],
    );
  }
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
  StudyAnalysisResult? _analysisResult;

  String _apiKey = '';
  bool _showApiKeyInput = false;
  late final TextEditingController _apiKeyController;
  late final TextEditingController _pasteController;
  bool _showPasteBox = false;

  final List<StudySourceFile> _files = [];

  @override
  void initState() {
    super.initState();
    _apiKey = html.window.localStorage['gemini_api_key'] ?? '';
    _apiKeyController = TextEditingController(text: _apiKey);
    _pasteController = TextEditingController();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _pasteController.dispose();
    super.dispose();
  }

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

  void _saveApiKey() {
    final trimmed = _apiKeyController.text.trim();
    html.window.localStorage['gemini_api_key'] = trimmed;
    setState(() {
      _apiKey = trimmed;
      _showApiKeyInput = false;
    });
    _showNotice(
        trimmed.isEmpty ? 'API 키가 초기화되었습니다.' : 'Gemini API 키가 브라우저에 저장되었습니다.');
  }

  Future<void> _pickRealFile({required bool isPastExam}) async {
    final input = html.FileUploadInputElement()
      ..accept = '.pdf,.txt,.md,.csv,.json';
    input.click();

    await input.onChange.first;
    final files = input.files;
    if (files == null || files.isEmpty) return;

    final file = files.first;
    final fileName = file.name;
    final lower = fileName.toLowerCase();
    final reader = html.FileReader();

    if (lower.endsWith('.pdf')) {
      reader.readAsDataUrl(file);
      await reader.onLoadEnd.first;
      final dataUrl = reader.result as String? ?? '';
      final commaIdx = dataUrl.indexOf(',');
      final b64 = commaIdx != -1 ? dataUrl.substring(commaIdx + 1) : dataUrl;
      final estChars = (file.size / 1024 / 20).clamp(0.3, 15.0);

      setState(() {
        _files.add(
          StudySourceFile(
            id: DateTime.now().toIso8601String(),
            fileName: fileName,
            badgeText: isPastExam ? '기출 PDF 분석' : 'PDF 준비됨',
            isPastExam: isPastExam,
            textManChars: double.parse(estChars.toStringAsFixed(1)),
            base64Data: b64,
            mimeType: 'application/pdf',
          ),
        );
        _bannerMessage = '$fileName 실제 PDF 파일이 첨부되었습니다.';
        _bannerIsError = false;
      });
    } else {
      reader.readAsText(file);
      await reader.onLoadEnd.first;
      final text = reader.result as String? ?? '';
      final manChars = (text.length / 10000).clamp(0.1, 50.0);

      setState(() {
        _files.add(
          StudySourceFile(
            id: DateTime.now().toIso8601String(),
            fileName: fileName,
            badgeText: isPastExam ? '기출 텍스트' : '추출 완료',
            isPastExam: isPastExam,
            textManChars: double.parse(manChars.toStringAsFixed(1)),
            textContent: text,
          ),
        );
        _bannerMessage = '$fileName (${text.length}자) 텍스트가 로드되었습니다.';
        _bannerIsError = false;
      });
    }
  }

  void _addPastedText() {
    final content = _pasteController.text.trim();
    if (content.isEmpty) {
      _showNotice('붙여넣을 강의 내용을 입력해 주세요.', isError: true);
      return;
    }
    final manChars = (content.length / 10000).clamp(0.1, 50.0);
    setState(() {
      _files.add(
        StudySourceFile(
          id: DateTime.now().toIso8601String(),
          fileName: _selectedTopTab == 1
              ? '직접입력_기출족보_${_files.length + 1}.txt'
              : '직접입력_강의필기_${_files.length + 1}.txt',
          badgeText: _selectedTopTab == 1 ? '경향 반영' : '직접 입력',
          isPastExam: _selectedTopTab == 1,
          textManChars: double.parse(manChars.toStringAsFixed(1)),
          textContent: content,
        ),
      );
      _pasteController.clear();
      _showPasteBox = false;
      _bannerMessage = '직접 입력한 자료(${content.length}자)가 추가되었습니다.';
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
      _showNotice('분석할 실제 PDF 또는 강의 텍스트를 먼저 추가해 주세요.', isError: true);
      return;
    }
    if (_isAnalyzing) return;

    if (_apiKey.isEmpty) {
      setState(() {
        _showApiKeyInput = true;
      });
      _showNotice('실제 파일 AI 추출을 위해 상단에 Gemini API 키를 입력해 주세요.', isError: true);
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _bannerMessage = null;
    });

    try {
      final result = await _callGeminiForStudyMaterial(_apiKey, _files);
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _analysisResult = result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
      });
      _showNotice('AI 분석 오류: $e', isError: true);
    }
  }

  Future<StudyAnalysisResult> _callGeminiForStudyMaterial(
    String apiKey,
    List<StudySourceFile> files,
  ) async {
    var parts = [];
    parts.add({
      'text': '''
너는 대학 시험 직전 벼락치기 전문 AI 튜터다.
첨부된 실제 교수님 강의자료와 기출 스타일 자료를 분석해서 반드시 아래 JSON 형식으로만 응답해라. 마크다운 코드블록 없이 순수 JSON만 출력해라.

{
  "subjectTitle": "과목명 및 시험 제목 (예: 데이터베이스 중간고사)",
  "compressionBanner": "원본 분량 → 핵심 압축 요약 문구",
  "sectionTitle": "핵심 단원 제목 (예: 1. 정규화와 함수적 종속성)",
  "bulletPoints": [
    "핵심 개념 요약 불릿 1",
    "핵심 개념 요약 불릿 2",
    "핵심 개념 요약 불릿 3",
    "핵심 개념 요약 불릿 4"
  ],
  "highlightKeywords": ["형광펜 강조할 핵심 용어1", "핵심 용어2", "핵심 용어3"],
  "top10Concepts": [
    {"rank": "Top 1", "title": "가장 출제 확률 높은 개념", "desc": "출제 이유 및 핵심 포인트"},
    {"rank": "Top 2", "title": "두 번째 출제 유력 개념", "desc": "출제 이유 및 핵심 포인트"},
    {"rank": "Top 3", "title": "세 번째 출제 유력 개념", "desc": "출제 이유 및 핵심 포인트"},
    {"rank": "Top 4", "title": "네 번째 출제 유력 개념", "desc": "출제 이유 및 핵심 포인트"},
    {"rank": "Top 5", "title": "다섯 번째 출제 유력 개념", "desc": "출제 이유 및 핵심 포인트"}
  ],
  "examRatioSummary": "객관식 60% · 단답형 20% · 서술형 20%",
  "questions": [
    {
      "question": "Q1. 실제 자료 기반 객관식 문제",
      "options": ["① 보기1", "② 보기2", "③ 보기3", "④ 보기4"],
      "answerIndex": 0,
      "explanation": "정답과 오답에 대한 명확한 해설",
      "relatedTopic": "연결된 요약 단원명"
    },
    {
      "question": "Q2. 실제 자료 기반 심화 객관식 문제",
      "options": ["① 보기1", "② 보기2", "③ 보기3", "④ 보기4"],
      "answerIndex": 2,
      "explanation": "정답과 오답에 대한 명확한 해설",
      "relatedTopic": "연결된 요약 단원명"
    },
    {
      "question": "Q3. 기출 변형 함정 문제",
      "options": ["① 보기1", "② 보기2", "③ 보기3", "④ 보기4"],
      "answerIndex": 1,
      "explanation": "정답과 오답에 대한 명확한 해설",
      "relatedTopic": "연결된 요약 단원명"
    }
  ]
}
'''
    });

    for (final f in files) {
      final tag = f.isPastExam ? '[기출 족보/출제 경향 자료]' : '[시험 범위 강의 자료]';
      if (f.base64Data != null && f.mimeType != null) {
        parts.add({'text': '$tag 파일명: ${f.fileName}'});
        parts.add({
          'inline_data': {
            'mime_type': f.mimeType,
            'data': f.base64Data,
          }
        });
      } else if (f.textContent != null) {
        final truncated = f.textContent!.length > 30000
            ? f.textContent!.substring(0, 30000)
            : f.textContent!;
        parts.add({'text': '$tag 파일명: ${f.fileName}\n내용:\n$truncated'});
      }
    }

    final models = ['gemini-3.8-flash', 'gemini-3.5-flash', 'gemini-2.5-flash'];
    String? responseBody;
    String lastError = '알 수 없는 네트워크 오류';

    for (final model in models) {
      final url =
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=${Uri.encodeComponent(apiKey.trim())}';
      try {
        final resp = await html.window.fetch(url, {
          'method': 'POST',
          'headers': {'Content-Type': 'application/json'},
          'body': jsonEncode({
            'contents': [
              {'parts': parts}
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
              'temperature': 0.3,
            }
          }),
        });

        final bodyText = (await resp.text()) as String? ?? '{}';
        final decoded = jsonDecode(bodyText) as Map<String, dynamic>;
        if (decoded.containsKey('candidates')) {
          responseBody = bodyText;
          break;
        } else {
          final errObj = decoded['error'] as Map<String, dynamic>?;
          lastError = '${errObj?['message'] ?? bodyText}';
        }
      } catch (err) {
        lastError = err.toString();
      }
    }

    if (responseBody == null) {
      throw Exception(lastError);
    }

    final responseJson = jsonDecode(responseBody) as Map<String, dynamic>;
    final rawCandidates = responseJson['candidates'];
    if (rawCandidates is! Iterable || rawCandidates.isEmpty) {
      throw Exception('Gemini 응답이 비어 있습니다. 파일 크기나 내용을 확인하세요.');
    }

    final firstCandidate = rawCandidates.first as Map<String, dynamic>;
    final contentParts = firstCandidate['content']['parts'] as Iterable;
    final firstPart = contentParts.first as Map<String, dynamic>;
    final rawText = firstPart['text'] as String? ?? '{}';

    final cleanJson =
        rawText.replaceAll('```json', '').replaceAll('```', '').trim();
    final parsed = jsonDecode(cleanJson) as Map<String, dynamic>;

    final rawTop10 = (parsed['top10Concepts'] as Iterable? ?? []);
    final top10List = rawTop10.map((item) {
      final map = item as Map<String, dynamic>;
      return TopConceptItem(
        rank: map['rank']?.toString() ?? 'Top',
        title: map['title']?.toString() ?? '',
        desc: map['desc']?.toString() ?? '',
      );
    }).toList();

    final rawQuestions = (parsed['questions'] as Iterable? ?? []);
    final questionList = rawQuestions.map((item) {
      final map = item as Map<String, dynamic>;
      return QuizQuestion(
        question: map['question']?.toString() ?? '',
        options: (map['options'] as Iterable? ?? [])
            .map((e) => e.toString())
            .toList(),
        answerIndex: (map['answerIndex'] as num?)?.toInt() ?? 0,
        explanation: map['explanation']?.toString() ?? '',
        relatedTopic: map['relatedTopic']?.toString() ?? '핵심 요약 노트',
      );
    }).toList();

    return StudyAnalysisResult(
      subjectTitle: parsed['subjectTitle']?.toString() ?? '시험 핵심 요약',
      compressionBanner:
          parsed['compressionBanner']?.toString() ?? '방대한 강의안 → 핵심 요약 압축',
      sectionTitle: parsed['sectionTitle']?.toString() ?? '1. 핵심 개념 정리',
      bulletPoints: (parsed['bulletPoints'] as Iterable? ?? [])
          .map((e) => e.toString())
          .toList(),
      highlightKeywords: (parsed['highlightKeywords'] as Iterable? ?? [])
          .map((e) => e.toString())
          .toList(),
      top10Concepts: top10List,
      examRatioSummary: parsed['examRatioSummary']?.toString() ??
          '객관식 60% · 단답형 20% · 서술형 20%',
      questions: questionList.isEmpty
          ? StudyAnalysisResult.demo().questions
          : questionList,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_analysisResult != null) {
      return StudyWorkspaceScreen(
        result: _analysisResult!,
        onBack: () => setState(() => _analysisResult = null),
      );
    }

    final bool hasPastExam = _files.any((f) => f.isPastExam);

    return Container(
      color: const Color(0xFF121212),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => setState(() {
                      _analysisResult = StudyAnalysisResult.demo();
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2C2E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '샘플 시연',
                        style: TextStyle(
                          color: Color(0xB3FFFFFF),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                  const Text(
                    'Lightning Study',
                    style: TextStyle(
                      color: Color(0xFFFFD60A),
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        setState(() => _showApiKeyInput = !_showApiKeyInput),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: _apiKey.isNotEmpty
                            ? const Color(0xFF1E3A2F)
                            : const Color(0xFF3A1E1E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _apiKey.isNotEmpty ? '🔑 API 연결됨' : '🔑 API 키',
                        style: TextStyle(
                          color: _apiKey.isNotEmpty
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFF87171),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showApiKeyInput)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFD60A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Google Gemini API Key 입력 (브라우저에만 로컬 저장)',
                      style: TextStyle(
                        color: Color(0xFFFFD60A),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF121212),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFF3F3F46)),
                            ),
                            child: EditableText(
                              controller: _apiKeyController,
                              focusNode: FocusNode(),
                              style: const TextStyle(
                                color: Color(0xFFFFFFFF),
                                fontSize: 13,
                              ),
                              cursorColor: const Color(0xFFFFD60A),
                              backgroundCursorColor: const Color(0xFF2C2C2E),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _saveApiKey,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 9),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD60A),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '저장',
                              style: TextStyle(
                                color: Color(0xFF000000),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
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
                            onTap: () => _pickRealFile(
                                isPastExam: _selectedTopTab == 1),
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
                              child: Text(
                                _selectedTopTab == 1
                                    ? '📄 기출 PDF/파일 선택'
                                    : '📄 강의안 PDF/파일 선택',
                                style: const TextStyle(
                                  color: Color(0xFF1D2939),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _showPasteBox = !_showPasteBox),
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
                                '✍️ 텍스트 직접 붙여넣기',
                                style: TextStyle(
                                  color: Color(0xFF1D2939),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_showPasteBox) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFFFF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF98A2B3)),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 80,
                              child: EditableText(
                                controller: _pasteController,
                                focusNode: FocusNode(),
                                maxLines: null,
                                style: const TextStyle(
                                  color: Color(0xFF101828),
                                  fontSize: 13,
                                ),
                                cursorColor: const Color(0xFF000000),
                                backgroundCursorColor: const Color(0xFFE4E7EC),
                              ),
                            ),
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: _addPastedText,
                              child: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF101828),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  '입력한 강의 내용 자료로 추가하기',
                                  style: TextStyle(
                                    color: Color(0xFFFFFFFF),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Expanded(
                      child: _files.isEmpty
                          ? const Center(
                              child: Text(
                                '상단 [📄 강의안 PDF/파일 선택]을 눌러\n실제 교수님 강의자료(.pdf, .txt)를 올려주세요.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF667085),
                                  fontSize: 13.5,
                                  height: 1.5,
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
                        '첨부 자료 ${_files.length}개 · 음성 $_totalAudioMinutes분 · 약 ${_totalManChars.toStringAsFixed(1)}만 자 분석 준비',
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
                              ? 'Gemini AI가 실제 강의자료 분석 중...'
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
  final StudyAnalysisResult result;
  final VoidCallback onBack;

  const StudyWorkspaceScreen({
    super.key,
    required this.result,
    required this.onBack,
  });

  @override
  State<StudyWorkspaceScreen> createState() => _StudyWorkspaceScreenState();
}

class _StudyWorkspaceScreenState extends State<StudyWorkspaceScreen> {
  int _currentTab = 0;
  bool _isExamMode = false;
  int _currentQuestionIdx = 0;
  final Map<int, int> _selectedAnswers = {};
  final Set<int> _instantCheckedQuestions = {};
  bool _highlightEnabled = true;
  bool _examSubmitted = false;

  String get _appBarTitle {
    if (_currentTab == 2) {
      return _isExamMode ? '실전 모의고사' : '즉시 학습 모드';
    }
    return widget.result.subjectTitle;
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
                      '‹ 자료 재선택',
                      style: TextStyle(
                        color: Color(0xFFFFFFFF),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        _appBarTitle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 55),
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
                            onTap: () => setState(() {
                              _isExamMode = false;
                              _examSubmitted = false;
                            }),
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
                                '⚡ 즉시 학습 (바로 해설)',
                                style: TextStyle(
                                  color: !_isExamMode
                                      ? const Color(0xFF000000)
                                      : const Color(0xB3FFFFFF),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _isExamMode = true;
                              _examSubmitted = false;
                              _instantCheckedQuestions.clear();
                              _selectedAnswers.clear();
                              _currentQuestionIdx = 0;
                            }),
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
                                '⏱️ 실전 모의고사 (${widget.result.questions.length}문항)',
                                style: TextStyle(
                                  color: _isExamMode
                                      ? const Color(0xFF000000)
                                      : const Color(0xB3FFFFFF),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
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
                    : (_currentTab == 1
                        ? _buildTop10View()
                        : _buildSummaryView()),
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

  TextSpan _buildHighlightedBullet(String text) {
    if (!_highlightEnabled || widget.result.highlightKeywords.isEmpty) {
      return TextSpan(text: '• $text\n');
    }

    for (final kw in widget.result.highlightKeywords) {
      final idx = text.indexOf(kw);
      if (idx != -1) {
        return TextSpan(
          children: [
            TextSpan(text: '• ${text.substring(0, idx)}'),
            TextSpan(
              text: kw,
              style: const TextStyle(
                backgroundColor: Color(0xFFFFD6D9),
                color: Color(0xFFD32F2F),
                fontWeight: FontWeight.w800,
              ),
            ),
            TextSpan(text: '${text.substring(idx + kw.length)}\n'),
          ],
        );
      }
    }
    return TextSpan(text: '• $text\n');
  }

  Widget _buildSummaryView() {
    final topItem = widget.result.top10Concepts.isNotEmpty
        ? widget.result.top10Concepts.first
        : const TopConceptItem(
            rank: 'Top 1',
            title: '핵심 개념',
            desc: '출제 유력 항목',
          );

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
          child: Column(
            children: [
              Text(
                widget.result.compressionBanner,
                style: const TextStyle(
                  color: Color(0xFFE53935),
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.result.subjectTitle} 핵심 요약',
                style: const TextStyle(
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
                        Expanded(
                          child: Text(
                            widget.result.sectionTitle,
                            style: const TextStyle(
                              color: Color(0xFF000000),
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              decoration: TextDecoration.none,
                            ),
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
                          height: 1.6,
                          decoration: TextDecoration.none,
                        ),
                        children: widget.result.bulletPoints
                            .map(_buildHighlightedBullet)
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => setState(() => _currentTab = 1),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFFE53935), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '출제 유력 개념 ${topItem.rank}',
                        style: const TextStyle(
                          color: Color(0xFFE53935),
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topItem.title,
                        style: const TextStyle(
                          color: Color(0xFF000000),
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topItem.desc,
                        style: const TextStyle(
                          color: Color(0xFF667085),
                          fontSize: 13,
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

  Widget _buildTop10View() {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            itemCount: widget.result.top10Concepts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, idx) {
              final item = widget.result.top10Concepts[idx];
              return Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: idx == 0
                        ? const Color(0xFFE53935)
                        : const Color(0xFFE4E7EC),
                    width: idx == 0 ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.rank,
                      style: const TextStyle(
                        color: Color(0xFFE53935),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: Color(0xFF101828),
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.desc,
                      style: const TextStyle(
                        color: Color(0xFF475467),
                        fontSize: 13,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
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
    final questions = widget.result.questions;
    final qIdx = _currentQuestionIdx % questions.length;
    final currentQ = questions[qIdx];
    final selectedIdx = _selectedAnswers[qIdx];
    final bool hasAnsweredCurrent = selectedIdx != null;
    final bool isCurrentCorrect = selectedIdx == currentQ.answerIndex;

    final bool revealFeedback = _isExamMode
        ? _examSubmitted
        : (_instantCheckedQuestions.contains(qIdx) && hasAnsweredCurrent);

    int totalCorrect = 0;
    for (int i = 0; i < questions.length; i++) {
      if (_selectedAnswers[i] == questions[i].answerIndex) {
        totalCorrect++;
      }
    }
    final int scorePercent =
        questions.isEmpty ? 0 : ((totalCorrect / questions.length) * 100).round();

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF101828), width: 1.2),
          ),
          child: Column(
            children: [
              Text(
                _isExamMode
                    ? '실전 모의고사 진행 중 · 답안 선택 후 일괄 채점 (${_selectedAnswers.length}/${questions.length} 완료)'
                    : '즉시 학습 모드 · 보기를 누르면 정답과 해설이 바로 열립니다',
                style: const TextStyle(
                  color: Color(0xFFE53935),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.result.examRatioSummary,
                style: const TextStyle(
                  color: Color(0xFF000000),
                  fontWeight: FontWeight.w900,
                  fontSize: 14.5,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (questions.length > 1)
          Row(
            children: List.generate(questions.length, (i) {
              final active = i == qIdx;
              final answered = _selectedAnswers.containsKey(i);
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => setState(() {
                    _currentQuestionIdx = i;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFF101828)
                          : (answered
                              ? const Color(0xFFFFF3BF)
                              : const Color(0xFFE4E7EC)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      answered ? '문제 ${i + 1} ✓' : '문제 ${i + 1}',
                      style: TextStyle(
                        color: active
                            ? const Color(0xFFFFD60A)
                            : const Color(0xFF344054),
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView(
            children: [
              if (_isExamMode && _examSubmitted)
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101828),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFD60A), width: 1.5),
                  ),
                  child: Text(
                    '🏆 실전 모의고사 최종 성적: $scorePercent점 (${questions.length}문항 중 $totalCorrect개 정답)\n상단 문제 번호를 눌러 문항별 해설을 확인하세요.',
                    style: const TextStyle(
                      color: Color(0xFFFFD60A),
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      height: 1.45,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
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
                    Text(
                      currentQ.question,
                      style: const TextStyle(
                        color: Color(0xFF000000),
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        height: 1.4,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(currentQ.options.length, (idx) {
                      final bool selected = selectedIdx == idx;
                      final bool isAnswer = idx == currentQ.answerIndex;

                      Color bgColor = const Color(0xFFF2F4F7);
                      Color borderColor = const Color(0x00000000);
                      Color textColor = const Color(0xFF1D2939);

                      if (revealFeedback) {
                        if (isAnswer) {
                          bgColor = const Color(0xFFECFDF3);
                          borderColor = const Color(0xFF12B76A);
                          textColor = const Color(0xFF027A48);
                        } else if (selected) {
                          bgColor = const Color(0xFFFFF5F5);
                          borderColor = const Color(0xFFE53935);
                          textColor = const Color(0xFFD32F2F);
                        }
                      } else if (selected) {
                        bgColor = const Color(0xFFFFFBEB);
                        borderColor = const Color(0xFFD97706);
                        textColor = const Color(0xFF92400E);
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GestureDetector(
                          onTap: () {
                            if (_isExamMode && _examSubmitted) return;
                            setState(() {
                              _selectedAnswers[qIdx] = idx;
                              if (!_isExamMode) {
                                _instantCheckedQuestions.add(qIdx);
                              }
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: borderColor,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              currentQ.options[idx],
                              style: TextStyle(
                                color: textColor,
                                fontWeight: (selected || (revealFeedback && isAnswer))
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
              if (revealFeedback)
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFFD60A)),
                  ),
                  child: Text(
                    isCurrentCorrect
                        ? '✅ 정답입니다!\n해설: ${currentQ.explanation}'
                        : '❌ 오답입니다. 정답은 ${currentQ.answerIndex + 1}번입니다.\n해설: ${currentQ.explanation}',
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '요약 노트 [${currentQ.relatedTopic}] 파트 즉시 연결',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF1D2939),
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      const Text(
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
          onTap: () {
            if (_isExamMode) {
              if (_examSubmitted) {
                setState(() {
                  _examSubmitted = false;
                  _selectedAnswers.clear();
                  _currentQuestionIdx = 0;
                });
              } else {
                setState(() => _examSubmitted = true);
              }
            } else {
              setState(() {
                _currentQuestionIdx = (_currentQuestionIdx + 1) % questions.length;
              });
            }
          },
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD60A),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              _isExamMode
                  ? (_examSubmitted ? '실전 모의고사 다시 응시하기' : '모의고사 최종 채점하기')
                  : '다음 문제로 이동 (${qIdx + 1}/${questions.length})',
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
    );
  }
}
