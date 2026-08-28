import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../root/pallet.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<dynamic> registros = [];

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  Future<void> carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    String? dados = prefs.getString('registrosAgua');

    if (dados != null) {
      setState(() {
        registros = json.decode(dados);
      });
    }
  }

  Future<void> salvarDados() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'registrosAgua',
      json.encode(registros),
    );
  }

  double calcularTotalConsumido() {
    double total = 0;

    for (var item in registros) {
      total += item['quantidade_em_ml'];
    }

    return total;
  }

  double calcularMeta() {
    if (registros.isEmpty) return 0;

    double peso = registros.last['peso_atual_kg'];

    return peso * 35;
  }

  double calcularPorcentagem() {
    double total = calcularTotalConsumido();
    double meta = calcularMeta();

    if (meta == 0) return 0;

    return (total / meta) * 100;
  }

  void excluir(int index) {
    setState(() {
      registros.removeAt(index);
    });

    salvarDados();
  }

  void abrirModal({int? index}) {
    bool editando = index != null;

    var item = editando ? registros[index] : null;

    TextEditingController data = TextEditingController(
      text: editando ? item['data'] : '',
    );

    TextEditingController quantidade = TextEditingController(
      text: editando
          ? item['quantidade_em_ml'].toString()
          : '',
    );

    TextEditingController peso = TextEditingController(
      text: editando
          ? item['peso_atual_kg'].toString()
          : '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            editando
                ? 'Editar registro'
                : 'Novo registro',
          ),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                TextField(
                  controller: data,
                  decoration: const InputDecoration(
                    labelText: 'Data',
                  ),
                ),

                TextField(
                  controller: quantidade,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Quantidade em ml',
                  ),
                ),

                TextField(
                  controller: peso,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Peso atual em kg',
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),

            ElevatedButton(
              onPressed: () {
                if (data.text.isEmpty ||
                    quantidade.text.isEmpty ||
                    peso.text.isEmpty) {
                  return;
                }

                Map<String, dynamic> novo = {
                  'data': data.text,

                  'quantidade_em_ml': double.parse(
                    quantidade.text.replaceAll(',', '.'),
                  ),

                  'peso_atual_kg': double.parse(
                    peso.text.replaceAll(',', '.'),
                  ),
                };

                setState(() {
                  if (editando) {
                    registros[index] = novo;
                  } else {
                    registros.add(novo);
                  }
                });

                salvarDados();

                Navigator.pop(context);
              },

              child: Text(
                editando ? 'Alterar' : 'Salvar',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double porcentagem = calcularPorcentagem();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bebi água'),

        actions: [
          IconButton(
            onPressed: () {
              abrirModal();
            },
            icon: const Icon(
              Icons.add_circle,
              size: 36,
            ),
          ),
        ],
      ),

      body: Column(
        children: [

          const SizedBox(height: 15),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: Column(
              children: [
                Text(
                  'Consumido hoje: ${calcularTotalConsumido().toStringAsFixed(0)} ml',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium,
                ),

                const SizedBox(height: 5),

                Text(
                  'Meta diária: ${calcularMeta().toStringAsFixed(0)} ml',
                ),

                const SizedBox(height: 5),

                Text(
                  '${porcentagem.toStringAsFixed(1)}% da meta atingida',
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: registros.isEmpty

                ? const Center(
                    child: Text(
                      'Nenhum consumo registrado',
                    ),
                  )

                : GridView.builder(
                    padding: const EdgeInsets.all(16),

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),

                    itemCount: registros.length,

                    itemBuilder: (context, index) {
                      var item = registros[index];

                      return InkWell(
                        borderRadius:
                            BorderRadius.circular(15),

                        onTap: () {
                          abrirModal(index: index);
                        },

                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.p1,

                            borderRadius:
                                BorderRadius.circular(15),

                            boxShadow: [
                              BoxShadow(
                                color: AppColors.p2,
                                blurRadius: 6,
                                offset:
                                    const Offset(0, 3),
                              ),
                            ],
                          ),

                          child: Stack(
                            children: [

                              Center(
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [

                                    const Icon(
                                      Icons.water_drop,
                                      size: 35,
                                      color: AppColors.p3,
                                    ),

                                    const SizedBox(height: 8),

                                    Text(
                                      '${item['quantidade_em_ml'].toStringAsFixed(0)} ml',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      item['data'],
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      '${item['peso_atual_kg'].toStringAsFixed(1)} kg',
                                    ),
                                  ],
                                ),
                              ),

                              Positioned(
                                top: 5,
                                right: 5,

                                child: IconButton(
                                  onPressed: () {
                                    excluir(index);
                                  },

                                  icon: const Icon(
                                    Icons.close,
                                    size: 28,
                                    color: AppColors.p4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}