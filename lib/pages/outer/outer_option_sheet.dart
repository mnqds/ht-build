import 'package:flutter/material.dart';

/// 星图外层通用底部选择弹窗（对标 APP设置 各子项 bottom sheet）。
class OuterOption {
  final String label;
  final String? subtitle;
  final String value;

  const OuterOption(this.label, this.value, {this.subtitle});
}

Future<String?> showOuterOptionSheet(
  BuildContext context, {
  String? header,
  required List<OuterOption> options,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null)
            Container(
              height: 33,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(header,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF9A9A9A),
                      fontFamily: 'SourceHanSans')),
            ),
          for (final o in options)
            InkWell(
              onTap: () => Navigator.of(context).pop(o.value),
              child: Container(
                height: o.subtitle == null ? 38.3 : 43,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: const BoxDecoration(
                  border: Border(
                      top: BorderSide(color: Color(0xFFEDEDED), width: 0.5)),
                ),
                child: o.subtitle == null
                    ? Text(o.label,
                        style: const TextStyle(
                            fontSize: 15.5,
                            color: Color(0xFF171717),
                            fontFamily: 'SourceHanSans'))
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(o.label,
                              style: const TextStyle(
                                  fontSize: 15.5,
                                  color: Color(0xFF171717),
                                  fontFamily: 'SourceHanSans')),
                          const SizedBox(height: 2),
                          Text(o.subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF9A9A9A),
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
              ),
            ),
          Container(height: 8, color: const Color(0xFFF2F2F2)),
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              height: 50,
              alignment: Alignment.center,
              child: const Text('取消',
                  style: TextStyle(
                      fontSize: 15.5,
                      color: Color(0xFF171717),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    ),
  );
}
