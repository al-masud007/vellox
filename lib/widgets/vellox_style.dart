import 'package:flutter/material.dart';

const night = Color(0xff101326);
const panel = Color(0xff1c2038);
const mint = Color(0xff83f5d1);
const lilac = Color(0xffc0b4ff);
const muted = Color(0xffb4bbd6);
const horizon = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xff393261), night, Color(0xff102830)],
    stops: [0, .52, 1],
  ),
);

class VelloxMark extends StatelessWidget {
  const VelloxMark({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Transform.rotate(
              angle: -.18,
              child: Icon(
                Icons.chat_bubble_rounded,
                color: lilac,
                size: size * .78,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Transform.rotate(
              angle: .12,
              child: Container(
                width: size * .75,
                height: size * .62,
                decoration: BoxDecoration(
                  color: mint,
                  border: Border.all(color: night, width: size * .045),
                  borderRadius: BorderRadius.circular(
                    size * .24,
                  ).copyWith(bottomRight: Radius.circular(size * .05)),
                ),
                child: Icon(
                  Icons.more_horiz_rounded,
                  color: night,
                  size: size * .45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration accountField(String label, IconData icon) {
  OutlineInputBorder outline(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: muted),
    prefixIcon: Icon(icon, color: lilac, size: 21),
    filled: true,
    fillColor: night,
    errorMaxLines: 3,
    errorStyle: const TextStyle(color: Color(0xffffa7b5)),
    enabledBorder: outline(Colors.white12),
    focusedBorder: outline(mint),
    errorBorder: outline(Colors.redAccent),
    focusedErrorBorder: outline(Colors.redAccent),
  );
}
