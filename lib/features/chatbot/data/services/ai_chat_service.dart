import 'package:google_generative_ai/google_generative_ai.dart';
import '../config/chatbot_prompt_config.dart';
import '../config/chatbot_api_config.dart';

/// AI Chat Service using Google Gemini API
/// 
/// This service handles:
/// - Initializing Gemini model
/// - Sending prompts with child data context
/// - Streaming responses for real-time chat
class AIChatService {
  GenerativeModel? _model;
  bool _initialized = false;

  /// Initialize AI service with API key from config
  void initialize({String? apiKey}) {
    if (_initialized && _model != null) {
      print('⚠️ [AIChatService] Already initialized');
      return;
    }

    // Use provided API key or get from config
    final key = apiKey ?? ChatbotApiConfig.geminiApiKey;
    
    if (key.isEmpty || key == 'YOUR_GEMINI_API_KEY_HERE') {
      print('❌ [AIChatService] API key not configured. Please add it in chatbot_api_config.dart');
      _initialized = false;
      return;
    }

    try {
      // Validate API key format
      if (!key.startsWith('AIza')) {
        print('❌ [AIChatService] Invalid API key format. Gemini keys start with "AIza"');
        _initialized = false;
        return;
      }

      // Model name - Flutter package uses different format than backend
      // Backend uses: models/gemini-2.5-flash (with models/ prefix)
      // Flutter package might need: gemini-2.5-flash (without prefix)
      // Try the latest model first
      _model = GenerativeModel(
        model: 'gemini-2.5-flash', // Latest model (without models/ prefix for Flutter)
        apiKey: key,
      );
      print('✅ [AIChatService] Model initialized: gemini-2.5-flash');
      _initialized = true;
      print('✅ [AIChatService] Initialized successfully with API key: ${key.substring(0, 10)}...');
    } catch (e, stackTrace) {
      print('❌ [AIChatService] Error initializing: $e');
      print('❌ [AIChatService] Stack trace: $stackTrace');
      _initialized = false;
    }
  }

  /// Ask AI with child data context
  /// 
  /// [prompt] - User's question/message
  /// [childData] - Complete child data from Firebase (optional)
  Future<String> askAI({
    required String prompt,
    Map<String, dynamic>? childData,
  }) async {
    if (!_initialized || _model == null) {
      return 'AI service is not initialized. Please configure the API key.';
    }

    try {
      print('🤖 [AIChatService] Generating response...');

      // Build context with child data using config
      String context = ChatbotPromptConfig.buildChildDataContext(childData);
      
      final input = """
${ChatbotPromptConfig.systemPrompt}

Child's Full Firebase Data:

${childData != null ? childData.toString() : 'No child data available.'}

${context.isNotEmpty ? '\n=== FORMATTED DATA SUMMARY ===\n$context\n' : ''}

Parent Question:

$prompt

Your response:
""";

      final response = await _model!.generateContent([Content.text(input)]);
      final text = response.text ?? 'No response generated.';

      print('✅ [AIChatService] Response generated');
      return text;
    } catch (e, stackTrace) {
      print('❌ [AIChatService] Error generating response: $e');
      print('❌ [AIChatService] Stack trace: $stackTrace');
      
      // More specific error messages
      if (e.toString().contains('API_KEY') || e.toString().contains('apiKey')) {
        return 'API key error. Please check your Gemini API key configuration.';
      } else if (e.toString().contains('network') || e.toString().contains('Network')) {
        return 'Network error. Please check your internet connection and try again.';
      } else if (e.toString().contains('quota') || e.toString().contains('Quota')) {
        return 'API quota exceeded. Please check your Gemini API quota.';
      } else {
        return 'Sorry, I encountered an error: ${e.toString().length > 100 ? e.toString().substring(0, 100) + "..." : e.toString()}. Please try again.';
      }
    }
  }

  /// Stream AI response for real-time typing effect
  Stream<String> askAIStream({
    required String prompt,
    Map<String, dynamic>? childData,
  }) async* {
    if (!_initialized || _model == null) {
      yield 'AI service is not initialized. Please configure the API key.';
      return;
    }

    try {
      String context = ChatbotPromptConfig.buildChildDataContext(childData);
      
      final input = """
${ChatbotPromptConfig.systemPrompt}

Child's Full Firebase Data:

${childData != null ? childData.toString() : 'No child data available.'}

${context.isNotEmpty ? '\n=== FORMATTED DATA SUMMARY ===\n$context\n' : ''}

Parent Question:

$prompt

Your response:
""";

      final responseStream = _model!.generateContentStream([Content.text(input)]);
      
      await for (final chunk in responseStream) {
        final text = chunk.text;
        if (text != null && text.isNotEmpty) {
          yield text;
        }
      }
    } catch (e, stackTrace) {
      print('❌ [AIChatService] Error streaming response: $e');
      print('❌ [AIChatService] Stack trace: $stackTrace');
      
      // More specific error messages
      if (e.toString().contains('API_KEY') || e.toString().contains('apiKey')) {
        yield 'API key error. Please check your Gemini API key configuration.';
      } else if (e.toString().contains('network') || e.toString().contains('Network')) {
        yield 'Network error. Please check your internet connection and try again.';
      } else if (e.toString().contains('quota') || e.toString().contains('Quota')) {
        yield 'API quota exceeded. Please check your Gemini API quota.';
      } else {
        final errorMsg = e.toString();
        yield 'Sorry, I encountered an error: ${errorMsg.length > 100 ? errorMsg.substring(0, 100) + "..." : errorMsg}. Please try again.';
      }
    }
  }

}

