import 'package:flutter/material.dart';

import 'package:vialassist_app/features/tecnicos/presentation/screens/perfil_tecnico_screen.dart';
import 'package:vialassist_app/features/tecnicos/presentation/screens/tecnico_asignaciones_screen.dart';
import 'package:vialassist_app/features/tecnicos/presentation/screens/tecnico_home_screen.dart';

class TecnicoAppShell extends StatefulWidget {
  const TecnicoAppShell({super.key});

  @override
  State<TecnicoAppShell> createState() => _TecnicoAppShellState();
}

class _TecnicoAppShellState extends State<TecnicoAppShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    TecnicoHomeScreen(),
    TecnicoAsignacionesScreen(),
    PerfilTecnicoScreen(),
  ];

  final List<Map<String, dynamic>> _items = const [
    {"icon": Icons.home, "label": "Inicio"},
    {"icon": Icons.assignment, "label": "Asignaciones"},
    {"icon": Icons.person, "label": "Perfil"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_items.length, (index) {
              final isSelected = _currentIndex == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _currentIndex = index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.black
                          : Colors.black.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _items[index]["icon"],
                          color: Colors.white,
                          size: isSelected ? 28 : 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _items[index]["label"],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isSelected ? 12 : 11,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}