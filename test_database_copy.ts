/**
 * 测试数据库复制过程的脚本
 * 用于诊断为什么会出现"no such table: works"错误
 */

import { fileIo } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';

// 模拟测试函数
function testDatabaseCopy() {
  console.log('=== 开始测试数据库复制过程 ===');

  // 1. 检查原始数据库文件是否存在
  try {
    const originalPath = '/Users/liyin/Workspace/harmonyos/dailypoem/entry/src/main/resources/rawfile/poetry.db';
    const originalStat = fileIo.statSync(originalPath);
    console.log('✅ 原始数据库文件存在，大小:', originalStat.size, 'bytes');
  } catch (err) {
    console.log('❌ 原始数据库文件不存在:', err);
    return;
  }

  // 2. 检查应用沙盒目录
  try {
    const context = AppStorage.get('context') as any;
    const UiAbilityContent = context.getHostContext() as common.UIAbilityContext;
    const RDBDirectory = UiAbilityContent.databaseDir;
    console.log('应用数据库目录:', RDBDirectory);

    // 检查目录是否存在
    try {
      fileIo.accessSync(RDBDirectory);
      console.log('✅ 应用数据库目录存在');
    } catch (dirErr) {
      console.log('❌ 应用数据库目录不存在:', dirErr);
      return;
    }

    // 检查目标文件是否存在
    const targetPath = `${RDBDirectory}/entry/rdb/poetry.db`;
    console.log('目标数据库文件路径:', targetPath);

    try {
      const targetStat = fileIo.statSync(targetPath);
      console.log('✅ 目标数据库文件存在，大小:', targetStat.size, 'bytes');

      // 检查文件大小是否匹配
      const originalStat = fileIo.statSync('/Users/liyin/Workspace/harmonyos/dailypoem/entry/src/main/resources/rawfile/poetry.db');
      if (targetStat.size === originalStat.size) {
        console.log('✅ 文件大小匹配，复制成功');
      } else {
        console.log('⚠️ 文件大小不匹配');
        console.log('原始大小:', originalStat.size);
        console.log('目标大小:', targetStat.size);
      }
    } catch (fileErr) {
      console.log('❌ 目标数据库文件不存在或访问失败:', fileErr);
    }

  } catch (err) {
    console.log('❌ 获取应用上下文失败:', err);
  }

  console.log('=== 数据库复制测试完成 ===');
}

// 导出测试函数
export { testDatabaseCopy };