// 诗词注释数据库 - 本地静态配置
// 格式：诗词ID -> 注释数组

export interface PoemAnnotation {
  id: string;
  title: string;
  annotations: {
    background: string;  // 创作背景
    technique: string;   // 文学手法
    meaning: string;     // 深层含义
  };
}

// 示例注释数据（热门诗词）
export const poemAnnotations: Record<string, PoemAnnotation> = {
  // 静夜思
  '1': {
    id: '1',
    title: '静夜思',
    annotations: {
      background: '李白作此诗时，正旅居在外，深夜难眠，触景生情而作。表达了游子深深的思乡之情。',
      technique: '运用了"明月光"与"地上霜"的比喻，将抽象的思乡之情具象化。情景交融，意境深远。',
      meaning: '这首诗通过对月光的描写，抒发了游子对故乡的深切思念。全诗语言平实，情感真挚。'
    }
  },

  // 春晓
  '2': {
    id: '2',
    title: '春晓',
    annotations: {
      background: '孟浩然隐居鹿门山时所作，描写了春天清晨的美好景象和诗人对春光易逝的感慨。',
      technique: '以"不觉晓"反衬春睡之香甜，以"处处闻啼鸟"写春之喧闹，以"花落知多少"写春之短暂。',
      meaning: '表达了诗人对春光流逝的淡淡忧伤和对美好事物的珍惜之情。'
    }
  },

  // 望庐山瀑布
  '3': {
    id: '3',
    title: '望庐山瀑布',
    annotations: {
      background: '李白游览庐山时，被瀑布的壮观景象所震撼，激情澎湃而作此诗。',
      technique: '夸张手法运用极致，"飞流直下三千尺，疑是银河落九天"将瀑布比作银河，想象奇特。',
      meaning: '表达了诗人对大自然壮美景色的赞美之情和豪放不羁的性格特点。'
    }
  },

  // 赠汪伦
  '4': {
    id: '4',
    title: '赠汪伦',
    annotations: {
      background: '李白游历泾县桃花潭时，友人汪伦热情款待，临别时汪伦踏歌送行，李白感动而作。',
      technique: '用"桃花潭水深千尺"比喻友情深厚，又以"不及汪伦送我情"突出友情的珍贵。',
      meaning: '表达了对朋友汪伦真挚友情的感激，歌颂了人间美好的友情。'
    }
  }
};

// 获取注释的函数
export function getAnnotation(poemId: string): PoemAnnotation | null {
  return poemAnnotations[poemId] || null;
}

// 获取热门诗词ID列表（用于预加载注释）
export function getAnnotatedPoemIds(): string[] {
  return Object.keys(poemAnnotations);
}