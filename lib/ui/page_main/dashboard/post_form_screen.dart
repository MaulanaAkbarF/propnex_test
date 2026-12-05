import 'package:boilerplate_2026/ui/_components/_other_custom_components/container/custom_container.dart';
import 'package:boilerplate_2026/ui/_components/dialog/dialog_loading/custom_loading_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/models/post_model/post_data.dart';
import '../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../core/state_management/providers/auth/user_provider.dart';
import '../../../core/state_management/providers/post/post_provider.dart';
import '../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/functions/system_func.dart';
import '../../_components/button/button_progress/animation_progress.dart';
import '../../_components/custom_scaffold/custom_appbar.dart';
import '../../_components/custom_scaffold/custom_scaffold.dart';
import '../../_components/divider/custom_divider.dart';
import '../../_components/textfield/textfield_form/regular_form.dart';

class PostFormScreen extends StatefulWidget {
  final PostData? post;

  const PostFormScreen({super.key, this.post});

  @override
  State<PostFormScreen> createState() => _PostFormScreenState();
}

class _PostFormScreenState extends State<PostFormScreen> {
  final _inputValidate = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.post?.title ?? '');
    _bodyController = TextEditingController(text: widget.post?.body ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _inputValidate,
      child: Consumer<AppearanceSettingProvider>(
        builder: (context, provider, child) {
          if (provider.isTabletMode.condition) {
            if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
            if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
          }
          return _setPhoneLayout(context);
        },
      ),
    );
  }

  Widget _setPhoneLayout(BuildContext context) {
    return CustomScaffold(
      useSafeArea: true,
      useExtension: true,
      appBar: appBarWidget(context: context, title: context.tr(widget.post == null ? 'posts.create_title' : 'posts.edit_title'), showBackButton: true),
      body: _bodyWidget(context),
    );
  }

  Widget _setTabletLayout(BuildContext context) {
    return CustomScaffold(
      useSafeArea: true,
      useExtension: true,
      appBar: appBarWidget(context: context, title: context.tr(widget.post == null ? 'posts.create_title' : 'posts.edit_title'), showBackButton: true),
      body: _bodyWidget(context),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(vertical: paddingMid),
      children: [
        CustomContainerInfo(
          child: Column(
            children: [
              RegularTextField(
                controller: _titleController,
                labelText: context.tr('posts.title_label'),
                hintText: context.tr('posts.title_hint'),
                maxInput: 100,
                minInput: 3,
                textInputAction: TextInputAction.next,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
              ),
              ColumnDivider(space: spaceMid),
              RegularTextField(
                controller: _bodyController,
                labelText: context.tr('posts.body_label'),
                hintText: context.tr('posts.body_hint'),
                minInput: 3,
                maxInput: 5000,
                minLines: 5,
                maxLines: 10,
                textInputAction: TextInputAction.newline,
                inputFormatters: [LengthLimitingTextInputFormatter(5000)],
              ),
            ],
          ),
        ),
        ColumnDivider(),
        AnimateProgressButton(
          labelButton: context.tr('posts.save_button'),
          enableFirstCapitalize: false,
          onTap: () async => await _savePost(context),
        ),
      ],
    );
  }

  Future<void> _savePost(BuildContext context) async {
    showCustomLoadingDialog(context);
    if (!_inputValidate.currentState!.validate()) return;
    hideKeyboard();
    final provider = PostProvider.read(context);
    if (provider == null) return;
    final result = widget.post == null
      ? await provider.createPost(context, userId: UserProvider.read(context)?.user?.id ?? 1, title: _titleController.text.trim(), body: _bodyController.text.trim())
      : await provider.updatePost(context, widget.post!.copyWith(title: _titleController.text.trim(), body: _bodyController.text.trim()));
    hideCustomLoadingDialog(context);
    if (result != null && context.mounted) Navigator.pop(context, result);
  }
}
