---
title: "ohpm prepublish-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-prepublish"
author:
published:
created: 2025-11-01
description: "ohpm prepublish 预发布一个三方库。 命令格式ohpm prepublish [options] <har_or_tgz_file>  har_or_tgz_file：压……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
预发布一个三方库。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm prepublish [options] <har_or_tgz_file>
```

说明

- har\_or\_tgz\_file：压缩包路径，可以是.har 包格式和由 hsp 模块打包出来的.tgz 包格式，必选参数。
- ohpm v1.8.0 版本开始支持prepublish命令。

## 功能描述

- 拥有publish命令的所有内容校验规则，可以在发布前检测待发布的三方库能否通过ohpm客户端校验。
- 只校验待发布三方库内容，不对publish\_registry、publish\_id、key\_path等做校验。
- 包的格式、结构及具体校验规则可参考 [publish命令说明](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-publish) 。

## Options

无。

## 示例

预发布工作目录下的三方库，执行以下命令：

收起

自动换行

深色代码主题

复制

```
ohpm prepublish publish_test.har
```

结果示例：

收起

自动换行

深色代码主题

复制

```
C:\Program Files\Huawei\DevEco Studio\tools\ohpm\bin> ohpm prepublish D:\publish_test.harprepublish publish_test 1.0.0 succeed.
```

[ohpm uninstall](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall "ohpm uninstall")

[ohpm unpublish](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish "ohpm unpublish")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-prepublish#zh-cn_topic_0000001792256145_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-prepublish#section978135854714)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-prepublish#section1126202315548)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-prepublish#section1314695465417)

请输入您想要搜索的关键词