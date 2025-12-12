---
title: "ohpm clean-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-clean"
author:
published:
created: 2025-11-01
description: "ohpm clean 清理工程下所有模块的ohpm安装产物。 命令格式ohpm clean|cls   功能描述清理工程下所有模块的oh_modules目录、oh-package-lock.jso……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
清理工程下所有模块的ohpm安装产物。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm clean|cls
```

## 功能描述

清理工程下所有模块的oh\_modules目录、oh-package-lock.json5文件和oh-package-targetName-lock.json5文件(指定选项--target\_path安装时生成)，清理完成后会在控制台打印耗时信息。

## Options

### keep-lockfile

- 默认值：false
- 类型： Boolean
- 别名：kl

可以在 clean 命令后面配置--kl或者--keep-lockfile参数，执行清理时会保留oh-package-lock.json5文件和oh-package-targetName-lock.json5文件(指定选项--target\_path安装时生成)。

## 注意事项

- clean命令只会清理工程根目录和在build-profile.json5文件中modules节点下配置的模块。
- 当build-profile.json5文件不存在时，当前oh-package.json5文件所在目录即为工程根目录。

## 示例

当前工程为 test，子模块为testModule1，工程结构如下：

收起

自动换行

深色代码主题

复制

```
test |————testModule1        |————libs        |————oh-package.json5 |————build-profile.json5 |————oh-package.json5
```

在当前工程的任意子目录执行（以libs目录下执行为例）：

收起

自动换行

深色代码主题

复制

```
ohpm clean
```

结果示例：

收起

自动换行

深色代码主题

复制

```
D:\test\testModule1\libs>ohpm clean ohpm DEBUG: startClean. ohpm DEBUG: clean all modules under: D:\test ohpm DEBUG: begin to clean module: D:\test\testModule1 ohpm DEBUG: begin to clean module: D:\test ohpm DEBUG: clean module: D:\test\testModule1 succeed. ohpm DEBUG: clean module: D:\test succeed. clean completed in 0s 67ms
```

[ohpm ping](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-ping "ohpm ping")

[ohpm dist-tags](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-dist-tags "ohpm dist-tags")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-clean#section15031526184116)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-clean#section3562183220411)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-clean#section184194654117)

[keep-lockfile](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-clean#zh-cn_topic_0000001745217270_fetch_timeout)

[注意事项](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-clean#section85971249174112)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-clean#section11339133216434)

请输入您想要搜索的关键词