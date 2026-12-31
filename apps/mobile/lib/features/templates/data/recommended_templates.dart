import 'template_models.dart';

class RecommendedTemplate {
  const RecommendedTemplate({
    required this.category,
    required this.title,
    required this.description,
    required this.defaultPrice,
  });

  final TemplateCategory category;
  final String title;
  final String description;
  final int defaultPrice;
}

const List<RecommendedTemplate> recommendedTemplates = [
  RecommendedTemplate(
    category: TemplateCategory.dislike,
    title: '洗碗',
    description: '饭后清洗碗筷、擦净灶台',
    defaultPrice: 10,
  ),
  RecommendedTemplate(
    category: TemplateCategory.dislike,
    title: '洗袜子',
    description: '手洗并晾晒当天换下的袜子',
    defaultPrice: 5,
  ),
  RecommendedTemplate(
    category: TemplateCategory.dislike,
    title: '拖地',
    description: '清扫后把客厅和房间地板拖干净',
    defaultPrice: 15,
  ),
  RecommendedTemplate(
    category: TemplateCategory.dislike,
    title: '擦玻璃',
    description: '擦净窗户和玻璃门上的水渍',
    defaultPrice: 20,
  ),
  RecommendedTemplate(
    category: TemplateCategory.dislike,
    title: '倒垃圾',
    description: '清理各房间垃圾并丢到楼下垃圾桶',
    defaultPrice: 5,
  ),
  RecommendedTemplate(
    category: TemplateCategory.dislike,
    title: '叠衣服',
    description: '收下晾干的衣物并分类叠好',
    defaultPrice: 10,
  ),
  RecommendedTemplate(
    category: TemplateCategory.dislike,
    title: '刷马桶',
    description: '清洁马桶内外并保持干爽',
    defaultPrice: 20,
  ),
  RecommendedTemplate(
    category: TemplateCategory.dislike,
    title: '清理厨房油污',
    description: '擦洗灶台、油烟机和墙面油渍',
    defaultPrice: 25,
  ),
  RecommendedTemplate(
    category: TemplateCategory.like,
    title: '周末出去玩',
    description: '一起安排周末外出活动，放松心情',
    defaultPrice: 30,
  ),
  RecommendedTemplate(
    category: TemplateCategory.like,
    title: '宅家打游戏',
    description: '约定一段不被打扰的游戏时间',
    defaultPrice: 15,
  ),
  RecommendedTemplate(
    category: TemplateCategory.like,
    title: '一起看电影',
    description: '挑一部电影，准备零食一起看',
    defaultPrice: 20,
  ),
  RecommendedTemplate(
    category: TemplateCategory.like,
    title: '吃顿大餐',
    description: '一起去吃喜欢的大餐或点一次外卖',
    defaultPrice: 25,
  ),
  RecommendedTemplate(
    category: TemplateCategory.like,
    title: '睡个懒觉',
    description: '周末早上不被打扰地多睡一会儿',
    defaultPrice: 10,
  ),
  RecommendedTemplate(
    category: TemplateCategory.like,
    title: '按摩放松',
    description: '给对方按肩、按脚放松一下',
    defaultPrice: 15,
  ),
  RecommendedTemplate(
    category: TemplateCategory.like,
    title: '喝杯奶茶',
    description: '买一杯喜欢的奶茶或下午茶',
    defaultPrice: 10,
  ),
  RecommendedTemplate(
    category: TemplateCategory.like,
    title: '一起散步',
    description: '晚饭后一起出门散步聊天',
    defaultPrice: 10,
  ),
];
