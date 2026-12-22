import 'package:flutter/material.dart';
import '../../data/zfb_data.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 选择好友（zfb_act_select_address_book.xml + kn2 适配器）：
/// 白底标题栏（返回 / 选择好友 / 右侧「选择」#3484FF）+ A-Z 分组列表（type=1 单选）
/// + 右侧字母索引栏（↑ ☆ A-Z #，10sp #484848）。
/// 数据源 = ZfbData.runtimeContacts（对标 zfb_member_info IS_ADD=1 好友）。
class ZfbSelectAddressBookPage extends StatefulWidget {
  const ZfbSelectAddressBookPage({super.key});

  /// 打开并返回选中的好友（未选返回 null，对标原 setResult(selectUsers)）
  static Future<Contact?> pick(BuildContext context) {
    return Navigator.push<Contact?>(
      context,
      MaterialPageRoute(builder: (_) => const ZfbSelectAddressBookPage()),
    );
  }

  @override
  State<ZfbSelectAddressBookPage> createState() =>
      _ZfbSelectAddressBookPageState();
}

class _ZfbSelectAddressBookPageState extends State<ZfbSelectAddressBookPage> {
  static const List<String> _sideBarItems = [
    '↑', '☆', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'W', 'X', 'Y', 'Z', '#',
  ];

  Contact? _selected;
  final Map<String, GlobalKey> _sectionKeys = {};

  String _firstLetter(String name) => zfbPinyinFirstLetter(name);

  /// 分组：字母升序，'#' 恒排最后（对标原 comparator）
  List<MapEntry<String, List<Contact>>> _buildSections() {
    final map = <String, List<Contact>>{};
    for (final c in ZfbData.runtimeContacts) {
      final name = (c.nickName?.isNotEmpty ?? false) ? c.nickName! : c.name;
      map.putIfAbsent(_firstLetter(name), () => []).add(c);
    }
    final keys = map.keys.toList()..sort((a, b) {
      if (a == '#') return 1;
      if (b == '#') return -1;
      return a.compareTo(b);
    });
    return [for (final k in keys) MapEntry(k, map[k]!)];
  }

