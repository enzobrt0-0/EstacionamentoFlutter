# Estacionamento Flutter (consumo de API REST)

Aplicativo Flutter que gerencia veículos de um estacionamento consumindo uma API REST
(CRUD completo sobre o recurso `veiculo`).

Campos: **Placa** (String), **Modelo** (String) e **Vaga** (int). O `id` é gerado pela API
e preservado nas edições e exclusões.

## URL-base utilizada

| Ambiente | URL |
|---|---|
| Emulador Android | `http://10.0.2.2:3000/veiculos` |
| iOS (simulador) | `http://localhost:3000/veiculos` |
| Dispositivo físico | troque pelo IP do computador que roda a API, ex.: `http://192.168.0.10:3000/veiculos` |

A URL é definida em `lib/services/veiculo_service.dart` (getter `baseUrl`).

## Endpoints consumidos

- `GET /veiculos` – lista os veículos
- `POST /veiculos` – cadastra (`{"placa": "...", "modelo": "...", "vaga": 12}`)
- `PUT /veiculos/:id` – atualiza
- `DELETE /veiculos/:id` – remove

## Como executar

1. Deixe a API do professor rodando em `localhost:3000`.
2. No terminal, dentro da pasta do projeto:

```
flutter pub get
flutter run
```

## Estrutura

- `lib/main.dart` – tela de listagem (GET), exclusão com confirmação (DELETE) e tratamento de erros
- `lib/cadastro_veiculo_page.dart` – formulário de cadastro (POST) e edição (PUT), com validação
- `lib/models/veiculo.dart` – modelo `Veiculo`
- `lib/services/veiculo_service.dart` – chamadas HTTP à API
