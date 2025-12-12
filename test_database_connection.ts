/**
 * 简化的数据库测试页面
 * 用于验证数据库连接是否正常工作
 */

import { fileIo } from '@kit.CoreFileKit';
import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';

// 数据库配置
const DB_CONFIG: relationalStore.StoreConfig = {
  name: 'poetry.db',
  securityLevel: relationalStore.SecurityLevel.S1
};

let context = AppStorage.get('context') as any;
let UiAbilityContent = context.getHostContext() as common.UIAbilityContext;
let RDBDirectory = UiAbilityContent.databaseDir;

async function testDatabaseConnection(): Promise<string> {
  try {
    console.log('测试数据库连接...');

    // 1. 检查数据库文件是否存在
    const targetPath = `${RDBDirectory}/entry/rdb/poetry.db`;
    try {
      const stat = fileIo.statSync(targetPath);
      console.log('数据库文件存在，大小:', stat.size, 'bytes');
    } catch (err) {
      return '❌ 数据库文件不存在: ' + err;
    }

    // 2. 尝试连接数据库
    const rdbStore = await relationalStore.getRdbStore(UiAbilityContent, DB_CONFIG);
    console.log('✅ 数据库连接成功');

    // 3. 尝试查询表结构
    try {
      const resultSet = await rdbStore.querySql('SELECT COUNT(*) AS total FROM works');
      if (resultSet.goToFirstRow()) {
        const total = resultSet.getLong(resultSet.getColumnIndex('total'));
        console.log('✅ works表存在，记录数:', total);
        rdbStore.close();
        return `✅ 数据库连接正常，包含 ${total} 条诗词记录`;
      } else {
        rdbStore.close();
        return '❌ works表查询返回空结果';
      }
    } catch (queryErr) {
      rdbStore.close();
      return '❌ works表不存在或查询失败: ' + queryErr;
    }

  } catch (err) {
    const error = err as BusinessError;
    return '❌ 数据库连接失败: ' + error.message;
  }
}

export { testDatabaseConnection };