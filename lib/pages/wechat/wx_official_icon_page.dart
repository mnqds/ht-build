import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 公众号「常用图标」选择页（原 OfficialIconActivity：wei_act_official_icon）。
/// 5 个 tab（系统/餐饮/快递/娱乐/其他），对标 o61 清单，共 59 个图标。
/// 点选后返回 (资源路径, 标题)，由创建弹窗回填头像与名称。
class WxOfficialIconPage extends StatelessWidget {
  const WxOfficialIconPage({super.key});

  static const List<Tab> _tabs = [
    Tab(text: '系统'),
    Tab(text: '餐饮'),
    Tab(text: '快递'),
    Tab(text: '娱乐'),
    Tab(text: '其他'),
  ];

  /// (名称, 资源) 五组清单，顺序与 o61.java 的 c/e/g/i/k、d/f/h/j/l 完全一致
  static const List<List<(String, String)>> _groups = [
    [
      ('微信团队', RImg.iconOffiicialLogo0),
      ('微信公众平台', RImg.iconOffiicialLogo1),
      ('微信运动', RImg.iconOffiicialLogo2),
      ('QQ安全中心', RImg.iconOffiicialLogo3),
      ('QQ邮箱', RImg.iconOffiicialLogo4),
      ('公众平台安全助手', RImg.iconOffiicialLogo5),
      ('腾讯充值', RImg.iconOffiicialLogo6),
      ('腾讯客服', RImg.iconOffiicialLogo7),
      ('腾讯手机充值', RImg.iconOffiicialLogo8),
      ('腾讯游戏安全中心', RImg.iconOffiicialLogo9),
      ('微信卡包', RImg.iconOffiicialLogo10),
      ('微信游戏', RImg.iconOffiicialLogo11),
      ('信用卡还款', RImg.iconOffiicialLogo12),
    ],
    [
      ('必胜客', RImg.iconOffiicialLogoOne0),
      ('饿了么', RImg.iconOffiicialLogoOne1),
      ('汉堡王中国', RImg.iconOffiicialLogoOne2),
      ('肯德基', RImg.iconOffiicialLogoOne3),
      ('麦当劳', RImg.iconOffiicialLogoOne4),
      ('美团', RImg.iconOffiicialLogoOne5),
      ('奈雪的茶', RImg.iconOffiicialLogoOne6),
      ('瑞幸咖啡', RImg.iconOffiicialLogoOne7),
      ('喜茶', RImg.iconOffiicialLogoOne8),
      ('星巴克', RImg.iconOffiicialLogoOne9),
      ('一点点', RImg.iconOffiicialLogoOne10),
    ],
    [
      ('EMS中国邮政速度物流', RImg.iconOffiicialLogoTwo0),
      ('百世快递', RImg.iconOffiicialLogoTwo1),
      ('德邦快递', RImg.iconOffiicialLogoTwo2),
      ('京东快递', RImg.iconOffiicialLogoTwo3),
      ('京东物流', RImg.iconOffiicialLogoTwo4),
      ('申通快递', RImg.iconOffiicialLogoTwo5),
      ('顺丰速运', RImg.iconOffiicialLogoTwo6),
      ('天天快递', RImg.iconOffiicialLogoTwo7),
      ('圆通速递', RImg.iconOffiicialLogoTwo8),
      ('韵达快递', RImg.iconOffiicialLogoTwo9),
    ],
    [
      ('QQ音乐', RImg.iconOffiicialLogoThree0),
      ('爱奇艺', RImg.iconOffiicialLogoThree1),
      ('唱吧', RImg.iconOffiicialLogoThree2),
      ('抖音', RImg.iconOffiicialLogoThree3),
      ('斗鱼直播平台', RImg.iconOffiicialLogoThree4),
      ('虎牙直播', RImg.iconOffiicialLogoThree5),
      ('快手', RImg.iconOffiicialLogoThree6),
      ('全民K歌', RImg.iconOffiicialLogoThree7),
      ('腾讯视频', RImg.iconOffiicialLogoThree8),
      ('网易云音乐', RImg.iconOffiicialLogoThree9),
      ('优酷', RImg.iconOffiicialLogoThree10),
    ],
    [
      ('adidas', RImg.iconOffiicialLogoFour0),
      ('Balenciaga', RImg.iconOffiicialLogoFour1),
      ('DIOR迪奥', RImg.iconOffiicialLogoFour2),
      ('GUCCI', RImg.iconOffiicialLogoFour3),
      ('HERMES', RImg.iconOffiicialLogoFour4),
      ('NIKE', RImg.iconOffiicialLogoFour5),
      ('Prada普拉达', RImg.iconOffiicialLogoFour6),
      ('TOMFORDBEAUTY', RImg.iconOffiicialLogoFour7),
      ('YSL圣罗兰美妆', RImg.iconOffiicialLogoFour8),
      ('安踏体育', RImg.iconOffiicialLogoFour9),
      ('纪梵希美妆', RImg.iconOffiicialLogoFour10),
      ('李宁', RImg.iconOffiicialLogoFour11),
      ('路易威登', RImg.iconOffiicialLogoFour12),
      ('香奈儿CHANEL', RImg.iconOffiicialLogoFour13),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: DefaultTabController(
        length: _tabs.length,
        child: Scaffold(
          backgroundColor: dcCard,
          body: Column(
            children: [
              StatusBarSpacer(color: dcCard),
              _titleBar(context),
              Container(
                height: 1,
                color: dc(0xFFECECEC),
              ),
              TabBar(
                isScrollable: true,
                tabs: _tabs,
                labelColor: dc(0xFF000511),
                unselectedLabelColor: dc(0xFF8E8E8E),
                indicatorColor: Colors.transparent,
                labelStyle: const TextStyle(
                    fontSize: 15, fontFamily: 'SourceHanSans'),
                unselectedLabelStyle: const TextStyle(
                    fontSize: 15, fontFamily: 'SourceHanSans'),
                tabAlignment: TabAlignment.start,
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _IconList(_groups[0]),
                    _IconList(_groups[1]),
                    _IconList(_groups[2]),
                    _IconList(_groups[3]),
                    _IconList(_groups[4]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Center(
            child: Text('选择图标',
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF000000),
                    fontWeight: FontWeight.w500,
                    fontFamily: 'SourceHanSans')),
          ),
          Positioned(
            left: 5,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(12),
                child: SecureImage.asset(RImg.iconBackMomentsBlack,
                    width: 22, height: 22, fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconList extends StatelessWidget {
  final List<(String, String)> items;
  const _IconList(this.items);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: items.length,
      itemBuilder: (context, i) {
        final (title, asset) = items[i];
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(context, (asset, title)),
          child: SizedBox(
            height: 50,
            child: Row(
              children: [
                const SizedBox(width: 10),
                SecureImage.asset(asset, width: 30, height: 30, fit: BoxFit.contain),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
