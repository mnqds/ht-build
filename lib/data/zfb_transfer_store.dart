import 'dart:async';

import 'package:flutter/foundation.dart';

import '../res/r_img.dart';
import 'app_persist.dart';
import 'zfb_theme_store.dart';

/// 单条转账记录（转账页「转账成功」卡 + 最近联系人列表共用）。
class TransferRecord {
  int moneyCents; // 金额（分）
  int dateMs; // 转账时间 ms
  String receiver; // 收款方（如 TestBZ(**思)）
  String avatar; // 头像 assets 路径
  String note; // 给 TA 备注

  TransferRecord({
    required this.moneyCents,
    required this.dateMs,
    required this.receiver,
    this.avatar = '',
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'moneyCents': moneyCents,
        'dateMs': dateMs,
        'receiver': receiver,
        'avatar': avatar,
        'note': note,
      };

  factory TransferRecord.fromJson(Map<String, dynamic> m) => TransferRecord(
        moneyCents: m['moneyCents'] as int? ?? 0,
        dateMs: m['dateMs'] as int? ?? 0,
        receiver: m['receiver'] as String? ?? '',
        avatar: m['avatar'] as String? ?? '',
        note: m['note'] as String? ?? '',
      );
}

/// 支付宝「转账」页数据（对标原版，全部可编辑 + 持久化）。
class ZfbTransferStore extends ChangeNotifier {
  ZfbTransferStore._();
  static final ZfbTransferStore instance = ZfbTransferStore._();

  final List<TransferRecord> records = [
    TransferRecord(
      moneyCents: 8800,
      dateMs: DateTime(2026, 12, 11).millisecondsSinceEpoch,
      receiver: 'TestBZ(**思)',
      avatar: RImg.rrAvatarFriend,
      note: '',
    ),
  ];

  /// 最近一笔（「转账成功」卡展示）
  TransferRecord? get featured => records.isEmpty ? null : records.first;

  void add(TransferRecord r) {
    records.insert(0, r);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= records.length) return;
    records.removeAt(index);
    notifyListeners();
  }

  void _mutate(int index, void Function(TransferRecord) f) {
    if (index < 0 || index >= records.length) return;
    f(records[index]);
    notifyListeners();
  }

  void updateMoney(int index, int fen) =>
      _mutate(index, (r) => r.moneyCents = fen);

  void updateDate(int index, int ms) => _mutate(index, (r) => r.dateMs = ms);

  void updateReceiver(int index, String s) {
    final v = s.trim();
    if (v.isEmpty) return;
    _mutate(index, (r) => r.receiver = v);
  }

  void updateNote(int index, String s) =>
      _mutate(index, (r) => r.note = s.trim());

  void updateAvatar(int index, String avatar) =>
      _mutate(index, (r) => r.avatar = avatar);

  // ---------- 持久化 ----------
  bool persistLoading = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveZfbTransfer();
    });
  }

  // ---------- 格式化 ----------
  static String fmtMoney(int cents) => ZfbThemeStore.fmtMoney(cents);

  /// MM-dd（转账成功卡右上角日期）
  static String fmtMd(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final p = (int v) => v.toString().padLeft(2, '0');
    return '${p(d.month)}-${p(d.day)}';
  }

  /// yyyy-MM-dd（联系人行日期）
  static String fmtYmd(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final p = (int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${p(d.month)}-${p(d.day)}';
  }
}
