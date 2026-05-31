import 'dart:async';
import 'package:flutter/material.dart';

class ChatTallerScreen extends StatefulWidget {
  const ChatTallerScreen({super.key});

  @override
  State<ChatTallerScreen> createState() => _ChatTallerScreenState();
}

class _ChatTallerScreenState extends State<ChatTallerScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isTyping = false;

  final List<_ChatMessage> _messages = [
    _ChatMessage(
      text:
          'Hola 👋, somos Taller Móvil Express. Ya recibimos tu incidente y estamos revisando tu solicitud.',
      isMine: false,
      time: '10:12',
    ),
    _ChatMessage(
      text: 'Perfecto, mi vehículo está detenido y no enciende.',
      isMine: true,
      time: '10:13',
    ),
    _ChatMessage(
      text:
          'Entendido. Un técnico está disponible y podría dirigirse a tu ubicación en aproximadamente 15 minutos.',
      isMine: false,
      time: '10:14',
    ),
  ];

  final List<String> _quickReplies = const [
    '¿Cuánto tardan?',
    'Estoy en la ubicación',
    '¿Ya va en camino?',
    'Gracias',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage([String? quickText]) {
    final text = (quickText ?? _controller.text).trim();
    if (text.isEmpty) return;

    final now = TimeOfDay.now();
    final formatted =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _messages.add(
        _ChatMessage(
          text: text,
          isMine: true,
          time: formatted,
        ),
      );
      _controller.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;

      setState(() {
        _messages.add(
          _ChatMessage(
            text: _fakeReply(text),
            isMine: false,
            time: formatted,
          ),
        );
        _isTyping = false;
      });

      _scrollToBottom();
    });
  }

  String _fakeReply(String text) {
    final lower = text.toLowerCase();

    if (lower.contains('tardan') ||
        lower.contains('demora') ||
        lower.contains('cuánto')) {
      return 'El tiempo estimado actual es de 10 a 15 minutos, dependiendo del tráfico.';
    }

    if (lower.contains('ubicación') || lower.contains('estoy en')) {
      return 'Perfecto, mantente en esa ubicación. El técnico usará esa referencia para encontrarte más rápido.';
    }

    if (lower.contains('camino') || lower.contains('viene')) {
      return 'Sí, el técnico ya fue notificado y el taller está coordinando la salida.';
    }

    if (lower.contains('gracias')) {
      return 'Con gusto. Seguimos atentos por este medio ante cualquier novedad.';
    }

    if (lower.contains('no enciende')) {
      return 'Gracias por la información. Eso ayuda al técnico a llevar herramientas adecuadas.';
    }

    return 'Recibido. El taller ya tomó nota de tu mensaje y te responderá en breve.';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  String _todayLabel() {
    return 'Hoy';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: false,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.build_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Taller Móvil Express',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isTyping ? 'Escribiendo...' : 'En línea',
                    style: TextStyle(
                      color: _isTyping ? Colors.green : Colors.black54,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.call_outlined),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: const [
                Icon(Icons.info_outline, color: Colors.black87),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Chat de soporte con el taller asignado. Aquí podrás consultar el estado de tu incidente.',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: const [
                Icon(Icons.confirmation_number_outlined,
                    color: Colors.white, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Solicitud #1024 · Incidente activo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              itemCount: _messages.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _todayLabel(),
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }

                if (index == _messages.length + 1) {
                  return _isTyping
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: const SizedBox(
                              width: 44,
                              child: _TypingDots(),
                            ),
                          ),
                        )
                      : const SizedBox(height: 4);
                }

                final message = _messages[index - 1];
                return _MessageBubble(message: message);
              },
            ),
          ),
          if (_quickReplies.isNotEmpty)
            SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemBuilder: (_, index) {
                  final text = _quickReplies[index];
                  return ActionChip(
                    label: Text(text),
                    onPressed: () => _sendMessage(text),
                    side: const BorderSide(color: Colors.black12),
                    backgroundColor: Colors.white,
                    labelStyle: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: _quickReplies.length,
              ),
            ),
          const SizedBox(height: 10),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F3F5),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.chat_bubble_outline,
                            color: Colors.black54,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              minLines: 1,
                              maxLines: 4,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _sendMessage(),
                              decoration: const InputDecoration(
                                hintText: 'Escribe un mensaje...',
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: _sendMessage,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final _ChatMessage message;

  const _MessageBubble({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final align =
        message.isMine ? Alignment.centerRight : Alignment.centerLeft;
    final bgColor = message.isMine ? Colors.black : Colors.white;
    final textColor = message.isMine ? Colors.white : Colors.black87;
    final borderColor = message.isMine ? Colors.black : Colors.black12;

    return Align(
      alignment: align,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: message.isMine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.time,
                  style: TextStyle(
                    color: message.isMine ? Colors.white70 : Colors.black45,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (message.isMine) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all,
                    color: Colors.white70,
                    size: 15,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dot(double delay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final t = (_controller.value - delay).clamp(0.0, 1.0);
        final opacity = (t <= 0.5 ? t * 2 : (1 - t) * 2).clamp(0.25, 1.0);
        return Opacity(
          opacity: opacity,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 2),
            child: CircleAvatar(
              radius: 3,
              backgroundColor: Colors.black54,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _dot(0.0),
        _dot(0.2),
        _dot(0.4),
      ],
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isMine;
  final String time;

  _ChatMessage({
    required this.text,
    required this.isMine,
    required this.time,
  });
}