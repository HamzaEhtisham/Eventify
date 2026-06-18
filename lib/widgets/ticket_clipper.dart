import 'package:flutter/material.dart';

class TicketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0.0, 0.0);
    
    // Left side curve cut
    double cutHeight = size.height * 0.7;
    double cutRadius = 15.0;
    
    path.lineTo(0.0, cutHeight - cutRadius);
    path.arcToPoint(
      Offset(0.0, cutHeight + cutRadius),
      radius: Radius.circular(cutRadius),
      clockwise: true,
    );
    path.lineTo(0.0, size.height);
    path.lineTo(size.width, size.height);
    
    // Right side curve cut
    path.lineTo(size.width, cutHeight + cutRadius);
    path.arcToPoint(
      Offset(size.width, cutHeight - cutRadius),
      radius: Radius.circular(cutRadius),
      clockwise: true,
    );
    path.lineTo(size.width, 0.0);
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
