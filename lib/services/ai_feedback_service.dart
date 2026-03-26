import 'dart:convert';

import 'package:http/http.dart' as http;
import 'custom_feedback_map.dart';

class AiFeedbackService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _model = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'text-bison-001',
  );

  static bool get isConfigured => _apiKey.isNotEmpty;

  static Future<String?> generateMcqFeedback({
    required String questionId,
    required String question,
    required List<String> options,
    required int selectedIndex,
    required int correctIndex,
    required bool isCorrect,
    required String topic,
  }) async {
    // First, check if we have custom feedback for this question and option
    if (CustomFeedbackMap.hasFeedback(questionId, selectedIndex)) {
      final customFeedback = CustomFeedbackMap.getFeedback(questionId, selectedIndex);
      print('[AI_FEEDBACK] Using custom feedback for question: $questionId');
      return customFeedback;
    }

    final selectedOption =
        selectedIndex >= 0 && selectedIndex < options.length ? options[selectedIndex] : '';
    final correctOption =
        correctIndex >= 0 && correctIndex < options.length ? options[correctIndex] : '';

    print('[AI_FEEDBACK] Generating feedback for question: "$question"');
    print('[AI_FEEDBACK] Selected: "$selectedOption" (index $selectedIndex)');
    print('[AI_FEEDBACK] Correct: "$correctOption" (index $correctIndex)');
    print('[AI_FEEDBACK] Topic: $topic');

    if (!isConfigured) {
      print('[AI_FEEDBACK] API key not configured, using fallback');
      return _fallbackExplanation(
        selectedOption: selectedOption,
        correctOption: correctOption,
        isCorrect: isCorrect,
        topic: topic,
      );
    }

    final endpoint = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey',
    );

    final prompt = '''
Act as a tutor explaining why an MCQ answer is right or wrong.

QUESTION: $question

YOUR ANSWER: "$selectedOption" - This is ${isCorrect ? 'CORRECT ✓' : 'WRONG ✗'}

CORRECT ANSWER: "$correctOption"

Explain in 2-3 sentences:
1. Why is ${isCorrect ? '"$selectedOption"' : '"$selectedOption"'} ${isCorrect ? 'the right answer' : 'not the best choice'}?
2. Why is "$correctOption" the correct answer?

Keep it simple. No lists, no bullet points. Just plain explanation.
Focus on the concept in "$topic" area.
''';
    print('[AI_FEEDBACK] Sending prompt to Gemini API...');

    try {
      final response = await http
          .post(
            endpoint,
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt},
                  ],
                },
              ],
              'generationConfig': {
                'temperature': 0.7,
                'maxOutputTokens': 200,
              },
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        print('[AI_FEEDBACK] API Error: HTTP ${response.statusCode}');
        print('[AI_FEEDBACK] Response body: ${response.body}');
        return _fallbackExplanation(
          selectedOption: selectedOption,
          correctOption: correctOption,
          isCorrect: isCorrect,
          topic: topic,
        );
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = payload['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        print('[AI_FEEDBACK] No candidates in API response');
        return _fallbackExplanation(
          selectedOption: selectedOption,
          correctOption: correctOption,
          isCorrect: isCorrect,
          topic: topic,
        );
      }

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) {
        print('[AI_FEEDBACK] No parts in API response');
        return _fallbackExplanation(
          selectedOption: selectedOption,
          correctOption: correctOption,
          isCorrect: isCorrect,
          topic: topic,
        );
      }

      final text = parts.first['text']?.toString().trim();
      if (text == null || text.isEmpty) {
        print('[AI_FEEDBACK] Empty text in API response');
        return _fallbackExplanation(
          selectedOption: selectedOption,
          correctOption: correctOption,
          isCorrect: isCorrect,
          topic: topic,
        );
      }

      print('[AI_FEEDBACK] Raw API Response: $text');
      
      // Accept any response from API that is substantive (not too short)
      // Just use API response if it's longer than 60 characters and mentions reasoning
      if (text.length > 60 && (text.toLowerCase().contains('because') || 
          text.toLowerCase().contains('reason') || 
          text.toLowerCase().contains('explain'))) {
        print('[AI_FEEDBACK] ✓ Using API response (substantive feedback)');
        return text;
      }

      print('[AI_FEEDBACK] Response too short or lacks reasoning: "${text.substring(0, 60)}..."');
      return _fallbackExplanation(
        selectedOption: selectedOption,
        correctOption: correctOption,
        isCorrect: isCorrect,
        topic: topic,
      );
    } catch (e) {
      print('[AI_FEEDBACK] Exception during API call: $e');
      return _fallbackExplanation(
        selectedOption: selectedOption,
        correctOption: correctOption,
        isCorrect: isCorrect,
        topic: topic,
      );
    }
  }

  static String _fallbackExplanation({
    required String selectedOption,
    required String correctOption,
    required bool isCorrect,
    required String topic,
  }) {
    if (isCorrect) {
      return '✓ Correct! Your answer "$selectedOption" is right. In $topic, this concept is fundamental because it fits the core principles we learned. Keep building on this understanding - you\'re on the right track with $topic.';
    }

    return '✗ Not quite. You selected "$selectedOption", but the correct answer is "$correctOption". The key difference is that "$correctOption" better matches the definition and principles of $topic. Remember to focus on the exact wording in questions when studying $topic - each word matters!';
  }
}
