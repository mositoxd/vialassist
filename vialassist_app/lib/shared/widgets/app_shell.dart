import 'package:flutter/material.dart';
import 'package:vialassist_app/features/home/presentation/screens/cliente_home_screen.dart';
import 'package:vialassist_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:vialassist_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:vialassist_app/features/solicitudes/presentation/screens/solicitudes_screen.dart';

class AppShell extends StatefulWidget {
  final int initialIndex;

  const AppShell({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _currentIndex;

  final List<Widget> _screens = const [
    ClienteHomeScreen(),
    SolicitudesScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  final List<Map<String, dynamic>> _items = const [
    {
      "icon": Icons.home_rounded,
      "label": "Inicio",
    },
    {
      "icon": Icons.warning_amber_rounded,
      "label": "Solicitudes",
    },
    {
      "icon": Icons.notifications_rounded,
      "label": "Avisos",
    },
    {
      "icon": Icons.person_rounded,
      "label": "Perfil",
    },
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 10),

          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,

            children: List.generate(_items.length, (index) {
              final bool isSelected = _currentIndex == index;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),

                  onTap: () {
                    setState(() {
                      _currentIndex = index;
                    });
                  },

                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,

                    padding: const EdgeInsets.symmetric(vertical: 8),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        AnimatedScale(
                          duration: const Duration(milliseconds: 220),
                          scale: isSelected ? 1.1 : 1,

                          child: Icon(
                            _items[index]["icon"],

                            size: isSelected ? 29 : 25,

                            color: isSelected
                                ? const Color.fromARGB(255, 0, 0, 0)
                                : Colors.grey.shade500,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          _items[index]["label"],

                          style: TextStyle(
                            fontSize: 11,

                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,

                            color: isSelected
                                ? const Color.fromARGB(255, 0, 0, 0)
                                : Colors.grey.shade500,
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