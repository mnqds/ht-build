import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../services/pay_sound.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 模拟收款声音：对标原版「小支收款 / 小微收款」自定义到账语音播报页。
class OuterCollectSoundPage extends StatefulWidget {
  const OuterCollectSoundPage({super.key});

  @override
  State<OuterCollectSoundPage> createState() => _OuterCollectSoundPageState();
}

class _OuterCollectSoundPageState extends State<OuterCollectSoundPage> {
  final TextEditingController _amount = TextEditingController(text: '111');
  int _tab = 0; // 0 小支收款（支付宝） 1 小微收款（微信）
  bool _notifyOn = true;
  int _customer = 0; // 0 新顾客 1 老顾客
  int _delaySec = 0;
  bool _looping = false;
  bool _infinite = false;
  int _loopGen = 0;
  double? _minAmt;
  double? _maxAmt;
  final Random _rnd = Random();
  bool _notifyReady = false;
  Future<void>? _prepFuture;

  @override
  void initState() {
    super.initState();
    // 进页即预加载语音片段 + 预先申请通知权限/创建通知通道，播报时零等待
    PaySound.warmUp();
    _prepFuture = _prepareNotifyInternal();
  }

  Future<void> _prepareNotifyInternal() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    bool nativeOk = true;
    try {
      nativeOk = (await _payNotify.invokeMethod<bool>('prepare')) ?? true;
    } catch (_) {}
    if (Platform.isAndroid) {
      try {
        final st = await Permission.notification.status;
        bool ok = st.isGranted;
        if (!ok) {
          final r = await Permission.notification.request();
          ok = r.isGranted;
        }
        _notifyReady = ok;
      } catch (_) {
        _notifyReady = false;
      }
    } else {
      _notifyReady = nativeOk;
    }
  }

  void _toggleNotify() {
    setState(() => _notifyOn = !_notifyOn);
    if (_notifyOn && !_notifyReady) {
      _prepFuture = _prepareNotifyInternal();
    }
  }

  static const _blue = Color(0xFF176CFC);
  static const _boxBg = Color(0xFFF5F5F5);

  /// 原版配色：小支收款 #176CFC，小微收款 #09B855
  Color get _theme => _tab == 0 ? _blue : const Color(0xFF09B855);

  static const _payNotify = MethodChannel('pay_notify');

  String _fmtAmount(String amt) {
    final v = double.tryParse(amt);
    if (v == null) return amt;
    return v.toStringAsFixed(2);
  }

  /// 播报时若已勾选到账通知：按原版样式立即发系统通知（Android 通知栏 / iOS 本地通知）
  /// 权限与通知通道已在进页时预准备，这里不再等待权限查询
  Future<void> _postArrivalNotify(String amt) async {
    if (!_notifyOn) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;
    if (!_notifyReady) {
      await (_prepFuture ??= _prepareNotifyInternal());
      if (!_notifyReady) return;
    }
    final String title;
    final String text;
    if (_tab == 0) {
      title = '支付宝';
      final kind = _customer == 0 ? '新顾客消费' : '老顾客消费';
      text = '你已成功收款${_fmtAmount(amt)}元（$kind）\n已转入余额 店铺下单必备>>';
    } else {
      title = '微信';
      final kind = _customer == 0 ? '个人' : '商家';
      text = '微信支付：${kind}收款码到账 ¥${_fmtAmount(amt)}';
    }
    try {
      await _payNotify.invokeMethod('notify', {'title': title, 'text': text});
    } catch (_) {}
  }

  /// 循环播报期间保持屏幕熄灭后继续运行：
  /// Android 持 PARTIAL_WAKE_LOCK，iOS 播放静音音频 + audio 后台模式
  Future<void> _setKeepAwake(bool on) async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      await _payNotify.invokeMethod(on ? 'keepAwake' : 'releaseAwake');
    } catch (_) {}
  }

  @override
  void dispose() {
    _loopGen++;
    _looping = false;
    _infinite = false;
    _amount.dispose();
    PaySound.stop();
    _setKeepAwake(false);
    super.dispose();
  }

  String get _cleanAmount {
    final t = _amount.text.trim();
    if (t.isEmpty) return '';
    return t.replaceAll(RegExp(r'[^0-9.]'), '');
  }

  /// 解析输入框中的金额范围写法：如 100-200 / 100~200 / 100到200
  List<double>? _parseRange(String raw) {
    final m = RegExp(r'^\s*(\d+(?:\.\d+)?)\s*[-~～到至]\s*(\d+(?:\.\d+)?)\s*$')
        .firstMatch(raw);
    if (m == null) return null;
    final a = double.tryParse(m.group(1)!);
    final b = double.tryParse(m.group(2)!);
    if (a == null || b == null || a <= 0 || b < a) return null;
    return [a, b];
  }

  /// 在金额范围内随机取一个金额（范围两端都是整数时取整数，否则保留两位小数）
  String _formatLoopAmount(double min, double max) {
    final isInt = min == min.roundToDouble() && max == max.roundToDouble();
    if (isInt) {
      return '${min.round() + _rnd.nextInt(max.round() - min.round() + 1)}';
    }
    return (min + _rnd.nextDouble() * (max - min)).toStringAsFixed(2);
  }

  String _nextLoopAmount() {
    final mn = _minAmt, mx = _maxAmt;
    if (mn == null || mx == null) return _cleanAmount;
    return _formatLoopAmount(mn, mx);
  }

  /// 单次播报：系统通知与语音同时触发（通知不等待语音播完才发）
  Future<void> _announceOnce(String amt, {bool fromLoop = false}) async {
    if (amt.isEmpty) {
      if (!fromLoop && mounted) showAppToast(context, '请输入收款金额');
      return;
    }
    if (_delaySec > 0) {
      await Future.delayed(Duration(seconds: _delaySec));
    }
    // 语音与通知同时触发：语音先启动（已预热），通知通道立即下发
    final soundFuture = PaySound.play(amt, wechat: _tab == 1);
    final notifyFuture = _postArrivalNotify(amt);
    await notifyFuture;
    await soundFuture;
  }

  Future<void> _playOnce({String? amtOverride}) async {
    String amt;
    if (amtOverride != null) {
      amt = amtOverride;
    } else {
      final parsed = _parseRange(_amount.text.trim());
      amt = parsed != null
          ? _formatLoopAmount(parsed[0], parsed[1])
          : _cleanAmount;
    }
    await _announceOnce(amt);
  }

  /// 循环播报：串行执行（播完一段再等下一条），避免定时器重叠导致漏播
  Future<void> _runLoop(int gen) async {
    while (mounted && _looping && gen == _loopGen) {
      final amt = _nextLoopAmount();
      if (amt.isEmpty) break;
      await _announceOnce(amt, fromLoop: true);
      if (!mounted || !_looping || gen != _loopGen) break;
      await Future.delayed(const Duration(milliseconds: 1800));
    }
  }

  /// 循环播报前让用户设定/确认金额范围（原版循环播报按范围内随机金额播报）
  Future<List<double>?> _askRange(double fallback) async {
    final minCtrl = TextEditingController(
        text: (_minAmt ?? 1).toStringAsFixed((_minAmt ?? 1) % 1 == 0 ? 0 : 2));
    final maxCtrl = TextEditingController(text: (_maxAmt ?? fallback)
        .toStringAsFixed((_maxAmt ?? fallback) % 1 == 0 ? 0 : 2));
    final res = await showDialog<List<double>>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 40),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('循环播放金额范围',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111111),
                  )),
              const SizedBox(height: 8),
              const Text('每次循环将在该范围内随机播报金额',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF8A8A8A))),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: _rangeField(ctx, minCtrl, '最小金额')),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('—',
                        style: TextStyle(fontSize: 16, color: Color(0xFF888888))),
                  ),
                  Expanded(
                      child: _rangeField(ctx, maxCtrl, '最大金额')),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('取消',
                            style: TextStyle(
                                fontSize: 15, color: Color(0xFF555555))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        final a = double.tryParse(minCtrl.text.trim());
                        final b = double.tryParse(maxCtrl.text.trim());
                        if (a == null || b == null || a <= 0 || b < a) {
                          showAppToast(ctx, '请输入正确的金额范围');
                          return;
                        }
                        Navigator.pop(ctx, [a, b]);
                      },
                      child: Container(
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _theme,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('开始循环',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.white)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    minCtrl.dispose();
    maxCtrl.dispose();
    return res;
  }

  Widget _rangeField(
      BuildContext ctx, TextEditingController ctrl, String label) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF111111)),
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          hintText: label,
          hintStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Color(0xFFAAAAAA)),
        ),
      ),
    );
  }

  Future<bool> _toggleLoop() async {
    if (_looping) {
      setState(_stopAll);
      return false;
    }
    final raw = _amount.text.trim();
    double min, max;
    final parsed = _parseRange(raw);
    if (parsed != null) {
      min = parsed[0];
      max = parsed[1];
    } else {
      final single = double.tryParse(_cleanAmount);
      if (single == null || single <= 0) {
        showAppToast(context, '请输入收款金额或金额范围');
        return false;
      }
      final res = await _askRange(single);
      if (res == null || !mounted) return false;
      min = res[0];
      max = res[1];
    }
    setState(() {
      _minAmt = min;
      _maxAmt = max;
      _looping = true;
    });
    _loopGen++;
    final gen = _loopGen;
    await _setKeepAwake(true);
    if (!mounted || !_looping || gen != _loopGen) {
      // 启动途中已被停止
      await _setKeepAwake(false);
      return false;
    }
    unawaited(_runLoop(gen));
    return true;
  }

  Future<void> _pickDelay() async {
    final labels = ['不延迟', '延迟3秒', '延迟5秒', '延迟10秒'];
    final values = [0, 3, 5, 10];
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        ),
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < labels.length; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(ctx, values[i]),
                child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                          color: i == labels.length - 1
                              ? Colors.transparent
                              : const Color(0xFFEEEEEE),
                          width: 0.5),
                    ),
                  ),
                  child: Text(labels[i],
                      style: TextStyle(
                        fontSize: 16,
                        color: values[i] == _delaySec
                            ? _blue
                            : const Color(0xFF222222),
                        fontWeight: values[i] == _delaySec
                            ? FontWeight.w500
                            : FontWeight.w400,
                      )),
                ),
              ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => _delaySec = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final k = constraints.maxWidth / 360.0;
          final padH = 46.7 * k;
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: Column(
              children: [
                // 顶部蓝色头图（原版实测纯色 #176CFC，高 252.5dp）
                Container(
                  height: 252.5 * k,
                  width: double.infinity,
                  color: _theme,
                  child: Column(
                    children: [
                      SizedBox(height: mq.padding.top + 7 * k),
                      SizedBox(
                        width: double.infinity,
                        height: 46 * k,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              left: 15 * k,
                              top: 0,
                              bottom: 0,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  Navigator.maybePop(context);
                                },
                                child: SizedBox(
                                  width: 34 * k,
                                  child: Center(
                                    child: SecureImage.asset(
                                        'assets/img/ps_back.png',
                                        height: 16 * k,
                                        fit: BoxFit.contain),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _tabItem('小支收款', 0, k),
                                SizedBox(width: 38 * k),
                                _tabItem('小微收款', 1, k),
                              ],
                            ),
                            Positioned(
                              right: 13 * k,
                              top: 0,
                              bottom: 0,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => showAppToast(context, '暂无播报记录'),
                                child: SizedBox(
                                  width: 30 * k,
                                  child: Center(
                                    child: SecureImage.asset(
                                        'assets/img/ps_clock.png',
                                        height: 17 * k,
                                        fit: BoxFit.contain),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 58 * k),
                      Text('自定义播报收款声音',
                          style: TextStyle(
                            fontSize: 20.6 * k,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          )),
                      SizedBox(height: 17.5 * k),
                      Text('输入「金额」可快捷播报，装逼必备~',
                          style: TextStyle(
                            fontSize: 17 * k,
                            height: 1.2,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                          )),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [
                        SizedBox(height: 67.5 * k),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: padH),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _inputBox(k),
                              // 原版输入框左下小水滴指示（指向播报按钮）
                              Positioned(
                                left: 53 * k,
                                bottom: -7.5 * k,
                                child: SizedBox(
                                  width: 12 * k,
                                  height: 9 * k,
                                  child: CustomPaint(
                                      painter: _DropletPainter(_theme)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 14.7 * k),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: padH),
                          child: Row(
                            children: [
                              Expanded(child: _playButton(k)),
                              SizedBox(width: 12 * k),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _toggleLoop,
                                child: Container(
                                  width: 105 * k,
                                  height: 47.3 * k,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _looping ? _theme : _boxBg,
                                    borderRadius: BorderRadius.circular(6 * k),
                                  ),
                                  child: Text(_looping ? '停止循环' : '循环播报',
                                      style: TextStyle(
                                        fontSize: 16.5 * k,
                                        fontWeight: FontWeight.w500,
                                        color: _looping
                                            ? Colors.white
                                            : const Color(0xFF1A1A1A),
                                      )),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 15.3 * k),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: padH),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _pickDelay,
                            child: Container(
                              height: 47.3 * k,
                              width: double.infinity,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _boxBg,
                                borderRadius: BorderRadius.circular(8 * k),
                              ),
                              child: Text(
                                  _delaySec == 0
                                      ? '当前未设置延迟播报'
                                      : '延迟 $_delaySec 秒播报',
                                  style: TextStyle(
                                    fontSize: 15 * k,
                                    color: const Color(0xFF8A8A8A),
                                  )),
                            ),
                          ),
                        ),
                        SizedBox(height: 15.3 * k),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: padH),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _toggleNotify,
                            child: Container(
                              height: 47.3 * k,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 15.3 * k),
                              decoration: BoxDecoration(
                                color: _boxBg,
                                borderRadius: BorderRadius.circular(8 * k),
                              ),
                              child: Row(
                                children: [
                                  SecureImage.asset(
                                    _notifyOn
                                        ? (_tab == 0
                                            ? 'assets/img/ps_checked_ali.png'
                                            : 'assets/img/ps_checked_wx.png')
                                        : 'assets/img/ps_unchecked.png',
                                    width: 17.3 * k,
                                    height: 17.3 * k,
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: 12.7 * k),
                                  Text(_tab == 0 ? '小支到账通知' : '小微到账通知',
                                      style: TextStyle(
                                        fontSize: 15 * k,
                                        color: const Color(0xFF1A1A1A),
                                        fontWeight: FontWeight.w500,
                                      )),
                                  const Spacer(),
                                  Text(_notifyOn ? '已开启' : '已关闭',
                                      style: TextStyle(
                                        fontSize: 15 * k,
                                        color: const Color(0xFF8A8A8A),
                                      )),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 14.7 * k),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _chip(_tab == 0 ? '新顾客消费' : '个人收款', 0, k),
                            SizedBox(width: 14.7 * k),
                            _chip(_tab == 0 ? '老顾客消费' : '商家收款', 1, k),
                          ],
                        ),
                        SizedBox(height: 89 * k),
                      ],
                    ),
                  ),
                ),
                // 底部一键开启无限收款模式
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                      0, 25.7 * k, 0, (mq.padding.bottom + 18) * k),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF7F8FA), Color(0xFFEFF1F5)],
                    ),
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      if (_infinite) {
                        setState(() => _infinite = false);
                        _stopAll();
                        showAppToast(context, '已关闭无限收款模式');
                        return;
                      }
                      final ok = await _toggleLoop();
                      if (!mounted) return;
                      if (ok) {
                        setState(() => _infinite = true);
                        showAppToast(context, '已开启无限收款模式');
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SecureImage.asset(
                            _infinite
                                ? 'assets/img/ps_smile_active.png'
                                : 'assets/img/ps_smile.png',
                            width: 25.3 * k,
                            height: 26 * k,
                            fit: BoxFit.contain),
                        SizedBox(width: 10 * k),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('一键开启无限收款模式',
                                style: TextStyle(
                                  fontSize: 21.5 * k,
                                  height: 1.15,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF111111),
                                )),
                            SizedBox(height: 9 * k),
                            Text('调整好手机音量开始装逼吧~',
                                style: TextStyle(
                                  fontSize: 12 * k,
                                  color: const Color(0xFF8A8A8A),
                                )),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _stopAll() {
    _looping = false;
    _infinite = false;
    _loopGen++;
    PaySound.stop();
    _setKeepAwake(false);
  }

  Widget _tabItem(String label, int index, double k) {
    final active = _tab == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _tab = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(
                fontSize: 17.5 * k,
                height: 1.2,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? Colors.white : const Color(0xF2FFFFFF),
              )),
          SizedBox(height: 5 * k),
          Container(
            width: 64 * k,
            height: active ? 2.4 * k : 0,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputBox(double k) {
    return Container(
      height: 47.3 * k,
      padding: EdgeInsets.only(left: 13 * k, right: 12 * k),
      decoration: BoxDecoration(
        color: _boxBg,
        borderRadius: BorderRadius.circular(8 * k),
      ),
      child: Row(
        children: [
          Text('¥',
              style: TextStyle(
                fontSize: 16 * k,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111111),
              )),
          SizedBox(width: 7 * k),
          Expanded(
            child: TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              style: TextStyle(
                fontSize: 21 * k,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111111),
                height: 1.1,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() {
              _amount.clear();
              _stopAll();
            }),
            child: SecureImage.asset('assets/img/ps_clear.png',
                width: 18.3 * k, height: 18.3 * k, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _playButton(double k) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _playOnce(),
      child: Container(
        height: 47.3 * k,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _theme,
          borderRadius: BorderRadius.circular(6 * k),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SecureImage.asset('assets/img/ps_speaker.png',
                height: 16 * k, fit: BoxFit.contain),
            SizedBox(width: 7 * k),
            Text('播报一次',
                style: TextStyle(
                  fontSize: 16.5 * k,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                )),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, int index, double k) {
    final active = _customer == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _customer = index),
      child: Container(
        height: 27.3 * k,
        padding: EdgeInsets.symmetric(horizontal: 9.5 * k),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? (_tab == 0
                  ? const Color(0xFFDAE6FA)
                  : const Color(0xFFD8F1E3))
              : const Color(0xFFDCDCDC),
          borderRadius: BorderRadius.circular(13.65 * k),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 13.2 * k,
              color: const Color(0xFF1C1E20),
              fontWeight: FontWeight.w500,
            )),
      ),
    );
  }
}

/// 输入框下方的小水滴（圆头朝上、尖角朝下）
class _DropletPainter extends CustomPainter {
  final Color color;
  const _DropletPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final p = Paint()..color = color;
    final path = Path()
      ..moveTo(w / 2, h)
      ..quadraticBezierTo(0, h * 0.42, 0, h * 0.32)
      ..arcToPoint(Offset(w * 0.5, 0), radius: Radius.circular(w * 0.5))
      ..arcToPoint(Offset(w, h * 0.32), radius: Radius.circular(w * 0.5))
      ..quadraticBezierTo(w, h * 0.42, w / 2, h)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _DropletPainter old) => old.color != color;
}
