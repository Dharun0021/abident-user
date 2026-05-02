import 'package:flutter/material.dart';

class ScrollingBanner extends StatefulWidget {
  final String text;

  const ScrollingBanner({
    Key? key,
    required this.text,
  }) : super(key: key);

  @override
  State<ScrollingBanner> createState() => _ScrollingBannerState();
}

class _ScrollingBannerState extends State<ScrollingBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    );
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(vertical: 12),
      height: 40,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Create seamless scrolling: text appears from left, scrolls to right, repeats
            final offset = -screenWidth + (screenWidth * 1.5) * _controller.value;
            
            return Stack(
              children: [
                // First text instance
                Transform.translate(
                  offset: Offset(offset, 0),
                  child: Center(
                    child: Text(
                      widget.text,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                // Second text instance for seamless loop
                Transform.translate(
                  offset: Offset(offset + screenWidth * 1.5, 0),
                  child: Center(
                    child: Text(
                      widget.text,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

