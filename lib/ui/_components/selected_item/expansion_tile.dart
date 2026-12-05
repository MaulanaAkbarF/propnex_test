import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constant_values/constant_asset.dart';
import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../_other_custom_components/container/custom_container.dart';
import '../custom_subwidget/on_validation_warning.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

enum ExpansionActions {
  expand,
  collapse;

  @Deprecated('Gunakan ExpansionActions.expand')
  // ignore: constant_identifier_names
  static const ExpansionActions EXPAND = expand;
  @Deprecated('Gunakan ExpansionActions.collapse')
  // ignore: constant_identifier_names
  static const ExpansionActions COLLAPSE = collapse;
}

class CustomExpansionTile extends StatefulWidget {
  final String? initialText;
  final List<Expansion> expansionList;
  final TextStyle? textStyle;
  final Widget? child;
  final Icon? iconList;
  final TextStyle? styleList;
  final double? maxHeight;
  final bool? canItemBeSelected;
  final bool? enabled;
  final bool? isRequired;
  final FormFieldValidator<bool>? validator;
  final void Function(Expansion) onSelected;

  const CustomExpansionTile({
    super.key,
    this.initialText,
    required this.expansionList,
    this.textStyle,
    this.child,
    this.iconList,
    this.styleList,
    this.maxHeight,
    this.canItemBeSelected = true,
    this.enabled,
    this.isRequired = true,
    this.validator,
    required this.onSelected
  });

  @override
  State<CustomExpansionTile> createState() => _CustomExpansionTileState();
}

class _CustomExpansionTileState extends State<CustomExpansionTile> {
  late bool isSelected;
  late String selectedItemText;

  @override
  void initState() {
    isSelected = false;
    selectedItemText = widget.initialText ?? "Choose one";
    if (widget.initialText != null) {
      isSelected = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      selectedItemText = widget.initialText ?? context.tr('layout_widgets.select_one');
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      initialValue: isSelected,
      /// Pakai widget Form dan deklarasikan global key-nya untuk mengaktifkan validator.
      /// Global key dideklarasikan masing-masing pada setiap form
      validator: widget.validator ?? ((widget.isRequired == false) ? null : (value){
        if (value == null || !value) return context.tr('info_global.warning_validatorchooseone');
        return null;
      }),
      builder: (FormFieldState<bool> formFieldState) {
        return Opacity(
          opacity: widget.enabled != null && widget.enabled == false ? .5 : 1.0,
          child: Column(
            children: [
              ExpansionTile(
                expansionAnimationStyle: AnimationStyle(
                  curve: Curves.easeInOutCubic,
                  duration: Duration(milliseconds: 600),
                  reverseCurve: Curves.easeInOutCubic,
                  reverseDuration: Duration(milliseconds: 300),
                ),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(top: paddingMid),
                enabled: widget.enabled ?? true,
                showTrailingIcon: widget.enabled ?? true,
                shape: InputBorder.none,
                title: Container(
                  padding: const EdgeInsets.only(bottom: paddingMid),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: ThemeColors.grey(context),),
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(radiusSquare)),
                    child: Padding(
                      padding: const EdgeInsets.all(paddingMid),
                      child: CText(text: selectedItemText, style: widget.textStyle != null ? widget.textStyle!
                        : TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.blueHighContrast(context))),
                    ),
                  ),
                ),
                children: [
                  Container(
                    width: double.infinity,
                    constraints: BoxConstraints(maxHeight: getMediaQueryHeight(context, size: widget.maxHeight ?? .5)),
                    padding: EdgeInsets.all(paddingNear),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radiusSquare),
                      border: Border.all(
                        color: ThemeColors.greyVeryLowContrast(context),
                        width: 1,
                      )
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: widget.child != null ? widget.child! : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: widget.expansionList.map((item){
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(radiusSquare * .5),
                            child: Material(
                              type: MaterialType.transparency,
                              child: InkWell(
                                onTap: (){
                                  if (widget.canItemBeSelected == true){
                                    widget.onSelected(item);
                                    setState(() {
                                      selectedItemText = item.text;
                                      isSelected = true;
                                      formFieldState.didChange(true);
                                      formFieldState.validate();
                                    });
                                  }
                                },
                                child: Padding(
                                  padding: EdgeInsets.all(paddingMid),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      if (widget.iconList != null) ...[
                                        widget.iconList!,
                                        RowDivider(space: paddingMid)
                                      ],
                                      Expanded(child: CText(text: item.text, style: widget.styleList != null ? widget.styleList!
                                          : TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.blueHighContrast(context)))),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                    ),
                  ))
                ],
              ),
              if (formFieldState.hasError) OnValidationWarning(form: formFieldState,
                  message: formFieldState.errorText ?? context.tr('info_global.warning_validatorchooseone')),
            ],
          ),
        );
      }
    );
  }
}

