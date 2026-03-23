import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/trip_input.dart';


class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    print("API KEY: $apiKey");
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY is missing in .env file');
    }
    
    _model = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.9,
        topP: 0.95,
        maxOutputTokens: 8192,
      ),
    );
  }

  String _buildPrompt(TripInput input) {
    return '''
You are TripGenie AI, an expert travel planner. Generate a detailed, personalized travel plan based on the following user preferences:

**Destination:** ${input.destination}
**Duration:** ${input.days} ${input.days == 1 ? 'day' : 'days'}
**Budget:** ₹${input.budget.toInt()} (Indian Rupees)
**Travel Type:** ${input.travelType}

Generate a comprehensive travel plan in the following strict JSON format. All amounts must be in Indian Rupees (₹). Make sure the budget breakdown adds up close to the total budget provided.

{
  "destination": "Full destination name",
  "days": ${input.days},
  "travel_type": "${input.travelType}",
  "hero_image_query": "A short search query for a beautiful landscape photo of the destination",
  "budget": {
    "total": <total budget number>,
    "accommodation": <accommodation cost number>,
    "travel": <travel/transport cost number>,
    "food": <food cost number>,
    "activities": <activities/sightseeing cost number>,
    "currency": "₹"
  },
  "itinerary": [
    {
      "day_number": 1,
      "title": "Short catchy title for the day",
      "description": "Detailed description of what to do this day (2-3 sentences, vivid and exciting)",
      "activities": [
        {"icon": "material_icon_name", "label": "Activity or place name"},
        {"icon": "material_icon_name", "label": "Another activity"}
      ]
    }
  ],
  "food_recommendations": [
    {
      "name": "Dish or food experience name",
      "description": "Short appetizing description",
      "icon": "material_icon_name_for_food_type"
    }
  ]
}

RULES:
- Generate exactly ${input.days} day(s) in the itinerary
- Generate exactly 3 food recommendations
- Each day should have 2-3 activity chips
- Use valid Material Symbols icon names (e.g., hotel, restaurant, hiking, sailing, photo_camera, museum, local_bar, local_cafe, temple_buddhist, mosque, church, shopping_bag, spa, pool, train, flight, directions_car, directions_bus)
- For food icons use: restaurant, bakery_dining, local_bar, local_cafe, local_pizza, ramen_dining, lunch_dining, dinner_dining, icecream, cake, local_dining
- Make descriptions vivid, specific to the destination, and exciting
- Budget should be realistic for the destination and travel type
- Tailor recommendations for ${input.travelType} travelers
- All monetary values must be numbers (not strings)
- Return ONLY the JSON object, no markdown or explanations
''';
  }

  Future<Map<String, dynamic>> generateTripPlan(TripInput input) async {
    try {
      final prompt = _buildPrompt(input);
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      final text = response.text;
      if (text == null || text.isEmpty) {
        throw Exception('Empty response from AI');
      }

      // Clean up response - remove markdown code blocks if present
      String cleanJson = text.trim();
      if (cleanJson.startsWith('```json')) {
        cleanJson = cleanJson.substring(7);
      } else if (cleanJson.startsWith('```')) {
        cleanJson = cleanJson.substring(3);
      }
      if (cleanJson.endsWith('```')) {
        cleanJson = cleanJson.substring(0, cleanJson.length - 3);
      }
      cleanJson = cleanJson.trim();

      return jsonDecode(cleanJson) as Map<String, dynamic>;
    } on GenerativeAIException catch (e) {
      print("API ERROR: $e");
      throw Exception('AI generation failed: ${e.message}');
    } on FormatException catch (e) {
      print("API ERROR: $e");
      throw Exception('Failed to parse AI response: ${e.message}');
    } catch (e) {
      print("API ERROR: $e");
      throw Exception('Failed to generate plan: $e');
    }
  }
}
