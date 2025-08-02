import 'package:flutter/material.dart';

extension ContextExtensions on BuildContext {
  double widthTransformer({double dividedBy = 1}) {
    return MediaQuery.of(this).size.width / dividedBy;
  }
  
  double heightTransformer({double dividedBy = 1}) {
    return MediaQuery.of(this).size.height / dividedBy;
  }
}