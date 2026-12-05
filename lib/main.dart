import 'package:flutter/material.dart';
import 'cadastro_veiculo_page.dart';
import 'models/veiculo.dart';
import 'services/veiculo_service.dart';

void main() {
    runApp(const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: EstacionamentoPage(),
    ));
}

class EstacionamentoPage extends StatefulWidget {
    const EstacionamentoPage({super.key});

    @override
    State<EstacionamentoPage> createState() {
        return _EstacionamentoPageState();
    }
}

class _EstacionamentoPageState extends State<EstacionamentoPage> {

    List<Veiculo> veiculos = [];
    bool carregando = true;
    String? erro;

    @override
    void initState() {
        super.initState();
        _carregar();
    }

    void _mostrarMensagem(String mensagem) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(mensagem)),
        );
    }

    // GET: busca a lista na API e atualiza a tela
    Future<void> _carregar() async {
        setState(() {
            carregando = true;
            erro = null;
        });
        try {
            final lista = await VeiculoService.listar();
            if (!mounted) return;
            setState(() {
                veiculos = lista;
                carregando = false;
            });
        } catch (e) {
            debugPrint('Erro no GET: $e');
            if (!mounted) return;
            setState(() {
                erro = 'Falha ao carregar os veículos.\nVerifique se a API está no ar.';
                carregando = false;
            });
        }
    }

    // POST: cadastro
    Future<void> _adicionar() async {
        final novo = await Navigator.push<Veiculo>(
            context,
            MaterialPageRoute(
                builder: (context) => const CadastroVeiculoPage(),
            ),
        );
        if (novo == null) return;

        try {
            await VeiculoService.cadastrar(novo);
            _mostrarMensagem('Veículo cadastrado com sucesso!');
            await _carregar();
        } catch (e) {
            debugPrint('Erro no POST: $e');
            _mostrarMensagem('Erro ao cadastrar. A API falhou.');
        }
    }

    // PUT: edição (o id é preservado)
    Future<void> _editar(Veiculo veiculo) async {
        final editado = await Navigator.push<Veiculo>(
            context,
            MaterialPageRoute(
                builder: (context) => CadastroVeiculoPage(veiculo: veiculo),
            ),
        );
        if (editado == null) return;

        try {
            await VeiculoService.atualizar(editado);
            _mostrarMensagem('Veículo atualizado com sucesso!');
            await _carregar();
        } catch (e) {
            debugPrint('Erro no PUT: $e');
            _mostrarMensagem('Erro ao atualizar. A API falhou.');
        }
    }

    // DELETE: pede confirmação antes de apagar
    Future<void> _excluir(Veiculo veiculo) async {
        final confirmou = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: const Text('Excluir Veículo'),
                content: Text('Deseja excluir o veículo de placa ${veiculo.placa}?'),
                actions: [
                    TextButton(
                        onPressed: () {
                            Navigator.pop(context, false);
                        },
                        child: const Text('Cancelar'),
                    ),
                    TextButton(
                        onPressed: () {
                            Navigator.pop(context, true);
                        },
                        child: const Text('Excluir'),
                    ),
                ],
            ),
        );
        if (confirmou != true) return;

        try {
            await VeiculoService.excluir(veiculo.id!);
            _mostrarMensagem('Veículo excluído com sucesso!');
            await _carregar();
        } catch (e) {
            debugPrint('Erro no DELETE: $e');
            _mostrarMensagem('Erro ao excluir. A API falhou.');
        }
    }

    Widget _corpo() {
        if (carregando) {
            return const Center(child: CircularProgressIndicator());
        }

        if (erro != null) {
            return Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        Text(erro!, textAlign: TextAlign.center),
                        const SizedBox(height: 16.0),
                        ElevatedButton(
                            onPressed: _carregar,
                            child: const Text('Tentar novamente'),
                        ),
                    ],
                ),
            );
        }

        if (veiculos.isEmpty) {
            return const Center(child: Text('Nenhum veículo cadastrado'));
        }

        return ListView.builder(
            itemCount: veiculos.length,
            itemBuilder: (context, index) {
                final veiculo = veiculos[index];
                return ListTile(
                    onTap: () => _editar(veiculo),
                    leading: const Icon(Icons.directions_car),
                    title: Text(veiculo.placa),
                    subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Text('Modelo: ${veiculo.modelo}'),
                            Text('Vaga: ${veiculo.vaga}'),
                        ],
                    ),
                    trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _excluir(veiculo),
                    ),
                );
            },
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                centerTitle: true,
                title: const Text('Estacionamento'),
            ),
            body: _corpo(),
            floatingActionButton: FloatingActionButton(
                onPressed: _adicionar,
                child: const Icon(Icons.add),
            ),
        );
    }
}
