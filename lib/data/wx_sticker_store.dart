import 'package:flutter/foundation.dart';

import 'app_persist.dart';

/// 微信「表情包」（自定义表情）存储。
///
/// 对标 22.apk WechatDetailActivity 表情包区（适配器 my0，GridLayoutManager 5 列，
/// 单元格 item_wechat_detail_sticker 80×80dp、图片 60×60dp）。原版是通过
/// WechatDetailViewModel.uploadFace 上传到服务器后插入列表；本项目无后端，
/// 改为本地持久化（SharedPreferences，key persist_wx_stickers_v1）。
class WxStickerStore extends ChangeNotifier {
  WxStickerStore._();

  static final WxStickerStore instance = WxStickerStore._();

  /// 表情包图片本地路径（最新添加的在前，对应原版 o.add(0, faceResponse)）
  final List<String> items = [];

  void add(String path) {
    items.insert(0, path);
    notifyListeners();
    AppPersist.instance.saveWxStickers();
  }

  /// 长按删除（对标 my0.OnImageDelete → NormalDialog「是否删除当前表情」→
  /// WechatDetailViewModel.deleteFaceList）
  void removeAt(int index) {
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
    notifyListeners();
    AppPersist.instance.saveWxStickers();
  }

  /// 启动时从本地恢复（不触发保存）
  void replaceAll(List<String> list) {
    items
      ..clear()
      ..addAll(list);
    notifyListeners();
  }
}
