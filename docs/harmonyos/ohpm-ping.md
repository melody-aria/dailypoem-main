---
title: "ohpm ping-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-ping"
author:
published:
created: 2025-11-01
description: "ohpm ping  ping ohpm 仓库地址。 命令格式ohpm ping  功能描述对给定的或者是配置中的仓库地址进行身份验证。如果有效，将会输出相关信息，比如以下内容： ohpm INF……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
ping ohpm 仓库地址。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm ping
```

## 功能描述

对给定的或者是配置中的仓库地址进行身份验证。如果有效，将会输出相关信息，比如以下内容：

收起

自动换行

深色代码主题

复制

```
ohpm INFO: PING your_registryohpm INFO: PONG 255ms
```

否则将会输出错误信息，比如以下内容：

收起

自动换行

深色代码主题

复制

```
ohpm INFO: PING your_registryohpm ERROR: HttpCode 404, API ping in your_registry - Not Found
```

## Options

### registry

- 默认值：""
- 类型：URL

可以在 ping 命令后面配置 --registry <registry> 参数，指定仓库地址；如果没有指定，默认从配置中获取仓库地址。

### fetch\_timeout

- 默认值：60000
- 类型： Number
- 别名：ft

可以在 ping 命令后面配置 --ft <number> 或者 --fetch\_timeout <number> 参数，设置操作的超时时间，如果没有指定，默认超时时间为 60000 ms。

### strict\_ssl

- 默认值：true
- 类型：Boolean

可以在 ping 命令后面配置 --strict\_ssl true 参数，校验 https 证书；配置 --strict\_ssl false 参数，不校验 https 证书。

[ohpm --version](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm--version "ohpm --version")

[ohpm clean](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-clean "ohpm clean")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-ping#zh-cn_topic_0000001745376466_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-ping#zh-cn_topic_0000001745376466_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-ping#zh-cn_topic_0000001745376466_options)

[registry](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-ping#zh-cn_topic_0000001745376466_registry)

[fetch\_timeout](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-ping#zh-cn_topic_0000001745376466_fetch_timeout)

[strict\_ssl](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-ping#zh-cn_topic_0000001745376466_strict_ssl)

请输入您想要搜索的关键词