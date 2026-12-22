import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 我的 → 证件 页（对照原版 1080×2344：
/// 证件照片(0) 占位卡 + 户口簿上传提示 + 电子证件（医保码/社保卡/公积金）+
/// 推荐添加（户口本/民航易安检/教师电子工作证/医保亲情账户/微警凭证））
class ZfbIdCardsPage extends StatefulWidget {
  const ZfbIdCardsPage({super.key});

  @override
  State<ZfbIdCardsPage> createState() => _ZfbIdCardsPageState();
}

class _ZfbIdCardsPageState extends State<ZfbIdCardsPage> {
  bool _hintVisible = true;
  String _medicalNo = '4400440022';
  String _socialNo = '3****************5';
  String? _fundNo = '13800138000';
  final Map<String, String?> _added = {
    '户口本': '88001234',
    '民航易安检服务卡': null,
    '教师电子工作证': null,
    '医保亲情账户': null,
    '微警凭证': '33223344',
  };

  /// 原版弹窗：白色圆角 14、标题 19 加粗、灰底输入框（右侧清除 x）、
  /// 取消(黑) / 确认(#2196F3) 按钮
  Future<String?> _editDialog(String title, {String initial = ''}) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 26),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          child: SizedBox(
            width: 308,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text(title,
                    style: const TextStyle(
                        fontSize: 19,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111111),
                        fontFamily: 'PingFangSC')),
                const SizedBox(height: 20),
                Container(
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.only(left: 10, right: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          autofocus: true,
                          style: const TextStyle(
                              fontSize: 16.5,
                              height: 1.0,
                              color: Color(0xFF111111),
                              fontFamily: 'SourceHanSans'),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) => setSt(() {}),
                        ),
                      ),
                      if (ctrl.text.isNotEmpty)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            ctrl.clear();
                            setSt(() {});
                          },
                          child: Container(
                            width: 17,
                            height: 17,
                            decoration: const BoxDecoration(
                              color: Color(0xFFBDBDBD),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                size: 12, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(height: 0.6, color: const Color(0xFFE8E8E8)),
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx),
                          child: const Center(
                            child: Text('取消',
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF111111),
                                    fontFamily: 'PingFangSC')),
                          ),
                        ),
                      ),
                      Container(
                          width: 0.6, height: 52, color: const Color(0xFFE8E8E8)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              Navigator.pop(ctx, ctrl.text.trim()),
                          child: const Center(
                            child: Text('确认',
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2196F3),
                                    fontFamily: 'PingFangSC')),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Future<void> _editNo(String title, ValueChanged<String> onSave,
      {String initial = ''}) async {
    final v = await _editDialog(title, initial: initial);
    if (v != null && v.isNotEmpty && mounted) {
      setState(() => onSave(v));
    }
  }

  void _showPhotoSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.sizeOf(ctx).height * 0.42,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        ),
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add_photo_alternate_outlined,
                  size: 30, color: Color(0xFF999999)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Column(
          children: [
            SizedBox(height: top),
            SizedBox(
              height: 44,
              child: Stack(
                children: [
                  Positioned(
                    left: 4,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: SizedBox(
                        width: 40,
                        height: 44,
                        child: Center(
                          child: SecureImage.asset(RImg.icBack,
                              width: 11,
                              height: 20,
                              fit: BoxFit.contain,
                              color: Colors.white,
                              colorBlendMode: BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ),
                  const Center(
                    child: Text('证件',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(12, 4, 12, 20 + bottom),
                child: Column(
                  children: [
                    _photoCard(context),
                    const SizedBox(height: 12),
                    _eCard(context),
                    const SizedBox(height: 18),
                    _recommendDivider(),
                    const SizedBox(height: 14),
                    _recCard(
                      context,
                      title: '户口本',
                      sub: '信息查询/证件出示',
                      colors: const [Color(0xFFBF3A31), Color(0xFFA62A24)],
                      icon: Icons.contact_page_outlined,
                      iconColor: const Color(0xFFC0392B),
                    ),
                    const SizedBox(height: 10),
                    _recCard(
                      context,
                      title: '民航易安检服务卡',
                      sub: '安全便捷/快速过检',
                      colors: const [Color(0xFF2094F5), Color(0xFF1074DA)],
                      icon: Icons.flight,
                      iconColor: const Color(0xFF2094F5),
                    ),
                    const SizedBox(height: 10),
                    _recCard(
                      context,
                      title: '教师电子工作证',
                      sub: '',
                      colors: const [Color(0xFFD82850), Color(0xFFB81A3D)],
                      icon: Icons.menu_book,
                      iconColor: const Color(0xFFD82850),
                    ),
                    const SizedBox(height: 10),
                    _recCard(
                      context,
                      title: '医保亲情账户',
                      sub: '开通亲情账户 陪伴就医免带卡',
                      colors: const [Color(0xFF10BBA8), Color(0xFF08A08F)],
                      icon: Icons.family_restroom,
                      iconColor: const Color(0xFF10BBA8),
                    ),
                    const SizedBox(height: 10),
                    _recCard(
                      context,
                      title: '微警凭证',
                      sub: '扫码即可证明身份',
                      colors: const [Color(0xFFD9EDFE), Color(0xFFC8E3FC)],
                      icon: Icons.badge,
                      iconColor: const Color(0xFF2E7CF6),
                      light: true,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const SizedBox(width: 18),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {},
                          child: const Icon(Icons.vertical_align_top,
                              size: 20, color: Color(0xFF333333)),
                        ),
                        const Spacer(),
                        const Text('遇到问题',
                            style: TextStyle(
                                fontSize: 14, color: Color(0xFF5A7FB5))),
                        const SizedBox(width: 12),
                        Container(
                            width: 1,
                            height: 14,
                            color: const Color(0xFF9DB5D6)),
                        const SizedBox(width: 12),
                        const Text('协议与公告',
                            style: TextStyle(
                                fontSize: 14, color: Color(0xFF5A7FB5))),
                        const Spacer(),
                        const SizedBox(width: 38),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('证件照片(0)',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222222))),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showPhotoSheet,
                child: const Text('上传',
                    style: TextStyle(fontSize: 15, color: Color(0xFF999999))),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 7),
                child: Text('|',
                    style: TextStyle(fontSize: 14, color: Color(0xFFDDDDDD))),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showPhotoSheet,
                child: const Text('查看全部',
                    style: TextStyle(fontSize: 15, color: Color(0xFF999999))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 82,
            child: Row(
              children: [
                Expanded(child: _hukouPlaceholder()),
                const SizedBox(width: 10),
                Expanded(child: _idCardSample()),
              ],
            ),
          ),
          if (_hintVisible) ...[
            const SizedBox(height: 12),
            Container(
              height: 50,
              padding: const EdgeInsets.only(left: 10, right: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC8372D),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.badge,
                        size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text('尝试添加居民户口簿照片',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 15, color: Color(0xFF222222))),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _showPhotoSheet,
                    child: const Text('立即上传',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1677FF))),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _hintVisible = false),
                    child: const Icon(Icons.close,
                        size: 17, color: Color(0xFF99A6BB)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _hukouPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEAF6F1), Color(0xFFD9EEE5)],
        ),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFC8E3D8), width: 0.7),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: 5,
            left: 0,
            right: 0,
            child: Center(
              child: Text('常住人口登记卡',
                  style: TextStyle(fontSize: 9, color: Color(0xFF6F9C8B))),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(painter: _FormGridPainter()),
          ),
          Positioned(
            right: 20,
            bottom: 18,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF1D9D6).withValues(alpha: 0.55),
                border: Border.all(
                    color: const Color(0xFFDCA8A2).withValues(alpha: 0.9),
                    width: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _idCardSample() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEDF2FB), Color(0xFFDFE8F7)],
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: 5,
            left: 7,
            child: Text('身份证（示例）',
                style: TextStyle(fontSize: 9, color: Color(0xFF5D7BB0))),
          ),
          Positioned(
            left: 7,
            top: 24,
            right: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                5,
                (i) => Container(
                  height: 3,
                  margin: const EdgeInsets.only(bottom: 4.5),
                  width: i.isEven ? 72 : 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C97C9).withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: 20,
            child: Column(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7D9CE),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 28,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8E9CB5),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('电子证件',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222222))),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showPhotoSheet,
                child: const Row(
                  children: [
                    Text('添加',
                        style: TextStyle(
                            fontSize: 15, color: Color(0xFF999999))),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right,
                        size: 17, color: Color(0xFFBBBBBB)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _medicalCard(),
          const SizedBox(height: 10),
          _socialCard(),
          const SizedBox(height: 10),
          _fundCard(context),
        ],
      ),
    );
  }

  Widget _medicalCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF2668F2), Color(0xFF4386FB)],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: const Text('CHS',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1C7FE8),
                          fontFamily: 'AlipayNumber')),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('医保码',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      SizedBox(height: 3),
                      Text('看病买药免带卡',
                          style: TextStyle(
                              fontSize: 12.5, color: Color(0xE6FFFFFF))),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('**华',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(_medicalNo,
                        style: const TextStyle(
                            fontSize: 11.5, color: Color(0xE6FFFFFF))),
                  ],
                ),
              ],
            ),
          ),
          Container(
            height: 32,
            decoration: const BoxDecoration(color: Color(0xFF5C8EFA)),
            child: Row(
              children: [
                _barAction(
                    '刷码使用',
                    () => _editNo(
                        '修改医保码卡号', (v) => _medicalNo = v,
                        initial: _medicalNo)),
                Container(width: 1, height: 14, color: const Color(0x66FFFFFF)),
                _barAction(
                    '补充医保',
                    () => _editNo(
                        '修改医保码卡号', (v) => _medicalNo = v,
                        initial: _medicalNo)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barAction(String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Text(label,
              style: const TextStyle(fontSize: 14, color: Colors.white)),
        ),
      ),
    );
  }

  Widget _socialCard() {
    void edit() => _editNo('修改社保卡卡号', (v) => _socialNo = v,
        initial: _socialNo);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE8F4FF), Color(0xFFC3E4FF)],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: Color(0xFFE23B36), shape: BoxShape.circle),
                    child:
                        const Icon(Icons.star, size: 16, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('社保卡',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF17213D))),
                      SizedBox(height: 3),
                      Text('攻略指南 ›',
                          style: TextStyle(
                              fontSize: 12.5, color: Color(0xFF3C5B8C))),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('**华',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF17213D))),
                    const SizedBox(height: 4),
                    Text(_socialNo,
                        style: const TextStyle(
                            fontSize: 11.5, color: Color(0xFF3C4B6B))),
                  ],
                ),
              ],
            ),
          ),
          Container(
            height: 30,
            color: const Color(0xFFB5DDFE),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: edit,
                    child: const Center(
                      child: Text('查看证件',
                          style: TextStyle(
                              fontSize: 13.5, color: Color(0xFF1F3E6D))),
                    ),
                  ),
                ),
                Container(width: 1, height: 13, color: const Color(0x33000000)),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: edit,
                    child: const Center(
                      child: Text('社保缴费',
                          style: TextStyle(
                              fontSize: 13.5, color: Color(0xFF1F3E6D))),
                    ),
                  ),
                ),
                Container(width: 1, height: 13, color: const Color(0x33000000)),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: edit,
                    child: const Center(
                      child: Text('社保卡支付',
                          style: TextStyle(
                              fontSize: 13.5, color: Color(0xFF1F3E6D))),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fundCard(BuildContext context) {
    final added = _fundNo != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _editNo('修改公积金卡号', (v) => _fundNo = v,
          initial: _fundNo ?? ''),
      child: Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFE9A46E), Color(0xFFDC8A52)],
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.home_rounded,
                  size: 24, color: Color(0xFFEE8A2E)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('公积金',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3B1E0E))),
                  const SizedBox(height: 3),
                  Text(
                      added
                          ? '查询公积金 / 提取公积金$_fundNo'
                          : '查询公积金 / 提取公积金',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, color: Color(0xCC3B1E0E))),
                ],
              ),
            ),
            if (added)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('**华',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xCC3B1E0E))),
                    const SizedBox(height: 4),
                    Text(_fundNo!,
                        style: const TextStyle(
                            fontSize: 12.5, color: Color(0xE63B1E0E))),
                  ],
                ),
              )
            else
              Container(
                width: 72,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('立即添加',
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF222222))),
              ),
          ],
        ),
      ),
    );
  }

  Widget _recommendDivider() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 24, height: 1, color: const Color(0xFFCCCCCC)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text('推荐添加',
              style: TextStyle(fontSize: 14, color: Color(0xFF999999))),
        ),
        Container(width: 24, height: 1, color: const Color(0xFFCCCCCC)),
      ],
    );
  }

  Widget _recCard(
    BuildContext context, {
    required String title,
    required String sub,
    required List<Color> colors,
    required IconData icon,
    Color iconColor = Colors.white,
    bool light = false,
  }) {
    final added = _added[title] != null;
    final fg = light ? const Color(0xFF1F2B46) : Colors.white;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: added
          ? () => _editNo('修改$title卡号', (v) => _added[title] = v,
              initial: _added[title] ?? '')
          : null,
      child: Container(
      height: sub.isEmpty ? 62 : 68,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: Icon(icon, size: 23, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: fg)),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(sub,
                      style: TextStyle(
                          fontSize: 12.5,
                          color: light
                              ? const Color(0xFF666666)
                              : const Color(0xD9FFFFFF))),
                ],
              ],
            ),
          ),
          if (added)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('**华',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: fg)),
                  const SizedBox(height: 4),
                  Text(_added[title]!,
                      style: TextStyle(
                          fontSize: 12.5,
                          color: light
                              ? const Color(0xCC1F2B46)
                              : const Color(0xE6FFFFFF))),
                ],
              ),
            )
          else
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editNo('修改$title卡号',
                  (v) => _added[title] = v),
              child: Container(
                width: 72,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('立即添加',
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF222222))),
              ),
            ),
        ],
      ),
      ),
    );
  }
}

/// 常住人口登记卡占位网格线
class _FormGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF9BC7B6).withValues(alpha: 0.55)
      ..strokeWidth = 0.6;
    const top = 20.0;
    const left = 8.0;
    const right = 8.0;
    final h = size.height - top - 6;
    final cols = 7;
    final rows = 6;
    for (var i = 0; i <= rows; i++) {
      final y = top + h * i / rows;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), p);
    }
    for (var i = 0; i <= cols; i++) {
      final x = left + (size.width - left - right) * i / cols;
      canvas.drawLine(Offset(x, top), Offset(x, size.height - 6), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