  @override
  Widget build(BuildContext context) {
    final sections = _buildSections();
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(context),
              Expanded(
                child: Stack(
                  children: [
                    sections.isEmpty
                        ? const SizedBox()
                        : _list(sections),
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: _sideBar(sections),
                    ),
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
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: SecureImage.asset(RImg.iconBackMomentsBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('选择好友',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(context, _selected),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 15),
                child: Text('选择',
                    style: TextStyle(
                        fontSize: 17,
                        color: Color(0xFF3484FF),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(List<MapEntry<String, List<Contact>>> sections) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(right: 26),
      child: Column(
        children: [
          for (final s in sections) ...[
            _sectionHeader(s.key),
            for (final c in s.value) _friendRow(c),
          ],
        ],
      ),
    );
  }

  Widget _sectionHeader(String letter) {
    final k = _sectionKeys.putIfAbsent(letter, GlobalKey.new);
    return Container(
      key: k,
      height: 25,
      color: const Color(0xFFF1F1F6),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 15),
      child: Text(letter,
          style: const TextStyle(
              fontSize: 10,
              color: Color(0xFFA5A5A5),
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _friendRow(Contact c) {
    final checked = _selected?.id == c.id;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selected = c),
      child: Container(
        height: 50,
        color: Colors.white,
        child: Row(
          children: [
            const SizedBox(width: 15),
            SecureImage.asset(
              checked
                  ? RImg.iconWechatChattingsSelector
                  : RImg.iconWeChatListNotCheck,
              width: 20,
              height: 20,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 15),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: avatarImage(c.avatar, width: 36, height: 36),
            ),
            const SizedBox(width: 15),
            Text((c.nickName?.isNotEmpty ?? false) ? c.nickName! : c.name,
                style: const TextStyle(
                    fontSize: 17,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  Widget _sideBar(List<MapEntry<String, List<Contact>>> sections) {
    final letters = sections.map((s) => s.key).toSet();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (_) {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 20),
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final item in _sideBarItems)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  final target =
                      (item == '↑') ? sections.firstOrNull?.key : item;
                  final k = target == null ? null : _sectionKeys[target];
                  final ctx = k?.currentContext;
                  if (ctx != null) {
                    Scrollable.ensureVisible(ctx,
                        duration: const Duration(milliseconds: 200));
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 0.5),
                  child: Text(item,
                      style: TextStyle(
                          fontSize: 10,
                          color: letters.contains(item) ||
                                  (item == '↑' && sections.isNotEmpty)
                              ? const Color(0xFF484848)
                              : const Color(0xFFC8C8C8),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// vd1.getPinyinFirstLetter：取昵称拼音首字母（非 A-Z 落 '#'）。
/// 无三方依赖，内置常见姓名汉字映射表，未收录字符回落 '#'。
String zfbPinyinFirstLetter(String name) {
  if (name.isEmpty) return '#';
  final ch = name.substring(0, 1);
  final code = ch.codeUnitAt(0);
  if (code < 0x80) {
    final u = ch.toUpperCase();
    return (u.codeUnitAt(0) >= 0x41 && u.codeUnitAt(0) <= 0x5A) ? u : '#';
  }
  for (final e in _pyMap.entries) {
    if (e.value.contains(ch)) return e.key;
  }
  return '#';
}

/// 常见姓名汉字拼音首字母表（覆盖通讯录常用字；未收录回落 '#'）
const Map<String, String> _pyMap = {
  'A': '阿啊哀埃挨癌矮蔼艾爱碍安氨俺岸按案暗昂熬傲奥懊',
  'B': '八巴扒吧疤拔把靶爸罢白百柏摆败拜班般斑搬颁板版办半伴拌瓣帮绑榜棒包胞雹薄宝保堡报抱豹暴杯悲碑北贝备背倍被奔本笨崩绷逼鼻比笔彼鄙币必毕闭碧蔽弊壁避鞭边编扁便变遍辨辩标表别宾滨冰兵丙柄饼并病拨波玻璃剥播伯驳勃博搏膊卜补捕不布步部',
  'C': '猜才材财裁采彩踩菜参餐残蚕惨灿苍舱藏操草册侧测策层叉茶查差拆柴掺搀缠产铲颤昌长肠尝偿常厂场畅倡唱抄超朝潮吵炒车彻撤尘沉辰晨臣称橙成呈诚承城乘盛程吃池迟持匙尺齿耻翅充冲虫崇宠抽仇愁筹稠酬丑臭出处除楚触川穿传船喘串疮窗床创吹炊垂锤春纯蠢戳词瓷慈辞磁此刺次聪葱从丛凑粗促窜催脆翠村存寸错',
  'D': '搭达答打大呆代带待贷袋逮戴丹单担耽胆旦但诞弹淡蛋当挡党荡档刀叨导岛倒蹈到道稻得德的灯登等凳低堤滴迪敌笛底抵地弟帝递第颠典点电店垫殿刁叼雕调爹跌叠蝶丁叮盯钉顶订定丢东冬董懂动冻栋洞都斗抖豆逗督毒读独堵赌杜肚度渡端短段断缎堆队对吨蹲盾顿多朵躲舵堕',
  'E': '鹅蛾额恶饿恩儿而耳洱二',
  'F': '发罚法帆番翻凡烦繁反返犯泛饭范贩坊防妨房访仿纺放飞非啡肥匪废沸费分纷芬坟粉份奋愤粪丰风封疯峰锋蜂逢缝凤奉佛否夫肤敷弗扶服浮符幅福辐府辅腐父付妇负附复副富赋傅腹覆',
  'G': '该改盖概干甘杆肝赶敢感冈刚钢纲岗港杠高糕搞稿告哥胳鸽搁割歌阁格隔个各给根跟更耕工弓公功攻供宫恭共贡勾沟钩构购够估姑孤菇古谷股骨鼓固故顾瓜刮挂乖拐怪关观官冠管贯惯灌罐光广归龟规轨鬼贵滚棍锅国果裹过',
  'H': '哈骸孩海害含寒喊汉汗旱杭航豪好号浩喝合河何和荷核贺黑痕恨恒横衡轰哄红洪虹候后厚乎呼忽狐胡壶湖糊虎互护花华哗滑化划画话怀淮坏欢环桓还缓换唤患荒慌皇黄煌晃灰恢挥辉回悔汇会绘惠慧昏婚浑魂混豁活火伙或货获祸惑霍',
  'J': '几击机肌鸡积基绩激及吉级极即急疾集籍几己挤脊计记既济继寄加夹佳家嘉甲假价驾架嫁歼坚尖间艰兼肩艰监检减剪简见件建剑健舰渐践鉴箭江姜将浆僵疆讲奖降酱交郊娇骄胶椒焦角脚搅叫轿较教阶皆接揭街节杰洁结捷截竭介戒届界金今津筋仅紧谨锦尽进近晋浸禁京经茎惊晶精井景警净径竞敬境静镜久九酒旧救就居局菊举句巨拒具俱剧惧距聚卷倦决绝觉军均菌俊骏竣',
  'K': '开凯刊堪勘坎砍看康慷扛抗炕考烤靠科棵颗壳咳可渴克刻客课肯坑空孔恐控口扣寇枯哭苦库裤酷夸垮挎块快宽款筐狂况矿框亏葵愧昆捆困扩括阔',
  'L': '垃拉啦蜡辣来赖兰拦栏蓝篮览懒烂郎狼廊朗浪捞劳牢老涝勒乐雷蕾泪类累冷厘梨犁离漓里理鲤力历厉立丽利励例隶栗粒俩连帘莲联廉廉练炼恋链良凉梁粮量两亮谅辆辽疗僚了料列劣烈猎裂邻林临淋鳞灵玲凌铃陵零龄领岭令另溜刘流留柳六龙笼聋隆垄楼搂露芦炉鲁陆录鹿碌路驴旅律虑率绿卵乱掠略轮论罗萝锣箩骡螺裸洛落',
  'M': '妈麻马骂吗买迈麦卖脉蛮馒满漫慢芒盲茫莽猫毛矛茅冒贸帽貌么没枚梅媒煤霉每美妹门闷们萌盟猛蒙梦弥迷谜米密蜜眠绵棉免勉面苗描秒妙庙灭民敏名明鸣命谬摸模膜磨摩魔抹末莫漠墨默谋某母亩木目牧幕慕暮',
  'N': '拿哪内纳乃奶耐南男难囊恼脑闹呢嫩能尼泥你逆年念娘酿鸟尿捏您宁凝牛扭农浓弄奴努暖挪诺女',
  'O': '哦欧偶殴',
  'P': '爬帕怕拍排牌派攀盘判叛盼乓旁胖抛炮跑泡陪培赔佩配喷盆朋棚蓬膨捧碰批披劈皮疲匹屁僻篇偏片骗飘漂票拼贫频品聘乒平评凭苹瓶萍坡泼婆迫破魄铺葡朴普浦谱',
  'Q': '七妻栖戚期欺漆齐其奇骑棋旗乞企岂启起气弃汽泣恰千迁牵铅谦钱钳前潜浅遣欠枪腔强墙抢悄敲锹乔侨桥翘巧切且窃亲侵琴勤青轻倾清蜻情晴顷请庆穷丘秋求球区曲驱屈趋娶圈全权泉拳犬劝券缺却雀确鹊裙群',
  'R': '然燃染让嚷壤扰绕惹热人仁忍刃认任扔仍日绒荣容融柔肉如儒乳辱入软锐瑞润若弱',
  'S': '撒洒萨赛三伞散桑丧扫嫂色森僧沙傻筛晒山闪衫扇善擅膳伤商赏上尚烧稍勺少绍蛇舌舍设社射涉申伸身深神沈审婶肾甚渗生声升绳省圣盛剩尸失师诗施狮湿十什石时识实拾食蚀史使始驶士氏世市示事侍势视试收手守首寿受兽瘦书叔殊梳舒疏输蔬熟属鼠暑署术束述树竖数刷耍衰摔甩率帅双霜爽水税睡顺说硕司丝私松宋诵送颂搜苏俗诉肃素速宿酸算虽随岁孙损笋缩所锁',
  'T': '塌他她它塔踏台抬太态泰贪摊滩坛谈痰潭坦毯叹炭探汤唐糖堂塘躺烫趟涛掏滔桃逃淘讨套特疼腾梯踢提题体替天添田甜填挑条跳贴铁厅听亭庭停挺通同桐铜童统桶痛偷头投透突图徒途涂土吐兔团推腿退吞托拖脱驮驼妥拓',
  'W': '挖娃瓦袜歪外弯湾丸完玩顽挽晚碗万汪亡王网往忘旺望危威微为围违唯维伟伪尾纬委卫未位味畏胃喂慰温文纹闻稳问翁窝我沃卧握乌污屋无吴五伍武舞务物误悟',
  'X': '夕西吸希析息牺悉惜晰稀溪锡熄膝习席袭媳洗喜戏系细隙虾峡狭霞下吓夏仙先纤掀鲜闲贤弦咸显险现县线限宪陷馅羡献乡相香箱镶详祥翔享响想向巷象像橡消宵萧硝销小晓孝效协胁斜谐写泄卸屑械谢心欣新信兴星腥刑行醒幸性姓凶兄胸雄熊休修羞朽秀绣袖锈须虚需徐许序叙绪续絮宣悬旋选穴学雪血寻巡旬询循训讯迅',
  'Y': '压呀押鸦鸭牙芽雅亚烟淹延严岩炎沿盐颜掩眼衍演厌宴艳验焰雁燕央殃秧扬羊阳杨洋仰养氧痒样妖腰邀窑谣摇遥咬药要耀爷也业叶页衣医依仪宜姨移遗疑乙已以蚁倚椅义亿忆艺议亦异役译易疫益谊意毅翼因阴音银引饮隐印应英樱鹰迎盈营蝇赢影映哟拥庸永咏涌用优忧悠尤由犹油游友有又右幼诱于余鱼娱渔愉愚与宇羽雨语玉育狱浴预域欲遇御裕愈誉冤元员园原圆援缘源远怨院约月悦阅跃云匀允孕运晕韵',
  'Z': '匝砸杂灾栽宰载再在咱暂赞脏葬遭糟枣藻灶造燥躁则择泽责贼怎增扎渣札炸闸眨榨诈摘窄斋宅窄债寨沾毡瞻斩盏展崭占战站张章涨掌丈帐账障招着找召赵照罩兆遮折哲这浙贞针侦珍真诊枕阵振镇震争征挣睁蒸整正证郑之支汁芝枝知织脂蜘执直侄职植殖止只旨址纸指志制治质秩致智中终钟忠终种众重州舟周洲皱骤朱珠株诸猪竹烛逐主煮嘱住助注驻贮祝著筑铸抓爪专砖转赚庄桩装壮状撞追准捉桌资姿滋紫字自宗综棕踪总纵走奏租足族阻组祖钻嘴醉最尊昨左作坐座',
};
