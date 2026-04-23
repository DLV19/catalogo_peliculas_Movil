import 'package:flutter/material.dart';

class PantallaDetalle extends StatelessWidget {
  final Map<String, dynamic> pelicula;

  const PantallaDetalle({super.key, required this.pelicula});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(pelicula['titulo'] ?? 'Detalle')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen de la película
            SizedBox(
              width: double.infinity,
              height: 250,
              child: pelicula['imagenUrl'] != ''
                  ? Image.network(pelicula['imagenUrl'], fit: BoxFit.cover)
                  : Container(
                      color: const Color(0xFF334155),
                      child: const Center(
                        child: Icon(
                          Icons.movie,
                          color: Colors.white30,
                          size: 80,
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Text(
                    pelicula['titulo'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Año y Director
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: Colors.white54,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${pelicula['anio'] ?? ''}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(width: 20),
                      const Icon(Icons.person, color: Colors.white54, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        pelicula['director'] ?? '',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Género
                  Row(
                    children: [
                      const Icon(
                        Icons.local_movies,
                        color: Colors.white54,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        pelicula['genero'] ?? '',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Sinopsis
                  const Text(
                    'Sinopsis',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pelicula['sinopsis'] ?? '',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
