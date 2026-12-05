class Veiculo {
    final String? id; // gerado pela API (preservado em edições)
    final String placa;
    final String modelo;
    final int vaga;

    Veiculo({
        this.id,
        required this.placa,
        required this.modelo,
        required this.vaga,
    });

    // Converte o JSON recebido da API em um Veiculo
    factory Veiculo.fromJson(Map<String, dynamic> json) {
        return Veiculo(
            id: json['id']?.toString(),
            placa: json['placa']?.toString() ?? '',
            modelo: json['modelo']?.toString() ?? '',
            vaga: int.tryParse(json['vaga']?.toString() ?? '') ?? 0,
        );
    }

    // Corpo enviado em POST e PUT: {"placa": "...", "modelo": "...", "vaga": 12}
    Map<String, dynamic> toJson() {
        return {
            'placa': placa,
            'modelo': modelo,
            'vaga': vaga,
        };
    }
}
