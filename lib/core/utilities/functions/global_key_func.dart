import 'package:flutter/material.dart';

import '../../../ui/_components/custom_text/realtime_price_update.dart';
import '../../../ui/_components/selected_item/checkbox.dart';
import '../../constant_values/constant_int_and_double.dart';

GlobalKey<CustomCheckboxOnlyState>? getCheckboxKey(Map<String, GlobalKey<CustomCheckboxOnlyState>> checkboxKey, int key, {String? secondKey}) {
  final keyId = 'keyId_$key${secondKey != null ? "_$secondKey" : ""}';
  if (!checkboxKey.containsKey(keyId)) {
    checkboxKey[keyId] = GlobalKey<CustomCheckboxOnlyState>();
  }
  return checkboxKey[keyId];
}

GlobalKey<RealtimePriceUpdateState>? getRpuKey(Map<String, GlobalKey<RealtimePriceUpdateState>> rpuKeys, int key, {String? secondKey}) {
  final keyId = 'keyId_$key${secondKey != null ? "_$secondKey" : ""}';
  if (!rpuKeys.containsKey(keyId)) {
    rpuKeys[keyId] = GlobalKey<RealtimePriceUpdateState>();
  }
  return rpuKeys[keyId];
}

Widget buildRealtimePriceUpdateLayout(BuildContext context, GlobalKey<RealtimePriceUpdateState>? rpuKey, String initValue, {String? title, double? percent}){
  return Padding(
    padding: const EdgeInsets.only(top: spaceVeryNear),
    child: RealtimePriceUpdate(key: rpuKey ?? UniqueKey(), initValue: initValue, title: title, percent: percent),
  );
}