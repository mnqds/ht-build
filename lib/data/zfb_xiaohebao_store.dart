import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'app_persist.dart';

/// 单个小荷包。
class Hebao {
  String name; // 荷包名称
  int cents; // 金额（分）
  int incomeCents; // 累计收益（分）
  String emoji; // 标题前 emoji
  String bg; // 卡片背景图（assets 路径）
  List<String> avatars; // 成员头像（assets 路径），2 个

  Hebao({
    required this.name,
    required this.cents,
    this.incomeCents = 0,
    this.emoji = '🏠',
    this.bg = '',
    this.avatars = const [],
  });

  Hebao copy() => Hebao(
        name: name,
        cents: cents,
        incomeCents: incomeCents,
        emoji: emoji,
        bg: bg,
        avatars: List.from(avatars),
      );
}

/// 可选卡片背景图（assets 路径，真实照片）
const List<String> kHebaoBgOptions = [
  'assets/images/avatar/random/1.jpg',
  'assets/images/avatar/random/2.jpg',
  'assets/images/avatar/random/3.jpg',
  'assets/images/avatar/random/4.jpg',
  'assets/images/avatar/random/5.jpg',
  'assets/images/avatar/random/6.jpg',
  'assets/images/avatar/random/7.jpg',
  'assets/images/avatar/random/8.jpg',
];

/// 可选成员头像（assets 路径）
const List<String> kHebaoAvatarOptions = [
  'assets/images/avatar/random/10.jpg',
  'assets/images/avatar/random/11.jpg',
  'assets/images/avatar/random/12.jpg',
  'assets/images/avatar/random/13.jpg',
  'assets/images/avatar/random/14.jpg',
  'assets/images/avatar/random/15.jpg',
  'assets/images/avatar/random/16.jpg',
  'assets/images/avatar/random/17.jpg',
];

/// 支付宝小荷包数据（对标晒一晒 APK 小荷包模块）。
/// 单一实例 + ChangeNotifier，页面用 ListenableBuilder 监听刷新。
class ZfbXiaohebaoStore extends ChangeNotifier {
  ZfbXiaohebaoStore._();
  static final ZfbXiaohebaoStore instance = ZfbXiaohebaoStore._();

  final Random _rnd = Random();

  String _randBg() => kHebaoBgOptions[_rnd.nextInt(kHebaoBgOptions.length)];
  String _randAvatar() =>
      kHebaoAvatarOptions[_rnd.nextInt(kHebaoAvatarOptions.length)];

  /// 预设 3 个荷包（对标 APK 默认数据）
  final List<Hebao> list = [
    Hebao(
      name: '为小家攒钱',
      cents: 888888,
      incomeCents: 1280,
      emoji: '🏠',
      bg: kHebaoBgOptions[0],
      avatars: [kHebaoAvatarOptions[0], kHebaoAvatarOptions[1]],
    ),
    Hebao(
      name: '一起去看海',
      cents: 300000,
      incomeCents: 356,
      emoji: '🏝️',
      bg: kHebaoBgOptions[1],
      avatars: [kHebaoAvatarOptions[2], kHebaoAvatarOptions[3]],
    ),
    Hebao(
      name: '约会经费',
      cents: 131452,
      incomeCents: 88,
      emoji: '💖',
      bg: kHebaoBgOptions[2],
      avatars: [kHebaoAvatarOptions[4], kHebaoAvatarOptions[5]],
    ),
  ];

  int _toMoney(String? yuan) {
    if (yuan == null) return 0;
    final d = double.tryParse(yuan);
    if (d == null || !d.isFinite) return -1; // 标识输入有误
    return (d * 100).truncate();
  }

  /// 新建荷包（默认空金额）
  void addHebao(String name, {String yuan = '0'}) {
    final c = _toMoney(yuan);
    if (c < 0) return;
    list.add(Hebao(
      name: name.trim().isEmpty ? '新建小荷包' : name,
      cents: c,
      emoji: '🏠',
      bg: _randBg(),
      avatars: [_randAvatar(), _randAvatar()],
    ));
    notifyListeners();
  }

  /// 修改小荷包名称
  void rename(int index, String name) {
    if (index < 0 || index >= list.length) return;
    list[index].name = name.trim().isEmpty ? list[index].name : name;
    notifyListeners();
  }

  /// 修改标题前的 emoji
  void setEmoji(int index, String emoji) {
    if (index < 0 || index >= list.length) return;
    list[index].emoji = emoji.trim().isEmpty ? list[index].emoji : emoji.trim();
    notifyListeners();
  }

  /// 删除此荷包
  void removeAt(int index) {
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    notifyListeners();
  }

  /// 自定义支付宝小荷包金额
  bool setMoney(int index, String yuan) {
    if (index < 0 || index >= list.length) return false;
    final c = _toMoney(yuan);
    if (c < 0) return false;
    list[index].cents = c;
    notifyListeners();
    return true;
  }

  /// 自定义到账金额（转入，累加到荷包）
  bool addMoney(int index, String yuan) {
    if (index < 0 || index >= list.length) return false;
    final c = _toMoney(yuan);
    if (c < 0) return false;
    list[index].cents += c;
    notifyListeners();
    return true;
  }

  /// 小荷包收益：修改累计收益
  bool setIncome(int index, String yuan) {
    if (index < 0 || index >= list.length) return false;
    final c = _toMoney(yuan);
    if (c < 0) return false;
    list[index].incomeCents = c;
    notifyListeners();
    return true;
  }

  /// 换卡片背景
  void setBg(int index, String bg) {
    if (index < 0 || index >= list.length) return;
    list[index].bg = bg;
    notifyListeners();
  }

  /// 删除一个头像（从左边删，一次删一个，不留痕迹）
  void removeAvatar(int index) {
    if (index < 0 || index >= list.length) return;
    if (list[index].avatars.isEmpty) return;
    list[index].avatars.removeAt(0);
    notifyListeners();
  }

  /// 删除指定位置的成员头像
  void removeAvatarAt(int index, int slot) {
    if (index < 0 || index >= list.length) return;
    if (slot < 0 || slot >= list[index].avatars.length) return;
    list[index].avatars.removeAt(slot);
    notifyListeners();
  }

  /// 添加/替换头像（若已删空则从末尾追加）
  void setAvatar(int index, int avatarIndex, String avatar) {
    if (index < 0 || index >= list.length) return;
    if (avatarIndex < 0) return;
    if (avatarIndex >= list[index].avatars.length) {
      list[index].avatars.add(avatar);
    } else {
      list[index].avatars[avatarIndex] = avatar;
    }
    notifyListeners();
  }

  /// 清空全部荷包
  void clearAll() {
    list.clear();
    notifyListeners();
  }

  /// 持久化加载中标志：load 时不触发 save
  bool persistLoading = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveXiaohebao();
    });
  }

  /// 总金额（分）
  int get totalCents => list.fold(0, (s, e) => s + e.cents);

  /// 分→元，千分位两位小数
  static String fmtMoney(int cents) {
    final v = cents / 100.0;
    final neg = v < 0;
    final s = v.abs().toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      buf.write(intPart[i]);
      final remain = intPart.length - i - 1;
      if (remain > 0 && remain % 3 == 0) buf.write(',');
    }
    return '${neg ? '-' : ''}$buf.${parts[1]}';
  }
}
