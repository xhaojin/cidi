/**
 * 次第 · 设计令牌
 * 统一品牌色、间距、圆角与图表配色，页面不得散落魔法值。
 */
export class AppTheme {
  // Brand
  static readonly PRIMARY: string = '#2454D6';
  static readonly PRIMARY_DARK: string = '#173A9C';
  static readonly PRIMARY_LIGHT: string = '#5B82F2';
  static readonly PRIMARY_SOFT: string = '#E9EFFF';

  // Semantic
  static readonly SUCCESS: string = '#168A68';
  static readonly SUCCESS_SOFT: string = '#E5F6EF';
  static readonly WARNING: string = '#C47A16';
  static readonly WARNING_SOFT: string = '#FFF3DF';
  static readonly DANGER: string = '#C94A48';
  static readonly DANGER_SOFT: string = '#FDECEC';
  static readonly NEUTRAL: string = '#6E7686';
  static readonly NEUTRAL_SOFT: string = '#EEF1F6';

  // Chart / focus categories
  static readonly CHART_READING: string = '#6C63E8';
  static readonly CHART_WRITING: string = '#2F6BE8';
  static readonly CHART_EXPERIMENT: string = '#38A9C9';
  static readonly CHART_THINKING: string = '#E7B84A';

  // Surfaces
  static readonly PAGE_BG: string = '#F5F6FA';
  static readonly SURFACE: string = '#FFFFFF';
  static readonly SURFACE_ALT: string = '#F2F4F8';
  static readonly INK: string = '#171A22';
  static readonly INK_SECONDARY: string = '#5E6575';
  static readonly INK_TERTIARY: string = '#939AA9';
  static readonly DIVIDER: string = '#E8EBF2';

  // Spacing (8pt grid)
  static readonly SPACE_4: number = 4;
  static readonly SPACE_8: number = 8;
  static readonly SPACE_12: number = 12;
  static readonly SPACE_16: number = 16;
  static readonly SPACE_20: number = 20;
  static readonly SPACE_24: number = 24;
  static readonly SPACE_32: number = 32;

  // Radius
  static readonly RADIUS_SM: number = 10;
  static readonly RADIUS_MD: number = 16;
  static readonly RADIUS_LG: number = 22;
  static readonly RADIUS_XL: number = 28;

  // Type scale
  static readonly FONT_DISPLAY: number = 30;
  static readonly FONT_TITLE: number = 24;
  static readonly FONT_HEADING: number = 18;
  static readonly FONT_BODY: number = 15;
  static readonly FONT_CAPTION: number = 13;
  static readonly FONT_MICRO: number = 11;

  // Layout
  // 手机单栏阅读宽度；宽度不足时由 width('100%') 自动收缩。
  // 平板横屏时允许更宽的内容区，避免左右出现大面积空白。
  static readonly PAGE_MAX_WIDTH: number = 1120;
  static readonly PAGE_PADDING: number = 20;
}

export class IconSize {
  static readonly SM: number = 16;
  static readonly MD: number = 20;
  static readonly LG: number = 24;
}
