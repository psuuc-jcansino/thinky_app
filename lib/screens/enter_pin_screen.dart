import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/kid_profile.dart';
import 'home_screen.dart';

enum PinMode { play, edit, delete }

class EnterPinScreen extends StatefulWidget {
  final KidProfile profile;
  final PinMode mode;

  const EnterPinScreen({
    super.key,
    required this.profile,
    this.mode = PinMode.play,
  });

  @override
  State<EnterPinScreen> createState() => _EnterPinScreenState();
}

class _EnterPinScreenState extends State<EnterPinScreen> {
  String enteredPin = '';

  void _onNumberTap(String value) {
    if (enteredPin.length >= 4) return;

    setState(() => enteredPin += value);

    if (enteredPin.length == 4) {
      _checkPin();
    }
  }

  void _delete() {
    if (enteredPin.isEmpty) return;
    setState(() {
      enteredPin = enteredPin.substring(0, enteredPin.length - 1);
    });
  }

  void _checkPin() {
    if (enteredPin != widget.profile.pin) {
      setState(() => enteredPin = '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Wrong PIN, try again", style: GoogleFonts.fredoka()),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    switch (widget.mode) {
      case PinMode.play:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(profile: widget.profile),
          ),
        );
        break;

      case PinMode.edit:
        Navigator.pop(context);
        break;

      case PinMode.delete:
        Navigator.pop(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6EC6FF), Color(0xFFFFF4D8)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              const _SoftDecor(),

              Column(
                children: [
                  const SizedBox(height: 36),

                  Text(
                    "Welcome back",
                    style: GoogleFonts.fredoka(
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: const [
                        Shadow(
                          offset: Offset(0, 3),
                          blurRadius: 6,
                          color: Colors.black26,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    widget.profile.name,
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),

                  const SizedBox(height: 32),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      final filled = index < enteredPin.length;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled
                              ? const Color(0xFF3A5BA0)
                              : Colors.white,
                          border: Border.all(
                            color: const Color(0xFF3A5BA0).withOpacity(0.4),
                            width: 2,
                          ),
                          boxShadow: filled
                              ? [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF3A5BA0,
                                    ).withOpacity(0.35),
                                    blurRadius: 10,
                                  ),
                                ]
                              : [],
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 32),

                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 16,
                      ),
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 12,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                          ),
                      itemBuilder: (_, index) {
                        if (index == 9) {
                          return const SizedBox();
                        } else if (index == 10) {
                          return _KeyButton(
                            label: '0',
                            onTap: () => _onNumberTap('0'),
                          );
                        } else if (index == 11) {
                          return _KeyButton(
                            icon: Icons.backspace_rounded,
                            onTap: _delete,
                          );
                        } else {
                          final number = (index + 1).toString();
                          return _KeyButton(
                            label: number,
                            onTap: () => _onNumberTap(number),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoftDecor extends StatelessWidget {
  const _SoftDecor();

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return IgnorePointer(
      child: Stack(
        children: [
          _bubble(top: -60, left: -50, size: 200, opacity: 0.14),
          _bubble(top: h * 0.3, right: -60, size: 160, opacity: 0.12),
          _bubble(bottom: -80, left: -50, size: 220, opacity: 0.14),
        ],
      ),
    );
  }

  Widget _bubble({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required double size,
    required double opacity,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFF3A5BA0).withOpacity(opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;

  const _KeyButton({this.label, this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: label != null
            ? Text(
                label!,
                style: GoogleFonts.fredoka(
                  fontSize: 30,
                  color: const Color(0xFF3A5BA0),
                ),
              )
            : Icon(icon, size: 30, color: const Color(0xFF3A5BA0)),
      ),
    );
  }
}