class CustomInfoExpansionTile extends StatefulWidget {
  final String? initialText;
  final TextStyle? textStyle;
  final Color? backgroundColor;
  final Color? borderColor;
  final Widget? leading;
  final Widget? trailing;
  final Widget? childInfo;
  final Widget? bottomInfo;
  final double? maxHeight;
  final bool? initiallyExpanded;
  final bool? enabled;
  final bool? useShadow;
  final bool? useContainer;
  final Color? shadowColor;
  final Offset? shadowOffset;
  final double? shadowBlurRadius;
  final double? paddingSize;
  final bool? isRequired;
  final bool autoCollapse;
  final bool showTrailingIcon;
  final FormFieldValidator<bool>? validator;
  final Function()? onExpansionClicked;

  const CustomInfoExpansionTile({
    super.key,
    this.initialText,
    this.textStyle,
    this.backgroundColor,
    this.borderColor,
    this.leading,
    this.trailing,
    this.childInfo,
    this.bottomInfo,
    this.maxHeight,
    this.initiallyExpanded,
    this.enabled,
    this.useShadow = true,
    this.useContainer = true,
    this.shadowColor,
    this.shadowOffset,
    this.shadowBlurRadius,
    this.paddingSize,
    this.isRequired = true,
    this.autoCollapse = false,
    this.showTrailingIcon = true,
    this.validator,
    this.onExpansionClicked
  });

  @override
  State<CustomInfoExpansionTile> createState() => CustomInfoExpansionTileState();
}

class CustomInfoExpansionTileState extends State<CustomInfoExpansionTile> with SingleTickerProviderStateMixin {
  final ExpansibleController _expansionController = ExpansibleController();
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late bool isSelected;
  late String selectedItemText;

