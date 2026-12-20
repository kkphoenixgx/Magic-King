import 'package:flutter/material.dart';

class JadeWaveWidget extends StatelessWidget {
  final double? width;
  final double height;
  final List<Widget> children; // Novo parâmetro para receber filhos posicionados

  const JadeWaveWidget({
    super.key,
    this.width,
    this.height = 200,
    this.children = const [], // Vazio por padrão
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final calculatedWidth = width ?? constraints.maxWidth;
        
        // Usamos um SizedBox para garantir o tamanho correto do componente
        return SizedBox(
          width: calculatedWidth,
          height: height,
          child: Stack(
            children: [
              // 1. A onda como fundo (CustomPaint)
              CustomPaint(
                size: Size(calculatedWidth, height),
                painter: WavePartial(),
              ),
              
              // 2. Os filhos posicionados sobrepostos
              ...children,
            ],
          ),
        );
      },
    );
  }
}

// O CustomPainter permanece o mesmo
class WavePartial extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    paint.shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: const [
        Color(0xff01261C),
        Color(0xff065A44),
        Color(0xff0E9D78),
        Color(0xff24E5B2),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    
    // Início no canto inferior esquerdo
    path.lineTo(0, size.height * 0.75);

    path.quadraticBezierTo(
      size.width * 0.25, size.height * 0.45, // Ponto de controle 1
      size.width * 0.50, size.height * 0.65, // Ponto final da primeira curva
    );

    // Segunda curva (sobe de forma acentuada em direção ao topo direito)
    path.quadraticBezierTo(
      size.width * 0.75, size.height * 0.85, // Ponto de controle 2
      size.width, size.height * 0.10,        // Ponto final (topo direito)
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}