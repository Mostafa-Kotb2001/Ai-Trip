import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:train_schedule/model/repo.dart';

class RepoApi {
  Future<List<Repo>> getRepoApi(String owner, String repoId) async {
    try {
      String baseUri = 'https://api.github.com/repos/$owner/$repoId/releases/latest';
      final response = await http.get(Uri.parse(baseUri));

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Response Data: $responseData');

        if (responseData is Map<String, dynamic>) {
          return [Repo.fromJson(responseData)];
        } else {
          throw Exception('Invalid response format. Expected a map.');
        }
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
      throw Exception('Failed to fetch repository data. Error: $error');
    }
  }
}
