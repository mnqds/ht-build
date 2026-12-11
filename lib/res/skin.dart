/// skin.dart — iOS 副本的设计取值表
///
/// 对标源：咻一秀 1.3.6（原生 ObjC，`simulater` 37 MB）
/// 说明：本工程为 iOS 专属副本（social_ios），这里的值就是 iOS 侧最终取值；
///      安卓副本（social_android）保持原值不动。
///
/// 设计基准：360 设计宽（与现有 AppScale/ZfbScale 一致）
library;

import 'package:flutter/material.dart';

class Skin {
  Skin._();

  // ── 字号（iOS HIG 档位：11 / 12 / 13 / 15 / 17 / 20 / 22 / 28 / 34）
  static const double fzCaption2 = 11;
  static const double fzCaption1 = 12;
  static const double fzFootnote = 13;
  static const double fzSubhead = 15; // 原 14 → 15
  static const double fzBody = 17; // 原 16 → 17
  static const double fzTitle3 = 20;
  static const double fzTitle2 = 22;
  static const double fzTitle1 = 28;
  static const double fzLarge = 34;

  // ── 行高（0 表示不注入 height，保持字体默认度量）
  static const double lineBody = 1.30;
  static const double lineBubble = 1.15;
  static const double lineTitle = 1.20;
  static const double lineNone = 0;

  // ── 字距（微信正文有轻微正字距）
  static const double lsBody = 0.2;
  static const double lsNone = 0;

  // ── 圆角（收敛到 4 档）
  static const double rXs = 2;
  static const double rSm = 4; // 微信气泡
  static const double rMd = 8;
  static const double rLg = 12; // 弹窗/底部菜单

  // ── 图标（只允许这几档，全部偶数）
  static const double iconXs = 12;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double touchMin = 44; // iOS HIG 最小点击热区

  // ── 间距（4 的倍数阶梯）
  static const double sp2 = 2;
  static const double sp4 = 4;
  static const double sp8 = 8;
  static const double sp12 = 12;
  static const double sp16 = 16;
  static const double sp20 = 20;
  static const double sp24 = 24;
  static const double sp32 = 32;

  // ── 气泡几何（对标微信：圆角 4、尖角 6×10、内边距 12×10、最大宽 0.68 屏宽）
  static const double bubbleRadius = 4;
  static const double bubbleTailW = 6;
  static const double bubbleTailH = 10;
  static const EdgeInsets bubblePadding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);
  static const double bubbleMaxWidthFactor = 0.68;

  // ── 阴影（3 档，替换现有的 12 处散值）
  static const List<BoxShadow> shadowCard = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> shadowBubble = [
    BoxShadow(color: Color(0x08000000), blurRadius: 2, offset: Offset(0, 0.5)),
  ];
  static const List<BoxShadow> shadowSheet = [
    BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, -2)),
  ];

  // ── 底部菜单 / 弹窗形态
  static const double sheetRadius = 12;
  static const bool sheetHandle = true; // iOS 顶部指示条
  static const Color barrierColor = Color(0x66000000);

  // ── 全局缩放（当前 iOS 仍沿用现有 Transform.scale；
  //    改成 1.0 需要同一批补 S.w() 换算，否则整体缩水 8%，
  //    故默认关闭，开关置 true 前先做三机型截图对比）
  static const bool usePtLayout = false;
}
