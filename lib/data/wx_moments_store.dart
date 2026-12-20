import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_persist.dart';

/// 朋友圈动态（对标 wechat_moment 表）
class MomentItem {
  final String id;
  final String name;
  final String avatar;
  final String text;

  /// 配图（对标 wechat_moment_img 表 MSG_CONTENT 列表，最多 9 张）
  final List<String> images;

  /// 发布时间（对标 UPDATE_TIME），展示时按原版规则计算
  final DateTime? createdAt;

  /// 所在位置（对标 tv_address，如「北京・朝阳区」）
  final String? location;
  bool likedByMe;
  final List<String> likes;
  final List<String> comments;
  final bool isMine;

  MomentItem({
    required this.id,
    required this.name,
    required this.avatar,
    required this.text,
    List<String>? images,
    this.createdAt,
    this.location,
    List<String>? likes,
    List<String>? comments,
    this.likedByMe = false,
    this.isMine = false,
  })  : images = images ?? [],
        likes = likes ?? [],
        comments = comments ?? [];

  MomentItem copyWith({
    String? name,
    String? avatar,
    String? text,
    List<String>? images,
    DateTime? createdAt,
    String? location,
    bool? likedByMe,
    List<String>? likes,
    List<String>? comments,
    bool? isMine,
  }) {
    return MomentItem(
      id: id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      text: text ?? this.text,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      location: location ?? this.location,
      likedByMe: likedByMe ?? this.likedByMe,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      isMine: isMine ?? this.isMine,
    );
  }

  static String _p2(int v) => v.toString().padLeft(2, '0');
  static String _hm(DateTime t) => '${_p2(t.hour)}:${_p2(t.minute)}';

  /// 朋友圈列表时间（对标 MomentsPicVideoActivity.setTime）：
  /// 跨年/跨月/隔天超过 1 天 → 「yyyy年M月d日 HH:mm」；
  /// 隔天 1 天 → 「昨天 HH:mm」；同天不同小时 → 「X小时前 HH:mm」；同小时 → 「X分钟前 HH:mm」
  static String listTime(DateTime? t) {
    if (t == null) return '';
    final now = DateTime.now();
    final diffYear = t.year != now.year;
    final diffMonth = t.month != now.month;
    final diffDay = t.day != now.day;
    if (diffYear || diffMonth || (diffDay && now.day - t.day > 1)) {
      return '${t.year}年${t.month}月${t.day}日 ${_hm(t)}';
    }
    if (diffDay) {
      final d = now.day - t.day;
      if (d == 1) return '1天前';
      return '昨天 ${_hm(t)}';
    }
    if (t.hour != now.hour) return '${now.hour - t.hour}小时前 ${_hm(t)}';
    final mins = now.minute - t.minute;
    return '${mins < 1 ? 1 : mins}分钟前 ${_hm(t)}';
  }

  /// 朋友圈详情页时间（对标 MomentsDetailActivity.getTime）：
  /// 同天 → 「HH:mm」；昨天 → 「昨天 HH:mm」；否则 → 「yyyy年M月d日 HH:mm」
  static String detailTime(DateTime? t) {
    if (t == null) return '';
    final now = DateTime.now();
    final diffYear = t.year != now.year;
    final diffMonth = t.month != now.month;
    final diffDay = t.day != now.day;
    if (!diffYear && !diffMonth && (!diffDay || now.day - t.day <= 1)) {
      return diffDay ? '昨天 ${_hm(t)}' : _hm(t);
    }
    return '${t.year}年${t.month}月${t.day}日 ${_hm(t)}';
  }

  /// 评论时间（对标 qz0.getMomentDetailTime）：同天 → 「HH:mm」，否则 → 「yyyy年M月d日 HH:mm」
  static String commentTime(DateTime? t) {
    if (t == null) return '';
    final now = DateTime.now();
    if (t.year == now.year && t.month == now.month && t.day == now.day) {
      return _hm(t);
    }
    return '${t.year}年${t.month}月${t.day}日 ${_hm(t)}';
  }
}

/// 微信朋友圈可变数据层（内存态），对标原 APK moments 相关表。
class WxMomentsStore extends ChangeNotifier {
  WxMomentsStore._();
  static final WxMomentsStore instance = WxMomentsStore._();

  final List<MomentItem> _moments = [];

  /// 朋友圈封面背景图（点击封面从相册更换）
  String? coverPath;
  void setCover(String path) {
    coverPath = path;
    notifyListeners();
  }

  List<MomentItem> get moments => _moments;

  MomentItem? byId(String id) {
    for (final m in _moments) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// 预置初始数据（首次访问时填充）
  bool _inited = false;
  void ensureInit(List<MomentItem> defaults) {
    if (_inited) return;
    _inited = true;
    _moments.addAll(defaults);
  }

  /// 新建一条动态（发表），插到列表头部
  void addMoment(MomentItem m) {
    _moments.insert(0, m);
    notifyListeners();
  }

  /// 修改某条动态内容（对标 MomentEditActivity：编辑后 UPDATE_TIME = 当前时间）
  void updateMoment(String id, {String? text, List<String>? images}) {
    final i = _moments.indexWhere((m) => m.id == id);
    if (i < 0) return;
    _moments[i] = _moments[i].copyWith(
        text: text,
        images: images,
        createdAt: DateTime.now());
    notifyListeners();
  }

  /// 删除一条动态
  void deleteMoment(String id) {
    _moments.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  /// 替换点赞列表（对标 lc2 确定回调 / 一键点赞 oneKeyDeal：先删后插、整体替换）
  void setLikes(String id, List<String> names, {required String selfName}) {
    final i = _moments.indexWhere((m) => m.id == id);
    if (i < 0) return;
    _moments[i] = _moments[i].copyWith(
        likes: List<String>.from(names), likedByMe: names.contains(selfName));
    notifyListeners();
  }

  /// 切换「我」的点赞
  void toggleLike(String id, String selfName) {
    final i = _moments.indexWhere((m) => m.id == id);
    if (i < 0) return;
    final m = _moments[i];
    if (m.likedByMe) {
      m.likes.remove(selfName);
    } else {
      m.likes.insert(0, selfName);
    }
    m.likedByMe = !m.likedByMe;
    notifyListeners();
  }

  /// 添加一条评论（对标 FriendsCommentsActivity 发表：支持「回复某人」格式）
  void addCommentEx(String id,
      {required String sender, String? replyTo, required String content}) {
    final i = _moments.indexWhere((m) => m.id == id);
    if (i < 0) return;
    _moments[i].comments.add((replyTo == null || replyTo.isEmpty)
        ? '$sender：$content'
        : '$sender回复$replyTo：$content');
    notifyListeners();
  }

  /// 添加一条评论（我发的，简化入口）
  void addComment(String id, String selfName, String content) {
    addCommentEx(id, sender: selfName, content: content);
  }

  /// 清空点赞
  void clearLikes(String id) {
    final i = _moments.indexWhere((m) => m.id == id);
    if (i < 0) return;
    _moments[i].likes.clear();
    _moments[i].likedByMe = false;
    notifyListeners();
  }

  /// 从持久化恢复（AppPersist.loadMoments 调用）：
  /// 置 _inited 防止 ensureInit 再用默认数据覆盖
  void restoreFromPersist(List<MomentItem> list, String? cover) {
    _inited = true;
    _moments
      ..clear()
      ..addAll(list);
    coverPath = cover;
  }

  /// 加载中标志：load 时不触发 save
  bool persistLoading = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveMoments();
    });
  }
}