  @override
  void initState() {
    isSelected = false;
    selectedItemText = widget.initialText ?? context.tr('layout_widgets.select_one');

    _controller = AnimationController(duration: Duration(milliseconds: 500), value: (widget.initiallyExpanded ?? false) ? 1.0 : 0.0, vsync: this);
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic));
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _expansionController.dispose();
    super.dispose();
  }

  void _handleAnimationRotationWhenExpansionChanged(bool isExpanded) {
    if (widget.onExpansionClicked != null) widget.onExpansionClicked!();
    if (isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void handleExpansionAction(ExpansionActions action){
    switch (action){
      case ExpansionActions.expand: _expansionController.expand();
      case ExpansionActions.collapse: _expansionController.collapse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        splashColor: ThemeColors.primary(context).withValues(alpha: .05),
        highlightColor: ThemeColors.primary(context).withValues(alpha: .3),
      ),
      child: Opacity(
        opacity: widget.enabled != null && widget.enabled == false ? .5 : 1.0,
        child: widget.useContainer != null && widget.useContainer == true ? CustomContainerInfo(
          backgroundColor: widget.backgroundColor,
          borderColor: widget.borderColor,
          useShadow: widget.useShadow,
          shadowColor: widget.shadowColor,
          shadowOffset: widget.shadowOffset,
          shadowBlurRadius: widget.shadowBlurRadius,
          paddingSize: widget.paddingSize,
          child: Column(
            children: [
              ExpansionTile(
                controller: _expansionController,
                initiallyExpanded: widget.initiallyExpanded ?? false,
                onExpansionChanged: _handleAnimationRotationWhenExpansionChanged,
                expansionAnimationStyle: AnimationStyle(
                  curve: Curves.easeInOutCubic,
                  duration: Duration(milliseconds: 500),
                  reverseCurve: Curves.easeInOutCubic,
                  reverseDuration: Duration(milliseconds: 250),
                ),
                leading: widget.leading,
                tilePadding: EdgeInsets.symmetric(vertical: paddingNear * .5),
                minTileHeight: heightShort,
                dense: true,
                enabled: widget.enabled ?? true,
                showTrailingIcon: widget.enabled ?? widget.showTrailingIcon,
                trailing: AnimatedBuilder(
                  animation: _rotationAnimation,
                  builder: (context, child) => Transform.rotate(angle: _rotationAnimation.value * 3.14159, child: child),
                  child: widget.trailing ?? loadImageAssetSVG(path: iconLogoSVG),
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSharp)),
                collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusTriangle)),
                title: Padding(
                  padding: widget.leading != null ? EdgeInsets.zero : EdgeInsets.only(left: paddingNear),
                  child: SizedBox(
                    width: double.infinity,
                    child: CText(text: selectedItemText, style: widget.textStyle != null ? widget.textStyle!
                      : TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.w600, color: ThemeColors.typographyVeryHighContrast(context))),
                  ),
                ),
                children: [
                  SizedBox(
                    child: widget.childInfo
                  )
                ],
              ),
              if (widget.bottomInfo != null)...[
                widget.bottomInfo!
              ]
            ],
          ),
        ) : Column(
          children: [
            ExpansionTile(
              controller: _expansionController,
              initiallyExpanded: widget.initiallyExpanded ?? false,
              onExpansionChanged: _handleAnimationRotationWhenExpansionChanged,
              expansionAnimationStyle: AnimationStyle(
                curve: Curves.easeInOutCubic,
                duration: Duration(milliseconds: 500),
                reverseCurve: Curves.easeInOutCubic,
                reverseDuration: Duration(milliseconds: 250),
              ),
              leading: widget.leading,
              tilePadding: EdgeInsets.symmetric(horizontal: paddingMid, vertical: paddingNear),
              minTileHeight: heightShort,
              dense: true,
              enabled: widget.enabled ?? true,
              showTrailingIcon: widget.enabled ?? true,
              trailing: AnimatedBuilder(
                animation: _rotationAnimation,
                builder: (context, child) => Transform.rotate(angle: _rotationAnimation.value * 3.14159, child: child),
                child: widget.trailing ?? loadImageAssetSVG(path: iconLogoSVG),
              ),
              collapsedBackgroundColor: ThemeColors.primaryLowFillTransparent(context),
              backgroundColor: widget.backgroundColor ?? ThemeColors.primary(context).withValues(alpha: .2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusTriangle)),
              collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusTriangle)),
              title: SizedBox(
                width: double.infinity,
                child: CText(text: selectedItemText, style: widget.textStyle != null ? widget.textStyle!
                    : TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.w600, color: ThemeColors.typographyVeryHighContrast(context))),
              ),
              children: [
                GestureDetector(
                  onTap: () {
                    if (widget.autoCollapse){
                      _expansionController.collapse();
                      _controller.reverse();
                    }
                  },
                  child: SizedBox(
                    child: widget.childInfo
                  ),
                )
              ],
            ),
            if (widget.bottomInfo != null)...[
              widget.bottomInfo!
            ]
          ],
        ),
      ),
    );
  }
}

class Expansion {
  static int _counter = 0;
  int id;
  String text;

  Expansion({required this.text}) : id = _counter++;

  factory Expansion.fromJson(Map<String, dynamic> json) => Expansion(text: json['text'])..id = json['id'];
  Map<String, dynamic> toJson() => {'id': id, 'text': text};
}
