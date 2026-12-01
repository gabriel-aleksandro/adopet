import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/animal.dart';

class AnimalImageException implements Exception {
  final String message;
  AnimalImageException(this.message);

  @override
  String toString() => message;
}

class AnimalImageDataProvider {
  final http.Client _client;

  AnimalImageDataProvider({http.Client? client}) : _client = client ?? http.Client();

  Future<String> fetchRandomImage(Species species) async {
    final uri = species == Species.dog
        ? Uri.parse('https://dog.ceo/api/breeds/image/random')
        : Uri.parse('https://api.thecatapi.com/v1/images/search');

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw AnimalImageException('Falha ao buscar imagem (HTTP ${response.statusCode})');
    }

    final body = jsonDecode(response.body);
    if (species == Species.dog) {
      final url = body['message'];
      if (url is! String) {
        throw AnimalImageException('Resposta inesperada da API de cães');
      }
      return url;
    }

    if (body is! List || body.isEmpty) {
      throw AnimalImageException('Resposta inesperada da API de gatos');
    }
    final url = (body.first as Map<String, dynamic>)['url'];
    if (url is! String) {
      throw AnimalImageException('Resposta inesperada da API de gatos');
    }
    return url;
  }
}
