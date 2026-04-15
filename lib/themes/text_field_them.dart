import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zocar_driver/themes/constant_colors.dart';

class TextFieldThem {
  const TextFieldThem(Key? key);

  static buildTextField(
      {required String title,
      required TextEditingController controller,
      IconData? icon,
      required String? Function(String?) validators,
      TextInputType textInputType = TextInputType.text,
      bool obscureText = true,
      bool enabled = true,
      EdgeInsets contentPadding = EdgeInsets.zero,
      maxLine = 1,
      maxLength = 300,
      String? labelText}) {
    return TextFormField(
      obscureText: !obscureText,
      validator: validators,
      keyboardType: textInputType,
      textCapitalization: TextCapitalization.sentences,
      controller: controller,
      maxLines: maxLine,
      maxLength: maxLength,
      enabled: enabled,
      textInputAction: TextInputAction.done,
      decoration:
          InputDecoration(counterText: "", labelText: labelText, hintText: title, contentPadding: contentPadding, suffixIcon: Icon(icon), border: const UnderlineInputBorder()),
    );
  }

  static boxBuildTextField({
    required String hintText,
    required TextEditingController controller,
    String? Function(String?)? validators,
    TextInputType textInputType = TextInputType.text,
    bool obscureText = true,
    EdgeInsets contentPadding = EdgeInsets.zero,
    int maxLine = 1,
    bool enabled = true,
    bool hintAsLabel = false,
    int maxLength = 300,
    TextCapitalization? capitalization,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: hintAsLabel ? 4 : 0),
      child: TextFormField(
          obscureText: !obscureText,
          validator: validators,
          keyboardType: textInputType,
          textCapitalization: capitalization ?? TextCapitalization.sentences,
          controller: controller,
          maxLines: maxLine,
          maxLength: maxLength,
          enabled: enabled,
          inputFormatters: inputFormatters,
          textInputAction: TextInputAction.done,
          style: TextStyle(color: ConstantColors.titleTextColor),
          decoration: InputDecoration(
              counterText: "",
              contentPadding: hintAsLabel ? EdgeInsets.symmetric(horizontal: 16, vertical: 8) : const EdgeInsets.all(8),
              fillColor: Colors.white,
              suffixIcon: suffixIcon,
              filled: true,
              label: hintAsLabel ? Text(hintText) : null,
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: ConstantColors.textFieldBoarderColor, width: 0.7),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: ConstantColors.textFieldBoarderColor, width: 0.7),
              ),
              errorBorder: OutlineInputBorder(
                borderSide: BorderSide(color: ConstantColors.textFieldBoarderColor, width: 0.7),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: ConstantColors.textFieldBoarderColor, width: 0.7),
              ),
              hintText: hintText,
              hintStyle: TextStyle(color: ConstantColors.hintTextColor))),
    );
  }
}
