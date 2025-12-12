---
title: "ohpm uninstall-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall"
author:
published:
created: 2025-11-01
description: "ohpm uninstall 卸载三方库。 命令格式ohpm uninstall [options] [<@group>/]<pkg> ...alias: un  @gr……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
卸载三方库。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm uninstall [options] [<@group>/]<pkg> ...alias: un
```

说明

- @group：三方库的命名空间，可选。
- pkg：三方库名称，必选。

## 功能描述

卸载指定已安装的模块，并将 oh-package.json5 文件中 dependencies、devDependencies 属性里移除指定三方库信息；若没有指定三方库，则不做任何动作。

如无需在 oh-package.json5 文件中 dependencies、devDependencies 属性里移除指定三方库信息，则可配置 --no-save 参数。

## Options

### all

- 默认值：false
- 类型：Boolean

您可以在 uninstall 命令后面配置 --all 参数，表示卸载当前模块指定依赖成功后同时安装当前工程下的所有模块的依赖。

### no-save

- 默认值：false
- 类型：Boolean

您可以在 uninstall 命令后面配置 --no-save 参数，卸载的三方库信息不会从 oh-package.json5 文件中删除。

### prefix

- 默认值：""
- 类型： string

可以在 uninstall 命令后面配置 --prefix <string> 参数，用来指定包的根目录，该目录下必须存在 oh-package.json5 文件。

### registry

- 默认值：""
- 类型：URL

可以在 uninstall 命令后面配置 --registry <registry> 参数，当检测到oh-package.json5文件存在未安装的三方包时，卸载命令执行后，会自动从registry指定的仓库中下载并安装该三方包；如果没有指定，默认从配置中获取仓库地址。

### fetch\_timeout

- 默认值：60000
- 类型：Number
- 别名：ft

可以在 uninstall 命令后面配置 --ft <number> 或者 --fetch\_timeout <number> 参数，设置操作的超时时间，如果没有指定，默认超时时间为60000ms。

### strict\_ssl

- 默认值：true
- 类型：Boolean

可以在 uninstall 命令后面配置 --strict\_ssl true 参数，校验 https 证书；配置 --strict\_ssl false 参数，不校验 https 证书。

### experimental-concurrently-safe

- 默认值：true
- 类型：Boolean

可以在 uninstall 命令后面配置 --experimental-concurrently-safe 参数，并发安全地安装依赖。这是一个实验性选项。

## 示例

从当前工程下卸载 **直接** 依赖的某个package。

执行以下命令：

收起

自动换行

深色代码主题

复制

```
ohpm uninstall lottie
```

说明

- ohpm 1.0.0~1.3.0
    - 使用 ohpm 卸载时，如果 json 是直接依赖的三方包，则当前工程 oh\_modules 目录下文件夹 lottie 目录被删除，以及 json 对应的间接依赖也可能被删除（若间接依赖的包没有被其他三方包关联引用的情况下）。
    - oh-package.json5 文件中 dependencies 属性删除对应的行（例如："lottie": "2.0.7"）。
- ohpm 1.4.x
    - ohpm 客户端从 1.4.0 版本开始，使用 ohpm 卸载时，项目级 oh\_modules 目录下的文件夹 lottie 目录 **不会** 被删除，模块级 oh\_modules 目录下的文件夹 lottie 目录会被删除。
    - oh-package.json5 文件中 dependencies 属性删除对应的行（例如："lottie": "2.0.7"）。

[ohpm publish](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-publish "ohpm publish")

[ohpm prepublish](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-prepublish "ohpm prepublish")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_options)

[all](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#section1078041916911)

[no-save](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_no-save)

[prefix](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_prefix)

[registry](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_registry)

[fetch\_timeout](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_fetch_timeout)

[strict\_ssl](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_strict_ssl)

[experimental-concurrently-safe](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#section233184718292)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-uninstall#zh-cn_topic_0000001745376458_%E7%A4%BA%E4%BE%8B)

请输入您想要搜索的关键词