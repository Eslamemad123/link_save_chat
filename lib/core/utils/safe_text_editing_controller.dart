  import 'package:flutter/material.dart';

class SafeTextEditingController extends TextEditingController {
  bool _isDisposed = false;

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    super.dispose();
  }
}
