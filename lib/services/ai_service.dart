import 'dart:convert';
import 'package:http/http.dart' as http;

import '../logic/cubits/user/user_cubit.dart';

class AIService {
  AIService({UserCubit? userCubit}) : _userCubit = userCubit;

  final UserCubit? _userCubit;
  static const String _token =
      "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";
  static const String _endpoint = "https://models.github.ai/inference";
  static const String _model = "openai/gpt-4.1";

  // Supported languages for translation
  static const List<String> supportedLanguages = [
    'Arabic',
    'French',
    'Spanish',
    'German',
    'Italian',
    'Portuguese',
    'Russian',
    'Chinese',
    'Japanese',
    'Korean',
    'Hindi',
    'Turkish',
    'Dutch',
    'Polish',
    'Swedish',
    'Norwegian',
    'Danish',
    'Finnish',
    'Greek',
    'Hebrew',
  ];

  Future<T> _withUsageGuard<T>(Future<T> Function() action) async {
    if (_userCubit != null) {
      final allowed = await _userCubit.consumeAiCredit();
      if (!allowed) {
        throw Exception(
          _userCubit.state.message ??
              'AI limit reached. Upgrade your plan to continue.',
        );
      }
    }
    return action();
  }

  Future<String> summarizeEmail(String emailContent) async {
    return _withUsageGuard(() async {
      try {
        final truncatedContent = _truncateContent(emailContent, 2000);

        final prompt =
            '''Please provide a concise summary of the following email. Focus on the main points and key information:

Email Content:
$truncatedContent

Provide a clear, bullet-point summary.''';

        final result = await _callAIWithFallback(prompt, 'summary');
        return result;
      } catch (e) {
        print('Error summarizing email: $e');
        return _generateFallbackSummary(emailContent);
      }
    });
  }

  Future<String> translateText(String content, String targetLanguage) async {
    return _withUsageGuard(() async {
      try {
        final truncatedContent = _truncateContent(content, 2000);

        final prompt =
            '''Translate the following text to $targetLanguage. Keep the meaning accurate and maintain proper grammar in $targetLanguage:

Text:
$truncatedContent
nice now evrything is working perfectly in the app 

now let
Provide ONLY the $targetLanguage translation, nothing else.''';

        final result = await _callAIWithFallback(prompt, 'translation');
        return result;
      } catch (e) {
        print('Error translating text: $e');
        return _generateFallbackTranslation(content, targetLanguage);
      }
    });
  }

  Future<String> generateReply(String subject, String emailBody) async {
    return _withUsageGuard(() async {
      try {
        final truncatedContent = _truncateContent(emailBody, 2000);

        // Detect the language of the original email
        final languageDetectionPrompt =
            '''Detect the primary language of this email. Reply with ONLY the language name (e.g., "English", "French", "Arabic", "Spanish", etc.):

$truncatedContent''';

        String detectedLanguage = 'English'; // Default

        try {
          detectedLanguage = await _callGitHubAI(languageDetectionPrompt);
          detectedLanguage = detectedLanguage.trim();
          print('🌍 Detected language: $detectedLanguage');
        } catch (e) {
          print('⚠️ Language detection failed, using English as default: $e');
        }

        final prompt =
            '''Based on the following email, generate a professional and appropriate reply in $detectedLanguage language:

Subject: $subject
Email Body:
$truncatedContent

Important: Write the reply in $detectedLanguage language (the same language as the original email). The reply should be professional, courteous, and address the main points of the email.

Professional Reply in $detectedLanguage:''';

        final result = await _callAIWithFallback(prompt, 'reply');
        return result;
      } catch (e) {
        print('Error generating reply: $e');
        return _generateFallbackReply(subject);
      }
    });
  }

  Future<String> _callAIWithFallback(String prompt, String operation) async {
    try {
      // Try GitHub AI first
      return await _callGitHubAI(prompt);
    } catch (e) {
      print('GitHub AI failed for $operation: $e');

      // Fallback to local generation
      return _generateLocalFallback(prompt, operation);
    }
  }

