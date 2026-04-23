import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:catalogo_peliculas/api_keys.dart';

class PantallaAdmin extends StatefulWidget {
  const PantallaAdmin({super.key});

  @override
  State<PantallaAdmin> createState() => _PantallaAdminState();
}

class _PantallaAdminState extends State<PantallaAdmin> {
  final _busquedaController = TextEditingController();
  List _resultados = [];
  bool _cargando = false;
  String _mensaje = '';

  Future<void> _buscarPelicula() async {
    final query = _busquedaController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _cargando = true;
      _resultados = [];
    });

    final url = Uri.parse(
      'https://api.themoviedb.org/3/search/movie'
      '?api_key=${ApiKeys.tmdb}'
      '&query=$query'
      '&language=es-MX',
    );

    try {
      final response = await http.get(url);
      final data = json.decode(response.body);
      setState(() {
        _resultados = data['results'] ?? [];
      });
    } catch (e) {
      setState(() {
        _mensaje = 'Error al buscar películas';
      });
    } finally {
      setState(() {
        _cargando = false;
      });
    }
  }

  Future<void> _agregarPelicula(Map pelicula) async {
    try {
      final imagenUrl = pelicula['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${pelicula['poster_path']}'
          : '';

      await FirebaseFirestore.instance.collection('Peliculas').add({
        'titulo': pelicula['title'] ?? '',
        'anio': pelicula['release_date'] != null
            ? int.parse(pelicula['release_date'].substring(0, 4))
            : 0,
        'director': '',
        'genero': '',
        'sinopsis': pelicula['overview'] ?? '',
        'imagenUrl': imagenUrl,
      });

      setState(() {
        _mensaje = '✅ "${pelicula['title']}" agregada al catálogo';
      });
    } catch (e) {
      setState(() {
        _mensaje = '❌ Error al agregar la película';
      });
    }
  }

  Future<void> _eliminarPelicula(String id, String titulo) async {
    await FirebaseFirestore.instance.collection('Peliculas').doc(id).delete();
    setState(() {
      _mensaje = '🗑️ "$titulo" eliminada del catálogo';
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administración'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Agregar películas'),
              Tab(text: 'Mis películas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: Buscar y agregar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _busquedaController,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Buscar película...',
                            labelStyle: TextStyle(color: Colors.white70),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                          ),
                          onSubmitted: (_) => _buscarPelicula(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _cargando ? null : _buscarPelicula,
                        child: const Icon(Icons.search),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_mensaje.isNotEmpty)
                    Text(
                      _mensaje,
                      style: const TextStyle(color: Colors.greenAccent),
                    ),
                  const SizedBox(height: 8),
                  if (_cargando)
                    const CircularProgressIndicator()
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: _resultados.length,
                        itemBuilder: (context, index) {
                          final pelicula = _resultados[index];
                          final imagen = pelicula['poster_path'] != null
                              ? 'https://image.tmdb.org/t/p/w92${pelicula['poster_path']}'
                              : null;
                          return ListTile(
                            leading: imagen != null
                                ? Image.network(imagen, width: 40)
                                : const Icon(
                                    Icons.movie,
                                    color: Colors.white30,
                                  ),
                            title: Text(
                              pelicula['title'] ?? '',
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              pelicula['release_date'] ?? '',
                              style: const TextStyle(color: Colors.white54),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.add_circle,
                                color: Colors.greenAccent,
                              ),
                              onPressed: () => _agregarPelicula(pelicula),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            // TAB 2: Ver y eliminar películas
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('Peliculas')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final peliculas = snapshot.data!.docs;
                if (peliculas.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay películas',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: peliculas.length,
                  itemBuilder: (context, index) {
                    final data =
                        peliculas[index].data() as Map<String, dynamic>;
                    final id = peliculas[index].id;
                    return ListTile(
                      leading: data['imagenUrl'] != ''
                          ? Image.network(data['imagenUrl'], width: 40)
                          : const Icon(Icons.movie, color: Colors.white30),
                      title: Text(
                        data['titulo'] ?? '',
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        '${data['anio']}',
                        style: const TextStyle(color: Colors.white54),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _eliminarPelicula(id, data['titulo']),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
