/**
 * Button and heading text for the keyword hubs, by language.
 *
 * The Spanish hub is fully in Spanish, so everything is translated. The other
 * language hubs are bilingual on purpose (English FAQ and requirements), so
 * only the things a visitor taps or scans are translated there.
 */
export interface HubLabels {
  lang: string;
  rtl?: boolean;
  start: string;
  seeAll: string;
  open: string;
  free: string;
  freeTool: string;
  questions: (n: number) => string;
  /** Only set when the content under the heading is in that language too */
  home?: string;
  requirements?: string;
  resources?: string;
  faq?: string;
  keepExploring?: string;
}

const EN: HubLabels = {
  lang: 'en',
  start: 'Start a free practice test',
  seeAll: 'See all tests',
  open: 'Start',
  free: 'FREE',
  freeTool: 'Free tool',
  questions: (n) => `${n} questions`,
};

const BY_SUFFIX: Record<string, HubLabels> = {
  espanol: {
    lang: 'es',
    start: 'Comenzar un examen gratis',
    seeAll: 'Ver todos los exámenes',
    open: 'Comenzar',
    free: 'GRATIS',
    freeTool: 'Herramienta gratis',
    questions: (n) => `${n} preguntas`,
    home: 'Inicio',
    requirements: 'Requisitos para la licencia de California',
    resources: 'Recursos útiles',
    faq: 'Preguntas frecuentes',
    keepExploring: 'Siga practicando',
  },
  chinese: { lang: 'zh', start: '開始免費練習測試', seeAll: '查看所有測試', open: '開始', free: '免費', freeTool: '免費工具', questions: (n) => `${n} 題` },
  vietnamese: { lang: 'vi', start: 'Bắt đầu thi thử miễn phí', seeAll: 'Xem tất cả bài thi', open: 'Bắt đầu', free: 'MIỄN PHÍ', freeTool: 'Công cụ miễn phí', questions: (n) => `${n} câu hỏi` },
  korean: { lang: 'ko', start: '무료 연습 시험 시작', seeAll: '모든 시험 보기', open: '시작', free: '무료', freeTool: '무료 도구', questions: (n) => `${n}문항` },
  russian: { lang: 'ru', start: 'Начать бесплатный тест', seeAll: 'Все тесты', open: 'Начать', free: 'БЕСПЛАТНО', freeTool: 'Бесплатно', questions: (n) => `Вопросов: ${n}` },
  tagalog: { lang: 'tl', start: 'Simulan ang libreng test', seeAll: 'Tingnan lahat ng test', open: 'Simulan', free: 'LIBRE', freeTool: 'Libre', questions: (n) => `${n} tanong` },
  armenian: { lang: 'hy', start: 'Սկսել անվճար թեստը', seeAll: 'Տեսնել բոլոր թեստերը', open: 'Սկսել', free: 'ԱՆՎՃԱՐ', freeTool: 'Անվճար', questions: (n) => `${n} հարց` },
  farsi: { lang: 'fa', rtl: true, start: 'شروع آزمون رایگان', seeAll: 'مشاهده همه آزمون‌ها', open: 'شروع', free: 'رایگان', freeTool: 'رایگان', questions: (n) => `${n} سؤال` },
  arabic: { lang: 'ar', rtl: true, start: 'ابدأ الاختبار المجاني', seeAll: 'عرض كل الاختبارات', open: 'ابدأ', free: 'مجاني', freeTool: 'مجاني', questions: (n) => `عدد الأسئلة: ${n}` },
  punjabi: { lang: 'pa', start: 'ਮੁਫ਼ਤ ਅਭਿਆਸ ਟੈਸਟ ਸ਼ੁਰੂ ਕਰੋ', seeAll: 'ਸਾਰੇ ਟੈਸਟ ਵੇਖੋ', open: 'ਸ਼ੁਰੂ ਕਰੋ', free: 'ਮੁਫ਼ਤ', freeTool: 'ਮੁਫ਼ਤ', questions: (n) => `${n} ਸਵਾਲ` },
  hindi: { lang: 'hi', start: 'मुफ़्त अभ्यास परीक्षा शुरू करें', seeAll: 'सभी परीक्षाएं देखें', open: 'शुरू करें', free: 'मुफ़्त', freeTool: 'मुफ़्त', questions: (n) => `${n} प्रश्न` },
  turkish: { lang: 'tr', start: 'Ücretsiz deneme sınavına başla', seeAll: 'Tüm sınavları gör', open: 'Başla', free: 'ÜCRETSİZ', freeTool: 'Ücretsiz', questions: (n) => `${n} soru` },
};

export function hubLabels(slug: string): HubLabels {
  const m = slug.match(/^california-dmv-practice-test-([a-z]+)$/);
  return (m && BY_SUFFIX[m[1]]) || EN;
}
