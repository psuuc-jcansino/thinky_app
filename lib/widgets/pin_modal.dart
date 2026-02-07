import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/kid_profile.dart';

Future<bool> showPinModal({
  required BuildContext context,
  required KidProfile profile,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (_) => _PinModal(profile: profile),
  );

  return result ?? false;
}

class _PinModal extends StatefulWidget {
  final KidProfile profile;

  const _PinModal({required this.profile});

  @override
  State<_PinModal> createState() => _PinModalState();
}

class _PinModalState extends State<_PinModal>
    with SingleTickerProviderStateMixin {
  String enteredPin = '';
  late AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _tap(String v) {
    if (enteredPin.length >= 4) return;

    setState(() => enteredPin += v);

    if (enteredPin.length == 4) {
      if (enteredPin == widget.profile.pin) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => enteredPin = '');
        _shake.forward(from: 0);
      }
    }
  }

  void _delete() {
    if (enteredPin.isEmpty) return;
    setState(() {
      enteredPin = enteredPin.substring(0, enteredPin.length - 1);
    });
  }

  void _close() {
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 40),
                  Column(
                    children: [
                      Text(
                        "Enter your pin",
                        style: GoogleFonts.fredoka(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF3A5BA0),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    color: const Color(0xFF3A5BA0),
                    iconSize: 26,
                    onPressed: _close,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              AnimatedBuilder(
                animation: _shake,
                builder: (_, child) {
                  final offset = sin(_shake.value * pi * 4) * 8;
                  return Transform.translate(
                    offset: Offset(offset, 0),
                    child: child,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (i) {
                    final filled = i < enteredPin.length;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled
                            ? const Color(0xFF3A5BA0)
                            : Colors.grey.shade300,
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 26),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemBuilder: (_, i) {
                  if (i == 9) return const SizedBox();
                  if (i == 10) {
                    return _Key('0', () => _tap('0'));
                  }
                  if (i == 11) {
                    return _Key(null, _delete, icon: Icons.backspace);
                  }
                  return _Key('${i + 1}', () => _tap('${i + 1}'));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Key extends StatefulWidget {
  final String? label;
  final VoidCallback onTap;
  final IconData? icon;

  const _Key(this.label, this.onTap, {this.icon});

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _pressed = false;

  void _setPressed(bool v) {
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap();
      },
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _pressed ? const Color(0xFFDCE6FF) : const Color(0xFFF2F6FF),
            borderRadius: BorderRadius.circular(18),
            boxShadow: _pressed
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: widget.label != null
              ? Text(
                  widget.label!,
                  style: GoogleFonts.fredoka(
                    fontSize: 26,
                    color: const Color(0xFF3A5BA0),
                  ),
                )
              : Icon(widget.icon, color: const Color(0xFF3A5BA0), size: 26),
        ),
      ),
    );
  }
}
