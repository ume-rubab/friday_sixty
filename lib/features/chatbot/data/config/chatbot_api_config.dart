/// Chatbot API Configuration
/// 
/// ⚠️ IMPORTANT: Yahan apni Gemini API key add karein
/// 
/// Steps:
/// 1. Google AI Studio (https://makersuite.google.com/app/apikey) se API key generate karein
/// 2. Neeche wali line mein API key paste karein
/// 3. File save karein
/// 
/// Example:
/// static const String geminiApiKey = 'AIzaSyAbCdEfGhIjKlMnOpQrStUvWxYz1234567';
class ChatbotApiConfig {
  // ⬇️ YAHAN APNI API KEY ADD KAREIN ⬇️
  static const String geminiApiKey = 'AIzaSyBFv7yrQnqjB7x4lbQW1K2ruYzfF94YmSI';
  
  /// Check if API key is configured
  static bool get isApiKeyConfigured {
    return geminiApiKey.isNotEmpty && 
           geminiApiKey != 'YOUR_GEMINI_API_KEY_HERE' &&
           geminiApiKey.length > 20 &&
           geminiApiKey.startsWith('AIza'); // Gemini API keys start with 'AIza'
  }
}


