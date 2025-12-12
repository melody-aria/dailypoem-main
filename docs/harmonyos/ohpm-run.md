---
title: "ohpm run-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run"
author:
published:
created: 2025-11-01
description: "ohpm run 执行用户自定义脚本。 命令格式ohpm run [options] <script_name> [-- <args...>]  功能描述指定运行定义在模块……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
执行用户自定义脚本。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm run [options] <script_name> [-- <args...>]
```

## 功能描述

- 指定运行定义在模块的 oh-package.json5 文件中 scripts 对象内的脚本。
  scripts对象内部支持"key":"value"方式配置多个待执行脚本。如以下示例所示，scriptName1、scriptName2、scriptName3为脚本别名（scriptName）；“echo hello”等为脚本内容（scriptContent），后续内容均参考此说明。
  oh-package.json5中scripts配置示例：
  收起
  自动换行
  深色代码主题
  复制
  ```perl
  {                 "scripts": {    "scriptName1": "echo hello",    "scriptName2": "ohpm run scriptName1",    // 标识符"--"后可以通过'-p'或'--p'形式指定参数key, 可以通过' '或'='连接参数值    "scriptName3": "node test.js -- -paramKey1 paramValue1 -paramKey2=paramValue2 --paramKey3 paramValue3"  }}
  ```
- 脚本内容中可以用ohpm run引用同一个 oh-package.json5 文件中其它脚本别名，如scriptName2；ohpm run 引用关系是一个有向无环图，不支持递归或循环引用。
- 在解析脚本内容出错时，ohpm run命令将直接提示相应错误。比如，脚本内容中引用了一个在同一oh-package.json5文件中不存在的脚本别名；或在执行ohpm run时，发现脚本别名引用关系存在环的情况。

### 传递参数

- ohpm run命令可以通过标识符“--”覆盖被引用脚本的参数或为被引用脚本传递额外的参数，如：
  收起
  自动换行
  深色代码主题
  复制
  ```lua
  ohpm run scriptName3 -- -paramKey1 newValue -paramKey4 paramValue4
  ```
  该示例表明，脚本scriptName3的参数paramKey1会被替换为newValue, 并新增一个参数paramKey4。
- 如果脚本内容为ohpm run scriptName且使用了标识符“--”，则该scriptName对应的脚本内容不能再包含ohpm run相关的描述，避免嵌套引用。

### 支持多命令

支持 && 和 || 两种命令连接符 （&& 和 || 没有优先级区分，命令从左到右执行，不支持用括号来改变各个子命令的优先级），详细请参见下方 [示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#section157898418348) 。

### 约束

| 约束项 | 说明 |
| --- | --- |
| scriptKey 命名约束 | 合法的 scriptKey 的名字可以包含字母（包含大小写），数字，ASCII 冒号:，ASCII下划线 \_ ，ASCII链接符 -，首字母必须是小写字母 |
| scriptContent 约束 | 合法的scriptContent不能引用除ohpm run以外的其它ohpm命令 |
| scriptContent 中使用 ohpm run 的约束 | 1、ohpm run 依赖的其它script别名必须在同一 oh-package.json5 中存在  2、ohpm run 引用关系是一个有向无环图，不支持递归或循环引用 |

## Options

### prefix

可以通过 --prefix 指定包的根目录，该目录下必须存在 oh-package.json5 文件。不支持通过这种方式调用依赖包中的脚本别名。

收起

自动换行

深色代码主题

复制

```
ohpm run --prefix <path> <脚本别名>
```

## 示例

下列所有示例的scripts配置均来自如下oh-package.json5：

收起

自动换行

深色代码主题

复制

```
{  "name": "example",  "version": "1.0.0",  "description": "this is an example for ohpm run.",  "main": "./src/index.ets",  "author": "oh",  "license": "ISC",  "scripts": {    "testLogic": "ohpm run testFail || ohpm run testSuc && ohpm run testSuc",    "testFail": "test1",    "testSuc": "echo hello"  }  ...}
```

### 参数传递的使用示例

收起

自动换行

深色代码主题

复制

```lua
ohpm run script_name -- -arg1=1 --arg2=2 -arg3 3 --arg4 4
```

运行 script\_name 的脚本，并指定脚本中参数arg1，arg2，arg3，arg4，取值分别为1，2，3，4，以上四种参数传递的方法均可生效。

### 成功示例

执行脚本testSuc，如下所示：

收起

自动换行

深色代码主题

复制

```
ohpm run testSuc
```

执行结果：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.17869531008266937621493704784670:50001231000000:2800:8D2EA64DB9D6C553CB880AFBFC2523F778B307FE10E84CB058EC58277476E400.png "点击放大")

### 失败示例

执行脚本testFail，如下所示：

收起

自动换行

深色代码主题

复制

```
ohpm run testFail
```

执行结果：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.19879995704050489741522936943715:50001231000000:2800:BA063B37EEE4F94BD12C4E1AAC3F19261608976090880AAFE0372E27E76A79F5.png "点击放大")

### 逻辑符(&&、||)使用示例

执行脚本testLogic，如下所示：

收起

自动换行

深色代码主题

复制

```
ohpm run testLogic
```

执行结果：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.98186335203617671142092472786619:50001231000000:2800:3DD9DEFB509CBEA69542FDE6177634538BF43B73EFFEF674BD5F3CCFC1D29915.png "点击放大")

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001792216413_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001792216413_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[传递参数](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001792216413_%E4%BC%A0%E9%80%92%E5%8F%82%E6%95%B0)

[支持多命令](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001792216413_%E6%94%AF%E6%8C%81%E5%A4%9A%E5%91%BD%E4%BB%A4)

[约束](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001792216413_%E7%BA%A6%E6%9D%9F)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001745376462_options)

[prefix](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#section153051326152719)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#section157898418348)

[参数传递的使用示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#section13273501332)

[成功示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001792216413_%E6%88%90%E5%8A%9F%E7%A4%BA%E4%BE%8B)

[失败示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001792216413_%E5%A4%B1%E8%B4%A5%E7%A4%BA%E4%BE%8B)

[逻辑符(&&、||)使用示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run#zh-cn_topic_0000001792216413_%E9%80%BB%E8%BE%91%E7%AC%A6%E4%BD%BF%E7%94%A8%E7%A4%BA%E4%BE%8B)