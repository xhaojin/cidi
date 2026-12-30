/**
 * 文献 PDF 的沙箱文件管理。
 * 文件选择器返回的 URI 只读权限是临时的，导入后需要复制到应用沙箱。
 */
import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { LiteratureLanguage } from '../model/Models';

export class PdfFileService {
  private static directory(context: common.UIAbilityContext): string {
    return `${context.filesDir}/literature_pdfs`;
  }

  private static ensureDirectory(context: common.UIAbilityContext): string {
    const dir = PdfFileService.directory(context);
    if (!fileIo.accessSync(dir)) {
      fileIo.mkdirSync(dir, true);
    }
    return dir;
  }

  /**
   * 将用户选中的 PDF 复制到应用沙箱，返回保存路径；失败返回空字符串。
   */
  static async copyToSandbox(context: common.UIAbilityContext, sourceUri: string, fileId: string): Promise<string> {
    let sourceFd = -1;
    let targetFd = -1;
    try {
      const dir = PdfFileService.ensureDirectory(context);
      const destPath = `${dir}/${fileId}.pdf`;
      sourceFd = fileIo.openSync(sourceUri, fileIo.OpenMode.READ_ONLY).fd;
      targetFd = fileIo.openSync(destPath,
        fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC).fd;
      await fileIo.copyFile(sourceFd, targetFd);
      return destPath;
    } catch (error) {
      return '';
    } finally {
      if (sourceFd >= 0) {
        fileIo.closeSync(sourceFd);
      }
      if (targetFd >= 0) {
        fileIo.closeSync(targetFd);
      }
    }
  }

  static exists(path?: string): boolean {
    if (path === undefined || path.length === 0) {
      return false;
    }
    try {
      return fileIo.accessSync(path);
    } catch (error) {
      return false;
    }
  }

  static deleteFile(path?: string): void {
    if (!PdfFileService.exists(path)) {
      return;
    }
    try {
      fileIo.unlinkSync(path as string);
    } catch (error) {
      // PDF 清理失败不应阻塞文献删除。
    }
  }

  static fileNameFromUri(uri: string): string {
    const withoutQuery = uri.split('?')[0];
    const parts = withoutQuery.split('/');
    let name = parts.length > 0 ? parts[parts.length - 1] : '';
    try {
      name = decodeURIComponent(name);
    } catch (error) {
      // 保留未解码名称。
    }
    return name.length > 0 ? name : '文献.pdf';
  }

  static titleFromFileName(fileName: string): string {
    let title = fileName.trim();
    if (title.toLowerCase().endsWith('.pdf')) {
      title = title.substring(0, title.length - 4);
    }
    title = title.trim();
    return title.length > 0 ? title : '未命名文献';
  }

  static languageFromFileName(fileName: string): LiteratureLanguage {
    // 文件名包含中文字符时按中文文献处理，其余按英文处理。
    for (let i = 0; i < fileName.length; i++) {
      if (fileName.charCodeAt(i) >= 0x4e00 && fileName.charCodeAt(i) <= 0x9fff) {
        return LiteratureLanguage.ZH;
      }
    }
    return LiteratureLanguage.EN;
  }
}
