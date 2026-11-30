import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/api_post.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  // Get posts from the API.
  Future<List<ApiPost>> getPosts() async {
    final url = Uri.parse('$_baseUrl/posts');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = jsonDecode(response.body);

      return jsonData.map((post) => ApiPost.fromJson(post)).toList();
    } else {
      throw Exception(
        'Failed to load posts. Status code: ${response.statusCode}',
      );
    }
  }

  // Send a new post to the API.
  Future<ApiPost> createPost({
    required String title,
    required String body,
  }) async {
    final url = Uri.parse('$_baseUrl/posts');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'title': title, 'body': body, 'userId': 1}),
    );

    if (response.statusCode == 201) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);

      return ApiPost.fromJson(jsonData);
    } else {
      throw Exception(
        'Failed to create post. Status code: ${response.statusCode}',
      );
    }
  }
}
