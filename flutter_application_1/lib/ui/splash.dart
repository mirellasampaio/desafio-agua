import 'package:flutter/material.dart';
import 'home.dart';

class Splash extends StatefulWidget {
  final bool temaEscuro;
  final Function(bool) trocarTema;

  const Splash({
    super.key,
    required this.temaEscuro,
    required this.trocarTema,
  });

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash>
    with TickerProviderStateMixin {
  late AnimationController _vertical, _horizontal;

  double _x = 0;
  double _y = -500;

  @override
  void initState() {
    super.initState();
    movimentos();
    entrada();
  }

  void movimentos() {
    _vertical = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(() {
        setState(() {
          _y = _vertical.value * 500 - 500;
        });
      });

    _horizontal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(() {
        setState(() {
          _x = _horizontal.value * 300;
        });
      });
  }

  void resetAnimation() {
    _horizontal.reset();
    _vertical.reset();

    setState(() {
      _x = 0;
      _y = -500;
    });
  }

  void entrada() {
    _vertical.forward();
  }

  void saida() {
    _horizontal.forward().then((value) {
      irParaHome();
    });
  }

  void irParaHome() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const Home(),
      ),
    );

    resetAnimation();
    entrada();
  }

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.translate(
              offset: Offset(_x, _y),
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey,
                  ),
                ),
                child: const Icon(
                  Icons.water_drop,
                  size: 50,
                ),
              ),
            ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Tema escuro",
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),

                const SizedBox(width: 10),

                Switch(
                  value: widget.temaEscuro,
                  onChanged: widget.trocarTema,
                ),
              ],
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: 110,
              height: 40,
              child: ElevatedButton(
                onPressed: saida,
                child: const Text("Entrar"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}