  Future<String> _callGitHubAI(String prompt) async {
    try {
      print('🔄 Calling GitHub AI with prompt length: ${prompt.length}');

      final response = await http
          .post(
            Uri.parse('$_endpoint/v1/chat/completions'),
            headers: {
              'Authorization': 'Bearer $_token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'messages': [
                {
                  'role': 'system',
                  'content':
                      'You are a helpful AI assistant. Provide clear, concise, and accurate responses.',
                },
                {'role': 'user', 'content': prompt},
              ],
              'model': _model,
              'max_tokens': 1500,
              'temperature': 0.7,
            }),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception('Request timed out after 30 seconds');
            },
          );

      print('🤖 AI Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🤖 Full AI Response Structure: ${data.keys}');

        String? content;

        // Try multiple response structures
        try {
          // Structure 1: Standard OpenAI format
          if (data['choices'] != null &&
              data['choices'] is List &&
              (data['choices'] as List).isNotEmpty) {
            final choice = data['choices'][0];

            // Try message.content
            if (choice['message'] != null &&
                choice['message']['content'] != null) {
              content = choice['message']['content'].toString().trim();
            }
            // Try direct text field
            else if (choice['text'] != null) {
              content = choice['text'].toString().trim();
            }
            // Try delta.content (streaming format)
            else if (choice['delta'] != null &&
                choice['delta']['content'] != null) {
              content = choice['delta']['content'].toString().trim();
            }
          }

          // Structure 2: Direct content field
          if ((content == null || content.isEmpty) && data['content'] != null) {
            content = data['content'].toString().trim();
          }

          // Structure 3: Result field
          if ((content == null || content.isEmpty) && data['result'] != null) {
            content = data['result'].toString().trim();
          }

          // Structure 4: Response field
          if ((content == null || content.isEmpty) &&
              data['response'] != null) {
            content = data['response'].toString().trim();
          }

          // Structure 5: Text field
          if ((content == null || content.isEmpty) && data['text'] != null) {
            content = data['text'].toString().trim();
          }
        } catch (parseError) {
          print('❌ Error parsing response structure: $parseError');
        }

        if (content != null && content.isNotEmpty) {
          print(
            '✅ AI Response Content (${content.length} chars): ${content.substring(0, content.length > 100 ? 100 : content.length)}...',
          );
          return content;
        } else {
          print('❌ No content found in AI response');
          print('📄 Full response body: ${response.body}');
          throw Exception(
            'Empty or invalid response from AI. Response keys: ${data.keys}',
          );
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please check your API token.');
      } else if (response.statusCode == 429) {
        throw Exception(
          'Rate limit exceeded. Please try again in a few moments.',
        );
      } else if (response.statusCode == 503) {
        throw Exception(
          'AI service is temporarily unavailable. Please try again later.',
        );
      } else {
        final errorBody = response.body;
        print('❌ API Error Response: $errorBody');
        throw Exception(
          'AI service error (${response.statusCode}): ${errorBody.length > 200 ? errorBody.substring(0, 200) : errorBody}',
        );
      }
    } on http.ClientException catch (e) {
      print('❌ Network error: $e');
      throw Exception(
        'Network error: Unable to connect to AI service. Please check your internet connection.',
      );
    } catch (e) {
      print('❌ GitHub AI call failed: $e');
      rethrow;
    }
  }

  String _generateLocalFallback(String prompt, String operation) {
    switch (operation) {
      case 'summary':
        return _generateFallbackSummary(prompt);
      case 'translation':
        return _generateFallbackTranslation(prompt, 'Arabic');
      case 'reply':
        return _generateFallbackReply('Sender');
      default:
        return 'Unable to generate content at the moment.\n\nThe AI service is currently unavailable. Please try again later.\n\nIf the problem persists, please check:\n• Your internet connection\n• API token validity\n• Service status';
    }
  }

  String _generateFallbackSummary(String content) {
    final sentences = content
        .split(RegExp(r'[.!?]+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    if (sentences.length > 3) {
      return '''**📝 Summary (Offline Mode)**

${sentences.take(3).map((s) => '• ${s.trim()}').join('\n')}

*Note: Full AI summary is currently unavailable. This is a basic extraction of the first few sentences.*

**Original length:** ${content.length} characters
**Summary length:** ${sentences.take(3).join('. ').length} characters''';
    }

    return '''**📝 Summary (Offline Mode)**

${content.substring(0, content.length > 300 ? 300 : content.length)}${content.length > 300 ? '...' : ''}

*Note: AI service is currently unavailable. Showing original content.*''';
  }

  String _generateFallbackTranslation(String content, String targetLanguage) {
    final shortContent = _truncateContent(content, 200);

    if (targetLanguage == 'Arabic') {
      return '''**الترجمة (وضع عدم الاتصال)**

عذراً، خدمة الترجمة الآلية غير متاحة حالياً.

**النص الأصلي:**
$shortContent

---

*ملاحظة: خدمة الترجمة الآلية غير متوفرة حالياً. يرجى المحاولة مرة أخرى لاحقاً.*

**طول النص الأصلي:** ${content.length} حرف''';
    } else if (targetLanguage == 'French') {
      return '''**Traduction (Mode Hors Ligne)**

Désolé, le service de traduction automatique n'est pas disponible actuellement.

**Texte original:**
$shortContent

---

*Note: Le service de traduction automatique n'est pas disponible actuellement. Veuillez réessayer plus tard.*

**Longueur du texte original:** ${content.length} caractères''';
    } else if (targetLanguage == 'Spanish') {
      return '''**Traducción (Modo Sin Conexión)**

Lo siento, el servicio de traducción automática no está disponible actualmente.

**Texto original:**
$shortContent

---

*Nota: El servicio de traducción automática no está disponible actualmente. Por favor, inténtelo de nuevo más tarde.*

**Longitud del texto original:** ${content.length} caracteres''';
    } else {
      return '''**Translation (Offline Mode)**

Sorry, the automatic translation service is currently unavailable.

**Original text:**
$shortContent

---

*Note: Automatic translation service is currently unavailable. Please try again later.*

**Original text length:** ${content.length} characters''';
    }
  }

  String _generateFallbackReply(String sender) {
    final now = DateTime.now();
    final formattedDate = '${now.day}/${now.month}/${now.year}';

    return '''Dear $sender,

Thank you for your email dated $formattedDate.

I have received your message and wanted to acknowledge receipt. I will review the contents carefully and provide you with a detailed response as soon as possible.

If your matter is urgent, please feel free to follow up with me directly.

Best regards

---

**Note:** This is an automated template response. AI reply generation is currently unavailable. Please personalize this message before sending.''';
  }

  String _truncateContent(String content, int maxLength) {
    if (content.length <= maxLength) return content;

    // Try to truncate at a sentence boundary
    final truncated = content.substring(0, maxLength);
    final lastPeriod = truncated.lastIndexOf('.');
    final lastQuestion = truncated.lastIndexOf('?');
    final lastExclamation = truncated.lastIndexOf('!');

    final lastSentenceEnd = [
      lastPeriod,
      lastQuestion,
      lastExclamation,
    ].reduce((a, b) => a > b ? a : b);

    if (lastSentenceEnd > maxLength * 0.7) {
      return content.substring(0, lastSentenceEnd + 1) +
          '\n\n[Content truncated for processing...]';
    }

    return truncated + '...\n\n[Content truncated for processing...]';
  }
}
