import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:permission_handler/permission_handler.dart';
import 'package:tencent_map_flutter/tencent_map_flutter.dart' as tmap;

import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_location_web_view_page.dart';
import '../../res/secure_assets.dart';

/// 腾讯位置服务 WebService Key（与 AndroidManifest TencentMapSDK / iOS QMapServices
/// 用同一个 key；去 https://lbs.qq.com/ 申请，需开通「WebServiceAPI」能力）
const String _kTencentKey = '3FRBZ-IIVOZ-H3HXC-75VR7-XOXRO-WTBPG';

/// 附近地点条目
class _Poi {
  final String name;
  final String detail;
  final double lat;
  final double lng;
  const _Poi(this.name, this.detail, this.lat, this.lng);
}

/// 微信「发送位置」页 —— 对标 wei_act_location_search.xml + LocationSearchActivity
/// 真实腾讯地图 + 真机 GPS 定位 + 腾讯 WebService 逆地理/POI 搜索
class WxLocationSearchPage extends StatefulWidget {
  const WxLocationSearchPage({super.key});

  @override
  State<WxLocationSearchPage> createState() => _WxLocationSearchPageState();
}

class _WxLocationSearchPageState extends State<WxLocationSearchPage> {
  bool _searching = false;
  final TextEditingController _input = TextEditingController();
  int _selected = 0;
  tmap.TencentMapController? _controller;
  double _lat = 39.908823; // 默认北京天安门
  double _lng = 116.397470;
  List<_Poi> _pois = [];
  bool _loading = true;
  String? _error;
  Timer? _debounce;
  int _reqSeq = 0; // 请求序号：只采用最后一次请求的结果

