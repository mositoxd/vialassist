import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vialassist_app/features/tecnicos/data/models/place_search_result.dart';
import 'package:vialassist_app/features/tecnicos/data/services/google_places_service.dart';



class LugarSearchWidget extends StatefulWidget {
  final Function(PlaceSearchResult lugar) onLugarSeleccionado;

  const LugarSearchWidget({
    super.key,
    required this.onLugarSeleccionado,
  });

  @override
  State<LugarSearchWidget> createState() => _LugarSearchWidgetState();
}

class _LugarSearchWidgetState extends State<LugarSearchWidget> {
  final TextEditingController _controller = TextEditingController();
  final GooglePlacesService _placesService = GooglePlacesService();

  Timer? _debounce;
  bool _loading = false;
  List<PlaceSearchResult> _resultados = [];
  bool _mostrarResultados = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final query = value.trim();

      print('🔎 Texto buscado: "$query"');

      if (query.length < 3) {
        print('⚠️ Menos de 3 caracteres, no se buscará todavía.');

        if (!mounted) return;
        setState(() {
          _resultados = [];
          _mostrarResultados = false;
        });
        return;
      }

      try {
        setState(() {
          _loading = true;
          _mostrarResultados = true;
        });

        print('🌐 Consultando Google Places...');
        final results = await _placesService.searchPlaces(query);

        print('✅ Resultados recibidos: ${results.length}');
        for (final r in results) {
          print('➡️ ${r.displayName} | ${r.formattedAddress}');
        }

        if (!mounted) return;
        setState(() {
          _resultados = results;
        });

        if (results.isEmpty) {
          print('ℹ️ La búsqueda respondió, pero sin resultados.');
        }
      } catch (e, stackTrace) {
        print('❌ ERROR EN LugarSearchWidget');
        print(e);
        print(stackTrace);

        if (!mounted) return;
        setState(() {
          _resultados = [];
        });
      } finally {
        if (!mounted) return;
        setState(() {
          _loading = false;
        });
      }
    });
  }

  void _seleccionarLugar(PlaceSearchResult lugar) {
    print('📍 Lugar seleccionado: ${lugar.displayName}');
    print('📍 Dirección: ${lugar.formattedAddress}');
    print('📍 Coordenadas: ${lugar.lat}, ${lugar.lng}');

    _controller.text = lugar.formattedAddress.isNotEmpty
        ? lugar.formattedAddress
        : lugar.displayName;

    setState(() {
      _mostrarResultados = false;
    });

    widget.onLugarSeleccionado(lugar);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF0F172A).withOpacity(0.95),
          child: TextField(
            controller: _controller,
            onChanged: _onSearchChanged,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Buscar dirección o lugar...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.55)),
              prefixIcon: const Icon(Icons.search, color: Colors.white),
              suffixIcon: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : (_controller.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            print('🧹 Limpiando búsqueda');
                            _controller.clear();
                            setState(() {
                              _resultados = [];
                              _mostrarResultados = false;
                            });
                          },
                          icon: const Icon(Icons.close, color: Colors.white),
                        )
                      : null),
              filled: true,
              fillColor: Colors.transparent,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF2563EB)),
              ),
            ),
          ),
        ),
        if (_mostrarResultados && _resultados.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 260),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withOpacity(0.97),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _resultados.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Colors.white.withOpacity(0.06)),
              itemBuilder: (context, index) {
                final lugar = _resultados[index];
                return ListTile(
                  leading: const Icon(Icons.place, color: Color(0xFF2563EB)),
                  title: Text(
                    lugar.displayName,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    lugar.formattedAddress,
                    style: TextStyle(color: Colors.white.withOpacity(0.65)),
                  ),
                  onTap: () => _seleccionarLugar(lugar),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}