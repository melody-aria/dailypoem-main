---
title: "ohpm unpublish-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish"
author:
published:
created: 2025-11-01
description: "ohpm unpublish 下架已发布的三方库。 命令格式ohpm unpublish [options] [<@group>]<pkg>[@<version>……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
下架已发布的三方库。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm unpublish [options] [<@group>]<pkg>[@<version>]
```

说明

- @group：三方库的命名空间，可选。
- pkg：三方库名称，必选。
- version：三方库的版本号，可选。

## 功能描述

- 从 OpenHarmony 三方库中心仓下架已经发布并审核通过上架的三方库。
- 若不指定版本，则默认下架三方库的所有版本，并且需要加上 -f 配置参数；全部版本均下架后，在 24h 内则不允许重新发布相同名称的三方库。
- 若下架了某个版本，该版本号不允许再次使用，后续发布必须使用新的版本号。
- 若此三方库被其它三方库依赖，则不删除，而是打上 deprecated 的标签；若没有被依赖，则直接删除。

## Options

### force

- 默认值：false
- 类型：Boolean
- 别名：f

强制下架。

### publish\_registry

- 默认值：""
- 类型：URL

可以在 unpublish 命令后面配置 --publish\_registry <r> 参数，指定发布仓库地址。如果未指定，默认从配置中获取发布仓库地址。

### publish\_id

- 默认值：""
- 类型：String

可以在 unpublish 命令后面配置 --publish\_id <id> 参数，指定发布码。

### key\_path

- 默认值：""
- 类型：String

可以在 unpublish 命令后面配置 --key\_path <p> 参数，指定ssh私钥路径。

### fetch\_timeout

- 默认值：60000
- 类型： Number
- 别名：ft

可以在 unpublish 命令后面配置 --ft, --fetch\_timeout <number> 参数，设置操作的超时时间，如果没有指定，默认超时时间为60000ms。

### strict\_ssl

- 默认值：true
- 类型： Boolean

可以在 unpublish 命令后面配置 --strict\_ssl true 参数，校验 https 证书；配置 --strict\_ssl false 参数，不校验 https 证书。

## 示例

下架已发布的三方库，执行以下命令：

收起

自动换行

深色代码主题

复制

```
ohpm unpublish demo@1.0.0 -f
```

结果示例：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.77351540772635700502421369909796:50001231000000:2800:A80252C9BAC850D30CB42EBFC3113EFDE2551DE385ABF5C966DACC5EDEC97FE2.png "点击放大")

[ohpm prepublish](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-prepublish "ohpm prepublish")

[ohpm update](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-update "ohpm update")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#zh-cn_topic_0000001745217274_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#zh-cn_topic_0000001745217274_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#zh-cn_topic_0000001745217274_options)

[force](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#zh-cn_topic_0000001745217274_force)

[publish\_registry](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#zh-cn_topic_0000001745217274_publish_registry)

[publish\_id](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#section10937415125116)

[key\_path](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#section1259174395215)

[fetch\_timeout](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#zh-cn_topic_0000001745217274_fetch_timeout)

[strict\_ssl](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#zh-cn_topic_0000001745217274_strict_ssl)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-unpublish#zh-cn_topic_0000001745217274_%E7%A4%BA%E4%BE%8B)

请输入您想要搜索的关键词