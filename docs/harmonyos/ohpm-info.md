---
title: "ohpm info-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info"
author:
published:
created: 2025-11-01
description: "ohpm info 查询指定三方库的具体信息。 命令格式ohpm info [options] [<@group>/]<pkg>[@<version> | @t……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
查询指定三方库的具体信息。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm info [options] [<@group>/]<pkg>[@<version> | @tag:<tag>]
```

说明

- @group：三方库的命名空间，可选。
- pkg：三方库名称，必选。
- version：三方库的版本号，可选。
- tag：三方库的标签，标签会标记三方库的某个版本号，可选。

## 功能描述

用于调用云端查询接口，查看指定包的详细信息，并将结果进行标准输出。

## Options

### registry

- 默认值：""
- 类型：URL

可以在 info 命令后面配置 --registry <registry> 参数，指定仓库地址；如果没有指定，默认从配置中获取仓库地址。

### fetch\_timeout

- 默认值：60000
- 类型： Number
- 别名：ft

可以在 info 命令后面配置 --ft <number> 或者 --fetch\_timeout <number> 参数，用以设置操作的超时时间，如果没有指定，默认超时时间为60000ms。

### strict\_ssl

- 默认值：true
- 类型： Boolean

可以在 info 命令后面配置 --strict\_ssl true 参数，校验 https 证书；配置 --strict\_ssl false 参数，不校验https证书。

注意

上述选项中配置的registry，fetch\_timeout和strict\_ssl，仅在执行当前info命令时生效，不会修改项目级或者用户级的配置文件。

## 示例

执行以下命令：

收起

自动换行

深色代码主题

复制

```swift
ohpm info @ohos/lottie --registry https://ohpm.openharmony.cn/ohpm
```

结果示例：

收起

自动换行

深色代码主题

复制

```swift
➜ ohpm info @ohos/lottie --registry https://ohpm.openharmony.cn/ohpm
@ohos/lottie@2.0.10-rc.1 | MIT | deps: none | versions: 15lottie是一个适用于OpenHarmony的动画库，它可以使用Bodymovin解析以json格式导出的Adobe After Effects动画，并在移动设备上进行本地渲染
keywords: OpenHarmony, HarmonyOS, Lottie
dist.tarball: https://repo.harmonyos.com/ohpm/@ohos/lottie/-/lottie-2.0.10-rc.1.har.integrity: sha512-fjdc1qJeEax+4/wA1eHdjvtLBOFxRGeU4J2F9Q1b+yRYjmZnzL6GCA241Ku5iyzG5j2RUZi6tyBa0rpyQnjhPg==
dist-tags:latest: 2.0.10-rc.1
published 15 hours ago by ohos_tpc
```

[ohpm help](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-help "ohpm help")

[ohpm init](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-init "ohpm init")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info#zh-cn_topic_0000001792256141_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info#zh-cn_topic_0000001792256141_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info#zh-cn_topic_0000001792256141_options)

[registry](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info#zh-cn_topic_0000001792256141_registry)

[fetch\_timeout](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info#zh-cn_topic_0000001792256141_fetch_timeout)

[strict\_ssl](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info#zh-cn_topic_0000001792256141_strict_ssl)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info#zh-cn_topic_0000001792256141_%E7%A4%BA%E4%BE%8B)

请输入您想要搜索的关键词