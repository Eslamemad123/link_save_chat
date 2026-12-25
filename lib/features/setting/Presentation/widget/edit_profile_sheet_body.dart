import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/components/buttons/main_button.dart';
import 'package:link_savw_chat/components/inputs/main_text_form_field.dart';
import 'package:link_savw_chat/core/extentions/show_dialoges.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/services/cloudinary/image_upload.dart';

import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import 'edit_profile_avatar_picker.dart';

class EditProfileSheetBody extends StatefulWidget {
  const EditProfileSheetBody({super.key});

  @override
  State<EditProfileSheetBody> createState() => _EditProfileSheetBodyState();
}

class _EditProfileSheetBodyState extends State<EditProfileSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  String? _initialPhotoUrl;
  File? _pickedFile;
  bool _removePhoto = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileCubit>().state.user;
    _name = user?.name ?? '';
    _initialPhotoUrl = user?.photoUrl;
  }

  Future<void> _pickImage() async {
    final hasCurrent = !_removePhoto && (_initialPhotoUrl?.isNotEmpty ?? false);
    final result = await pickChatImage(context: context, hasImage: _pickedFile != null || hasCurrent);
    if (result == null || !mounted) return;
    setState(() {
      if (result.isRemoved) {
        _pickedFile = null;
        _removePhoto = true;
      } else if (result.file != null) {
        _pickedFile = result.file;
        _removePhoto = false;
      }
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final error = await context.read<ProfileCubit>().updateProfile(
      name: _name,
      newImageFile: _pickedFile,
      removePhoto: _removePhoto,
    );
    if (!mounted) return;
    if (error != null) {
      showMyDialog(context, error);
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(LocaleKeys.profileUpdated.tr())));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditProfileAvatarPicker(name: _name, photoUrl: _removePhoto ? null : _initialPhotoUrl, localFile: _pickedFile, onTap: _pickImage),
          SizedBox(height: 20.h),
          MainTextFormField(
            initialValue: _name,
            hint: LocaleKeys.displayName.tr(),
            prefixWidget: const Icon(Icons.person_outline_rounded),
            onChanged: (value) => _name = value,
            validator: (v) => (v == null || v.trim().isEmpty) ? LocaleKeys.enterName.tr() : null,
          ),
          SizedBox(height: 20.h),
          BlocSelector<ProfileCubit, ProfileState, bool>(
            selector: (state) => state.isSaving,
            builder: (_, isSaving) => MainButton(buttonText: LocaleKeys.saveChanges.tr(), isLoading: isSaving, onPressed: _save),
          ),
        ],
      ),
    );
  }
}
