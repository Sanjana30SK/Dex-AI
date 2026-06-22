import 'dart:convert';
import 'package:flutter/services.dart';

class KnowledgeService {
  Future<List<dynamic>> loadKnowledge() async {
    final jsonString = await rootBundle.loadString(
      'assets/data/knowledge_base.json',
    );

    return json.decode(jsonString);
  }

  Future<String?> searchAnswer(String question) async {
    final data = await loadKnowledge();

    final input = question.toLowerCase().trim();

    int bestScore = -1;
    String? bestAnswer;

    final words = input.split(RegExp(r'\s+'));

    for (final item in data) {
      int score = 0;

      final category = (item["category"] ?? "").toString().toLowerCase();

      final q = (item["question"] ?? "").toString().toLowerCase();

      final answer = (item["answer"] ?? "").toString().toLowerCase();

      final keywords = List<String>.from(item["keywords"] ?? []);

      // Exact question
      if (q == input) {
        score += 100;
      }

      // Keyword matches
      for (final keyword in keywords) {
        final k = keyword.toLowerCase();

        if (input.contains(k)) {
          score += 20;
        }
      }

      // Category match
      if (input.contains(category)) {
        score += 10;
      }

      // Word matching
      for (final word in words) {
        if (word.length < 3) continue;

        if (q.contains(word)) {
          score += 5;
        }

        if (answer.contains(word)) {
          score += 2;
        }
      }

      if (score > bestScore) {
        bestScore = score;
        bestAnswer = item["answer"];
      }
    }

    if (bestScore <= 0) {
      return null;
    }

    return bestAnswer;
  }

  Future<List<String>> getSuggestions(String question) async {
    final data = await loadKnowledge();

    final input = question.toLowerCase();

    final List<String> suggestions = [];

    for (final item in data) {
      final keywords = List<String>.from(item["keywords"] ?? []);

      bool match = false;

      for (final keyword in keywords) {
        if (input.contains(keyword.toLowerCase())) {
          match = true;
          break;
        }
      }

      if (match) {
        suggestions.add(item["question"].toString());
      }

      if (suggestions.length >= 5) {
        break;
      }
    }

    // Fallback suggestions
    if (suggestions.isEmpty) {
      for (final item in data.take(5)) {
        suggestions.add(item["question"].toString());
      }
    }

    return suggestions;
  }
}
