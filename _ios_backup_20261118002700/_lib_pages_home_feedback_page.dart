import 'package:flutter/material.dart';
import '../../license/license_api.dart';
import '../../widgets/common/ui.dart';

/// 问题反馈页，对应 home_act_feedback.xml。
class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final TextEditingController _ctrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final content = _ctrl.text.trim();
    if (content.isEmpty) {
      showAppToast(context, '请输入反馈内容');
      return;
    }
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final r = await LicenseApi.submitFeedback(content: content);
      if (!mounted) return;
      if (r['ok'] == true) {
        showAppToast(context, '提交成功，感谢您的反馈！');
        _ctrl.clear();
      } else {
        showAppToast(context, r['msg']?.toString() ?? '提交失败，请重试');
      }
    } catch (e) {
      if (mounted) showAppToast(context, '提交失败，请检查网络');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        body: Column(
          children: [
            const AppTitleBar(title: '问题反馈'),
            Container(
              height: 63,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              color: const Color(0xFFF9F9F9),
              alignment: Alignment.centerLeft,
              child: const Text(
                '请将您遇到的问题、产品建议反馈给我们。建议您描述清楚，尽可能详细的描述，便于客服帮您解决！',
                style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFD1D1D6),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
            Container(
              height: 226,
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(10),
              alignment: Alignment.topLeft,
              child: TextField(
                controller: _ctrl,
                maxLength: 200,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans'),
                decoration: const InputDecoration(
                  hintText: '最多可输入200个字',
                  hintStyle: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFD1D1D6),
                      fontFamily: 'SourceHanSans'),
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _submitting ? null : _submit,
              child: Container(
                height: 46,
                margin: const EdgeInsets.fromLTRB(24, 50, 24, 0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _submitting
                      ? const Color(0xFF9AA3B8)
                      : const Color(0xFF283149),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_submitting ? '提交中...' : '提交',
                    style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
