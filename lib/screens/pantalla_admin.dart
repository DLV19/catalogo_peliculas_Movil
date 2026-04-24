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

class _PantallaAdminState extends State<PantallaAdmin>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _busquedaController = TextEditingController();
  List _resultados = [];
  bool _cargando = false;
  String _mensaje = '';
  bool _exito = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _buscarPelicula() async {
    final query = _busquedaController.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _cargando = true;
      _resultados = [];
      _mensaje = '';
    });
    final url = Uri.parse(
      'https://api.themoviedb.org/3/search/movie'
      '?api_key=${ApiKeys.tmdb}&query=$query&language=es-MX',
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
        _exito = false;
      });
    } finally {
      setState(() {
        _cargando = false;
      });
    }
  }

  Future<void> _agregarPelicula(Map pelicula) async {
    try {
      final peliculaId = pelicula['id'];
      final imagenUrl = pelicula['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${pelicula['poster_path']}'
          : '';

      // Llamada 1: obtener director desde créditos
      String director = '';
      try {
        final creditsUrl = Uri.parse(
          'https://api.themoviedb.org/3/movie/$peliculaId/credits'
          '?api_key=${ApiKeys.tmdb}&language=es-MX',
        );
        final creditsResponse = await http.get(creditsUrl);
        final creditsData = json.decode(creditsResponse.body);
        final crew = creditsData['crew'] as List? ?? [];
        final directorData = crew.firstWhere(
          (p) => p['job'] == 'Director',
          orElse: () => null,
        );
        if (directorData != null) {
          director = directorData['name'] ?? '';
        }
      } catch (_) {}

      // Llamada 2: obtener géneros en español
      String genero = '';
      try {
        final genreListUrl = Uri.parse(
          'https://api.themoviedb.org/3/genre/movie/list'
          '?api_key=${ApiKeys.tmdb}&language=es-MX',
        );
        final genreListResponse = await http.get(genreListUrl);
        final genreListData = json.decode(genreListResponse.body);
        final genreList = genreListData['genres'] as List? ?? [];

        final genreIds = pelicula['genre_ids'] as List? ?? [];
        final genreNames = genreIds
            .map((id) {
              final match = genreList.firstWhere(
                (g) => g['id'] == id,
                orElse: () => null,
              );
              return match != null ? match['name'] as String : '';
            })
            .where((name) => name.isNotEmpty)
            .take(2)
            .toList();

        genero = genreNames.join(', ');
      } catch (_) {}

      // Guardar en Firestore
      await FirebaseFirestore.instance.collection('Peliculas').add({
        'titulo': pelicula['title'] ?? '',
        'anio': pelicula['release_date'] != null
            ? int.parse(pelicula['release_date'].substring(0, 4))
            : 0,
        'director': director,
        'genero': genero,
        'sinopsis': pelicula['overview'] ?? '',
        'imagenUrl': imagenUrl,
      });

      setState(() {
        _mensaje = '"${pelicula['title']}" agregada al catálogo';
        _exito = true;
      });
    } catch (e) {
      setState(() {
        _mensaje = 'Error al agregar la película';
        _exito = false;
      });
    }
  }

  Future<void> _eliminarPelicula(String id, String titulo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        title: const Text(
          'Eliminar película',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Eliminar "$titulo" del catálogo?',
          style: const TextStyle(color: Color(0xFFB3B3B3)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Color(0xFFB3B3B3)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      await FirebaseFirestore.instance.collection('Peliculas').doc(id).delete();
      setState(() {
        _mensaje = '"$titulo" eliminada';
        _exito = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administración'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Agregar películas'),
            Tab(text: 'Mis películas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildTabAgregar(), _buildTabMisPeliculas()],
      ),
    );
  }

  Widget _buildTabAgregar() {
    return Column(
      children: [
        Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _busquedaController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Buscar película...',
                      hintStyle: const TextStyle(color: Color(0xFF737373)),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF737373),
                      ),
                      filled: true,
                      fillColor: const Color(0xFF2A2A2A),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Color(0xFFE50914)),
                      ),
                    ),
                    onSubmitted: (_) => _buscarPelicula(),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _buscarPelicula,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: const Text('Buscar'),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_mensaje.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: _exito ? const Color(0xFF1A2E1A) : const Color(0xFF2E1A1A),
            child: Text(
              _mensaje,
              style: TextStyle(
                color: _exito ? Colors.greenAccent : const Color(0xFFE50914),
                fontSize: 13,
              ),
            ),
          ),
        Expanded(child: _buildResultados()),
      ],
    );
  }

  Widget _buildResultados() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE50914)),
      );
    }
    if (_resultados.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, color: Color(0xFF333333), size: 48),
            SizedBox(height: 12),
            Text(
              'Busca una película para agregarla',
              style: TextStyle(color: Color(0xFF737373)),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      itemCount: _resultados.length,
      separatorBuilder: (_, __) =>
          const Divider(color: Color(0xFF1F1F1F), height: 1),
      itemBuilder: (context, index) {
        final p = _resultados[index];
        final img = p['poster_path'] != null
            ? 'https://image.tmdb.org/t/p/w92${p['poster_path']}'
            : null;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: img != null
                ? Image.network(img, width: 36, height: 54, fit: BoxFit.cover)
                : Container(
                    width: 36,
                    height: 54,
                    color: const Color(0xFF1F1F1F),
                    child: const Icon(
                      Icons.movie,
                      color: Color(0xFF333333),
                      size: 20,
                    ),
                  ),
          ),
          title: Text(
            p['title'] ?? '',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          subtitle: Text(
            p['release_date'] != null && p['release_date'].length >= 4
                ? p['release_date'].substring(0, 4)
                : '',
            style: const TextStyle(color: Color(0xFF737373), fontSize: 12),
          ),
          trailing: IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFFE50914),
            ),
            onPressed: () => _agregarPelicula(p),
          ),
        );
      },
    );
  }

  Widget _buildTabMisPeliculas() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('Peliculas').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFE50914)),
          );
        }
        final peliculas = snapshot.data!.docs;
        if (peliculas.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.movie_outlined, color: Color(0xFF333333), size: 48),
                SizedBox(height: 12),
                Text(
                  'No hay películas en el catálogo',
                  style: TextStyle(color: Color(0xFF737373)),
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          itemCount: peliculas.length,
          separatorBuilder: (_, __) =>
              const Divider(color: Color(0xFF1F1F1F), height: 1),
          itemBuilder: (context, index) {
            final data = peliculas[index].data() as Map<String, dynamic>;
            final id = peliculas[index].id;
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: data['imagenUrl'] != ''
                    ? Image.network(
                        data['imagenUrl'],
                        width: 36,
                        height: 54,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 36,
                        height: 54,
                        color: const Color(0xFF1F1F1F),
                        child: const Icon(
                          Icons.movie,
                          color: Color(0xFF333333),
                          size: 20,
                        ),
                      ),
              ),
              title: Text(
                data['titulo'] ?? '',
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
              subtitle: Text(
                '${data['anio']}',
                style: const TextStyle(color: Color(0xFF737373), fontSize: 12),
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFFE50914),
                ),
                onPressed: () => _eliminarPelicula(id, data['titulo']),
              ),
            );
          },
        );
      },
    );
  }
}
