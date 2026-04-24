import 'package:flutter/material.dart';

class PantallaDetalle extends StatelessWidget {
  final Map<String, dynamic> pelicula;
  const PantallaDetalle({super.key, required this.pelicula});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.black,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                pelicula['titulo'] ?? '',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                ),
              ),
              background: pelicula['imagenUrl'] != ''
                  ? ShaderMask(
                      shaderCallback: (rect) =>
                          const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black],
                          ).createShader(
                            Rect.fromLTRB(0, 0, rect.width, rect.height),
                          ),
                      blendMode: BlendMode.darken,
                      child: Image.network(
                        pelicula['imagenUrl'],
                        fit: BoxFit.cover,
                      ),
                    )
                  : Container(
                      color: const Color(0xFF1F1F1F),
                      child: const Icon(
                        Icons.movie,
                        color: Color(0xFF333333),
                        size: 80,
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Chips de info
                  Wrap(
                    spacing: 8,
                    children: [
                      if (pelicula['anio'] != null && pelicula['anio'] != 0)
                        _chip('${pelicula['anio']}'),
                      if (pelicula['genero'] != null &&
                          pelicula['genero'] != '')
                        _chip(pelicula['genero']),
                      if (pelicula['director'] != null &&
                          pelicula['director'] != '')
                        _chip(pelicula['director']),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (pelicula['sinopsis'] != null &&
                      pelicula['sinopsis'] != '') ...[
                    const Text(
                      'Sinopsis',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pelicula['sinopsis'],
                      style: const TextStyle(
                        color: Color(0xFFB3B3B3),
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF333333)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 12),
      ),
    );
  }
}
