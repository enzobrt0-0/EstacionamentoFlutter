import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/veiculo.dart';

class VeiculoService {

    // Emulador Android: 10.0.2.2 | iOS (simulador): localhost
    // Em dispositivo físico, troque pelo IP do computador que roda a API.
    static String get baseUrl {
        final host = (!kIsWeb && Platform.isAndroid) ? '10.0.2.2' : 'localhost';
        return 'http://$host:3000/veiculos';
    }

    static const _headers = {'Content-Type': 'application/json'};
    static const _timeout = Duration(seconds: 10);

    static bool _ok(http.Response r) => r.statusCode >= 200 && r.statusCode < 300;

    // GET /veiculos
    static Future<List<Veiculo>> listar() async {
        final response = await http.get(Uri.parse(baseUrl)).timeout(_timeout);
        if (!_ok(response)) {
            throw Exception('Erro ao listar (status ${response.statusCode})');
        }

        final dados = jsonDecode(response.body);
        List lista = [];
        if (dados is List) {
            lista = dados;
        } else if (dados is Map) {
            // caso a API devolva a lista dentro de um objeto (ex.: {"response": [...]})
            for (final valor in dados.values) {
                if (valor is List) {
                    lista = valor;
                    break;
                }
            }
        }

        return lista
            .map((item) => Veiculo.fromJson(Map<String, dynamic>.from(item)))
            .toList();
    }

    // POST /veiculos
    static Future<void> cadastrar(Veiculo veiculo) async {
        final response = await http
            .post(
                Uri.parse(baseUrl),
                headers: _headers,
                body: jsonEncode(veiculo.toJson()),
            )
            .timeout(_timeout);
        if (!_ok(response)) {
            throw Exception('Erro ao cadastrar (status ${response.statusCode})');
        }
    }

    // PUT /veiculos/:id
    static Future<void> atualizar(Veiculo veiculo) async {
        final response = await http
            .put(
                Uri.parse('$baseUrl/${veiculo.id}'),
                headers: _headers,
                body: jsonEncode(veiculo.toJson()),
            )
            .timeout(_timeout);
        if (!_ok(response)) {
            throw Exception('Erro ao atualizar (status ${response.statusCode})');
        }
    }

    // DELETE /veiculos/:id
    static Future<void> excluir(String id) async {
        final response = await http
            .delete(Uri.parse('$baseUrl/$id'))
            .timeout(_timeout);
        if (!_ok(response)) {
            throw Exception('Erro ao excluir (status ${response.statusCode})');
        }
    }
}