  @override
  void initState() {
    super.initState();
    _initLocation();
    // 兜底：2.5 秒后仍无数据（onCameraMoveEnd 未触发）则主动拉一次 POI，
    // 避免一直转圈；不在首帧立即请求，防止地图 PlatformView 创建瞬间重建异常
    Timer(const Duration(milliseconds: 2500), () {
      if (mounted && _pois.isEmpty && _error == null) {
        _reverseGeocode(_lat, _lng);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// 申请权限 + 真机定位（对标 requestLocationWithPermission）
  Future<void> _initLocation() async {
    try {
      final status = await Permission.locationWhenInUse.request();
      if (!status.isGranted) return;
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
          timeLimit: const Duration(seconds: 10));
      _lat = pos.latitude;
      _lng = pos.longitude;
      _controller?.moveCamera(
          tmap.CameraPosition(position: ll.LatLng(_lat, _lng), zoom: 16));
      // moveCamera 是程序化移动，不一定触发 onCameraMoveEnd，
      // 手动刷一次真实位置的 POI（此时地图已稳定，且发起较晚不会双地图）
      _reverseGeocode(_lat, _lng);
    } catch (_) {
      // 定位失败不报错：2.5s 兜底 Timer 会用默认坐标拉 POI
    }
  }

  /// 腾讯 WebService 逆地理（ws/geocoder/v1）+ 附近 POI
  Future<void> _reverseGeocode(double lat, double lng) async {
    final seq = ++_reqSeq;
    setState(() {
      _loading = true;
      _error = null; // 清掉旧错误，允许重试恢复
    });
    try {
      final url =
          'https://apis.map.qq.com/ws/geocoder/v1/?location=$lat,$lng&get_poi=1&poi_options=policy=1;radius=500&key=$_kTencentKey';
      final data = await _httpGetJson(url);
      if (data['status'] != 0) throw data['message'] ?? '逆地理失败';
      final result = data['result'] as Map<String, dynamic>;
      final addr = result['address'] as String? ?? '';
      final pois = (result['pois'] as List?) ?? [];
      final list = <_Poi>[];
      // 第一个放「当前位置」
      list.add(_Poi('[当前位置]', addr, lat, lng));
      for (final p in pois) {
        final loc = p['location'] as Map<String, dynamic>?;
        list.add(_Poi(
          p['title'] as String? ?? '',
          p['address'] as String? ?? '',
          (loc?['lat'] as num?)?.toDouble() ?? lat,
          (loc?['lng'] as num?)?.toDouble() ?? lng,
        ));
      }
      if (!mounted || seq != _reqSeq) return;
      setState(() {
        _pois = list;
        _selected = 0;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || seq != _reqSeq) return;
      setState(() {
        _error = '获取地址失败：$e';
        _loading = false;
      });
    }
  }

  /// 搜索地点（ws/place/v1/search）
  Future<void> _search(String keyword) async {
    if (keyword.trim().isEmpty) {
      await _reverseGeocode(_lat, _lng);
      return;
    }
    final seq = ++_reqSeq;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final url =
          'https://apis.map.qq.com/ws/place/v1/search?keyword=${Uri.encodeComponent(keyword)}&boundary=nearby($_lat,$_lng,5000)&page_size=20&key=$_kTencentKey';
      final data = await _httpGetJson(url);
      if (data['status'] != 0) throw data['message'] ?? '搜索失败';
      final arr = (data['data'] as List?) ?? [];
      final list = <_Poi>[];
      for (final p in arr) {
        final loc = p['location'] as Map<String, dynamic>?;
        list.add(_Poi(
          p['title'] as String? ?? '',
          p['address'] as String? ?? '',
          (loc?['lat'] as num?)?.toDouble() ?? _lat,
          (loc?['lng'] as num?)?.toDouble() ?? _lng,
        ));
      }
      if (!mounted || seq != _reqSeq) return;
      setState(() {
        _pois = list;
        _selected = 0;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || seq != _reqSeq) return;
      setState(() {
        _error = '搜索失败：$e';
        _loading = false;
      });
    }
  }

  Future<Map<String, dynamic>> _httpGetJson(String url) async {
    final client = HttpClient();
    try {
      // 8 秒超时：网络挂起时快速失败，关闭转圈
      final req = await client
          .getUrl(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      final res = await req.close().timeout(const Duration(seconds: 8));
      final body = await res.transform(utf8.decoder).join();
      return jsonDecode(body) as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFF5F5F5),
        body: Column(
          children: [
            // v_map：62% + marker + 定位钮 + 顶部 scrim
            Expanded(
              flex: 62,
              child: Stack(
                children: [
                  tmap.TencentMap(
                    myLocationEnabled: false,
                    compassEnabled: false,
                    scaleEnabled: true,
                    onMapCreated: (c) {
                      _controller = c;
                      _controller?.moveCamera(tmap.CameraPosition(
                          position: ll.LatLng(_lat, _lng), zoom: 16));
                    },
                    onCameraMoveEnd: (e) {
                      final pos = e.position;
                      if (pos == null) return;
                      _lat = pos.latitude;
                      _lng = pos.longitude;
                      // 防抖 600ms：拖动/定位结束后只调一次逆地理，避免刷接口
                      _debounce?.cancel();
                      _debounce = Timer(const Duration(milliseconds: 600), () {
                        if (!_searching) _reverseGeocode(_lat, _lng);
                      });
                    },
                  ),
                  // marker 居中（对标 iv_center_pin：31x49 上移 21）
                  Center(
                    child: Transform.translate(
                      offset: const Offset(0, -21),
                      child: SecureImage.asset(RImg.marker,
                          width: 31, height: 49, fit: BoxFit.contain),
                    ),
                  ),
                  // 重新定位钮
                  Positioned(
                    left: 12,
                    bottom: 14,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _initLocation,
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SecureImage.asset(RImg.iconWechatLocationMapNavbg,
                                width: 42, height: 42, fit: BoxFit.contain),
                            SecureImage.asset(RImg.iconWechatLocationMapNav,
                                width: 18, height: 18, fit: BoxFit.contain),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // 比例尺 + 腾讯地图 logo
                  Positioned(
                    left: 62,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SecureImage.asset(RImg.iconWechatLocationMapScale,
                            width: 48, height: 6, fit: BoxFit.contain),
                        const SizedBox(height: 4),
                        SecureImage.asset(RImg.iconWechatLocationMapLogo,
                            width: 64, height: 16, fit: BoxFit.contain),
                      ],
                    ),
                  ),
                  // 顶部 scrim + 取消/发送
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: MediaQuery.of(context).padding.top + 44,
                    child: Container(color: const Color(0x66000000)),
                  ),
                  Positioned(
                    left: 12,
                    top: MediaQuery.of(context).padding.top,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        constraints: const BoxConstraints(minWidth: 52),
                        child: const Text('取消',
                            style: TextStyle(
                                fontSize: 17,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 15,
                    top: MediaQuery.of(context).padding.top + 3,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _send,
                      child: Container(
                        width: 58,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF07C160),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text('发送',
                            style: TextStyle(
                                fontSize: 17,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // search_bar：58dp 白底
            Container(
              color: dcCard,
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: dc(0xFFF0F0F0),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      child: _searching
                          ? TextField(
                              controller: _input,
                              autofocus: true,
                              style: TextStyle(
                                  fontSize: 17, color: dc(0xFF191919)),
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: '搜索地点',
                                hintStyle: TextStyle(
                                    fontSize: 17, color: dc(0xFFA9A9A9)),
                              ),
                              onSubmitted: _search,
                              onChanged: (_) {},
                            )
                          : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(() => _searching = true),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SecureImage.asset(RImg.icWxSearch,
                                      width: 18,
                                      height: 18,
                                      fit: BoxFit.contain),
                                  const SizedBox(width: 6),
                                  Text('搜索地点',
                                      style: TextStyle(
                                          fontSize: 17,
                                          color: dc(0xFFA9A9A9),
                                          fontFamily: 'SourceHanSans')),
                                ],
                              ),
                            ),
                    ),
                  ),
                  if (_searching)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _input.clear();
                        setState(() => _searching = false);
                        _reverseGeocode(_lat, _lng);
                      },
                      child: Container(
                        height: 38,
                        margin: const EdgeInsets.only(left: 15),
                        alignment: Alignment.center,
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 17,
                                color: dc(0xFF576B95),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                ],
              ),
            ),
            // 地址列表
            Expanded(
              flex: 38,
              child: Container(
                color: dcCard,
                child: _error != null
                    ? Center(child: Text(_error!,
                        style: TextStyle(color: dc(0xFFB2B2B2))))
                    : _loading && _pois.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: _pois.length,
                            itemBuilder: (context, i) {
                              final p = _pois[i];
                              final selected = _selected == i && !_searching;
                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  setState(() => _selected = i);
                                  // 选中后地图移到该 POI
                                  _controller?.moveCamera(
                                      tmap.CameraPosition(
                                          position: ll.LatLng(p.lat, p.lng),
                                          zoom: 16));
                                },
                                child: Container(
                                  height: 72,
                                  color: dcCard,
                                  padding: const EdgeInsets.only(left: 15),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(p.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontSize: 17,
                                                    color: dc(0xFF191919),
                                                    fontFamily:
                                                        'SourceHanSans')),
                                            const SizedBox(height: 5),
                                            Text(p.detail,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontSize: 13,
                                                    color: dc(0xFFB2B2B2),
                                                    fontFamily:
                                                        'SourceHanSans')),
                                          ],
                                        ),
                                      ),
                                      if (selected)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 15),
                                          child: SecureImage.asset(
                                              RImg.iconSelectChange,
                                              width: 22,
                                              height: 17,
                                              fit: BoxFit.contain),
                                        )
                                      else
                                        const SizedBox(width: 37),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _send() {
    if (_pois.isEmpty) return;
    final p = _pois[_selected.clamp(0, _pois.length - 1)];
    Navigator.of(context)
        .pop(WxLocationResult(p.name, p.detail, p.lat, p.lng));
  }
}
