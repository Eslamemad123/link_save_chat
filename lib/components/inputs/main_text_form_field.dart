import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/inputs/main_text_form_field_decoration.dart';
import 'package:link_savw_chat/core/utils/textStyles.dart';

class MainTextFormField extends StatefulWidget {
  const MainTextFormField({
    super.key,
    this.controller,
    this.hint,
    this.maxTextLines = 1,
    this.validator,
    this.ispassword = false,
    this.colorFill,
    this.label,
    this.prefixIcon,
    this.prefixWidget,
    this.sufixIcon,
    this.sufixWidget,
    this.textColor,
    this.textInputNext,
    this.onFieldSubmitted,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.initialValue,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final int maxTextLines;
  final String? Function(String?)? validator;
  final bool ispassword;
  final Color? colorFill;
  final String? label;
  final String? prefixIcon;
  final Widget? prefixWidget;
  final String? sufixIcon;
  final Widget? sufixWidget;
  final Color? textColor;
  final TextInputAction? textInputNext;
  final void Function(String)? onFieldSubmitted;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  @override
  State<MainTextFormField> createState() => _MainTextFormFieldState();
}

class _MainTextFormFieldState extends State<MainTextFormField> {
  late bool _isObscure;

  @override
  void initState() {
    super.initState();
    _isObscure = widget.ispassword;
  }

  void _toggleObscure() => setState(() => _isObscure = !_isObscure);

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16.r);

    return Container(
      decoration: buildMainInputBoxDecoration(
        context,
        borderRadius: borderRadius,
        colorFill: widget.colorFill,
      ),
      child: TextFormField(
        controller: widget.controller,
        initialValue: widget.controller == null ? widget.initialValue : null,
        obscureText: widget.ispassword ? _isObscure : false,
        validator: widget.validator,
        maxLines: widget.ispassword ? 1 : widget.maxTextLines,
        textInputAction: widget.textInputNext,
        onFieldSubmitted: widget.onFieldSubmitted,
        onChanged: widget.onChanged,
        keyboardType: widget.keyboardType,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        style: AppFontStyles.font14RegularInput(context),
        decoration: buildMainInputDecoration(
          context,
          borderRadius: borderRadius,
          hint: widget.hint,
          label: widget.label,
          prefixIcon: widget.prefixIcon,
          prefixWidget: widget.prefixWidget,
          sufixIcon: widget.sufixIcon,
          sufixWidget: widget.sufixWidget,
          isPassword: widget.ispassword,
          isObscure: _isObscure,
          onToggleObscure: _toggleObscure,
        ),
      ),
    );
  }
}
