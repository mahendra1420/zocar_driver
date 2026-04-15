import 'package:flutter/material.dart';

unfocusAll() {
  FocusManager.instance.primaryFocus?.unfocus();
}