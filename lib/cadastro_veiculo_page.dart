import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/veiculo.dart';

class CadastroVeiculoPage extends StatefulWidget {
    // Se vier um veículo, é edição; se for null, é cadastro novo
    final Veiculo? veiculo;
    const CadastroVeiculoPage({super.key, this.veiculo});

    @override
    State<CadastroVeiculoPage> createState() {
        return _CadastroVeiculoPageState();
    }
}

class _CadastroVeiculoPageState extends State<CadastroVeiculoPage> {

    final placaController = TextEditingController();
    final modeloController = TextEditingController();
    final vagaController = TextEditingController();

    @override
    void initState() {
        super.initState();
        if (widget.veiculo != null) {
            placaController.text = widget.veiculo!.placa;
            modeloController.text = widget.veiculo!.modelo;
            vagaController.text = widget.veiculo!.vaga.toString();
        }
    }

    @override
    void dispose() {
        placaController.dispose();
        modeloController.dispose();
        vagaController.dispose();
        super.dispose();
    }

    void _salvar() {
        final placa = placaController.text.trim();
        final modelo = modeloController.text.trim();
        final vagaTexto = vagaController.text.trim();

        // VALIDAÇÃO: campos vazios ou só com espaços
        if (placa.isEmpty || modelo.isEmpty || vagaTexto.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Atenção! Todos os campos são obrigatórios!'),
                ),
            );
            return;
        }

        // VALIDAÇÃO: vaga precisa ser número inteiro
        final vaga = int.tryParse(vagaTexto);
        if (vaga == null) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('A vaga deve ser um número inteiro!'),
                ),
            );
            return;
        }

        // Mantém o id ao editar (o id é gerado pela API)
        Navigator.pop(
            context,
            Veiculo(
                id: widget.veiculo?.id,
                placa: placa,
                modelo: modelo,
                vaga: vaga,
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                centerTitle: true,
                title: Text(widget.veiculo == null ? 'Cadastro de Veículo' : 'Editar Veículo'),
            ),
            body: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                    children: [

                        TextField(
                            controller: placaController,
                            decoration: const InputDecoration(
                                labelText: 'Placa',
                                border: OutlineInputBorder(),
                            ),
                        ),

                        const SizedBox(height: 16.0),
                        TextField(
                            controller: modeloController,
                            decoration: const InputDecoration(
                                labelText: 'Modelo',
                                border: OutlineInputBorder(),
                            ),
                        ),

                        const SizedBox(height: 16.0),
                        TextField(
                            controller: vagaController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(
                                labelText: 'Vaga',
                                border: OutlineInputBorder(),
                            ),
                        ),

                        const SizedBox(height: 16.0),
                        ElevatedButton(
                            onPressed: _salvar,
                            child: const Text('Salvar'),
                        ),

                    ],
                ),
            ),
        );
    }
}
