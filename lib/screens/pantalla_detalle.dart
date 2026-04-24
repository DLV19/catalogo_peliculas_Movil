import 'package:flutter/material.dart';

class PantallaDetalle extends StatelessWidget {
  final Map<String, dynamic> pelicula;
  const PantallaDetalle({super.key, required this.pelicula});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      body: Row(
        children: [
          // Panel izquierdo: imagen
          // Panel izquierdo: imagen en caja
          Padding(
            padding: const EdgeInsets.all(32),
            child: SizedBox(
              width: 240,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: pelicula['imagenUrl'] != ''
                    ? Image.network(pelicula['imagenUrl'], fit: BoxFit.contain)
                    : Container(
                        height: 360,
                        color: const Color(0xFF1F1F1F),
                        child: const Icon(
                          Icons.movie,
                          color: Color(0xFF333333),
                          size: 80,
                        ),
                      ),
              ),
            ),
          ),
          // Panel derecho: info
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Botón volver
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 24),
                  // Título
                  Text(
                    pelicula['titulo'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Chips de info
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (pelicula['anio'] != null && pelicula['anio'] != 0)
                        _chip('${pelicula['anio']}'),
                      if (pelicula['genero'] != null &&
                          pelicula['genero'] != '')
                        _chip(pelicula['genero']),
                      if (pelicula['director'] != null &&
                          pelicula['director'] != '')
                        _chip('🎬 ${pelicula['director']}'),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Divider
                  Container(height: 1, color: const Color(0xFF2A2A2A)),
                  const SizedBox(height: 24),
                  // Sinopsis
                  if (pelicula['sinopsis'] != null &&
                      pelicula['sinopsis'] != '') ...[
                    const Text(
                      'SINOPSIS',
                      style: TextStyle(
                        color: Color(0xFFE50914),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      pelicula['sinopsis'],
                      style: const TextStyle(
                        color: Color(0xFFB3B3B3),
                        fontSize: 15,
                        height: 1.8,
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFFB3B3B3),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
