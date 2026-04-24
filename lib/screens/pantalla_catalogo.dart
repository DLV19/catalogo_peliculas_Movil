import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pantalla_admin.dart';
import 'pantalla_detalle.dart';

class PantallaCatalogo extends StatelessWidget {
  const PantallaCatalogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CINEFLIXO',
          style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Administración',
            icon: const Icon(Icons.video_settings, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PantallaAdmin()),
            ),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('Peliculas').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.movie_outlined,
                    color: Color(0xFF333333),
                    size: 64,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No hay películas disponibles',
                    style: TextStyle(color: Color(0xFF737373), fontSize: 16),
                  ),
                ],
              ),
            );
          }
          final peliculas = snapshot.data!.docs;

          // Grid adaptativo según el ancho de pantalla
          return LayoutBuilder(
            builder: (context, constraints) {
              // Calculamos cuántas columnas según ancho
              int columnas;
              if (constraints.maxWidth > 1200) {
                columnas = 6;
              } else if (constraints.maxWidth > 900) {
                columnas = 5;
              } else if (constraints.maxWidth > 600) {
                columnas = 4;
              } else {
                columnas = 3;
              }

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columnas,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.65,
                ),
                itemCount: peliculas.length,
                itemBuilder: (context, index) {
                  final data = peliculas[index].data() as Map<String, dynamic>;
                  return _PeliculaCard(data: data);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _PeliculaCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const _PeliculaCard({required this.data});

  @override
  State<_PeliculaCard> createState() => _PeliculaCardState();
}

class _PeliculaCardState extends State<_PeliculaCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PantallaDetalle(pelicula: widget.data),
          ),
        ),
        child: AnimatedScale(
          scale: _hover ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              fit: StackFit.expand,
              children: [
                widget.data['imagenUrl'] != ''
                    ? Image.network(widget.data['imagenUrl'], fit: BoxFit.cover)
                    : Container(
                        color: const Color(0xFF1F1F1F),
                        child: const Icon(
                          Icons.movie,
                          color: Color(0xFF333333),
                          size: 40,
                        ),
                      ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black, Colors.transparent],
                      ),
                    ),
                    child: Text(
                      widget.data['titulo'] ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
