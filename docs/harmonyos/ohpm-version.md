---
title: "ohpm version-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version"
author:
published:
created: 2025-11-01
description: "ohpm version 管理模块版本。 命令格式ohpm version [options] [<newversion> | major | minor | patch]  功能描述……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
管理模块版本。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm version [options] [<newversion> | major | minor | patch]
```

## 功能描述

在模块目录中运行此命令以获取或升级版本号，同时将数据回写入 oh-package.json5 中。

## 参数说明

### 无参数

当无参数使用ohpm version命令时，则会将当前模块的版本号打印至标准输出中。

### newversion

newversion 参数应为一个合法的语义化版本，命令会将当前模块版本改写为 newversion 并打印在标准输出中。

### major

当参数为 major 时，有以下几种情况：

- 若无先行版本号，则将主版本号递增 1，其他位置为 0；
- 若存在先行版本号：
    - 当次版本号、修订号都为 0 时，则主版本号不变，而将先行版本号删掉。即 1.0.0-beta.1 升级为 1.0.0；
    - 当次版本号、修订号任意一个不为 0 时，则将主版本号递增1，其他位置为 0，并删除先行版本号。即 1.0.1-beta.1 升级为 2.0.0。

### minor

当参数为 minor 时，固定主版本号，变化次版本号与修订号，有以下几种情况：

- 若无先行版本号，则将次版本号递增 1，修订号置为 0；
- 若存在先行版本号:
    - 当修订号为 0 时，则次版本号不变，而将先行版本号删除。即 1.1.0-beta.1 升级为 1.1.0;
    - 当修订号不为 0 时，则将次版本号递增 1，修订号置为 0，同时删除先行版本号，即 1.1.1-beta.1 升级为 1.2.0。

### patch

当参数为 patch 时，固定主版本号与次版本号，变化修订号，有以下几种情况：

- 若无先行版本号，则修订号递增 1。即 1.0.0 升级为 1.0.1；
- 若存在先行版本号，则仅删除先行版本号。即 1.0.0-beta.1 升级为 1.0.0。

## Options

### prefix

- 默认值：""
- 类型： string

可以在 version 命令后面配置 --prefix <string> 参数，用来指定包的根目录，该目录下必须存在 oh-package.json5 文件。

### parameterFile

- 默认值：无
- 类型： string
- 别名：pf

可以在 version 命令后面配置 --pf <string> 或者 --parameterFile <string> 参数，用来指定参数化配置文件地址。使用该命令前需保证项目级别的oh-package.json5中已配置parameterFile参数。

## 示例

当前模块为 entry，版本号为 1.0.0，在当前模块的根目录执行：

收起

自动换行

深色代码主题

复制

```
ohpm version
```

结果示例：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.80534576340948343102890514362920:50001231000000:2800:F6C637A6A99C50F8D5EC45CFD7B2F114394ADE6DD2063B313F72A48711792926.png "点击放大")

接着执行：

收起

自动换行

深色代码主题

复制

```
ohpm version 1.0.1-beta.1
```

结果示例：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.38828870295479013797220329469893:50001231000000:2800:F5929803E877714036E0BBDE988D263ED491660F0BFC72439ED1F6A4F59E9C67.png "点击放大")

接着执行：

收起

自动换行

深色代码主题

复制

```
ohpm version major
```

结果示例：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.54707287560777322741487547642403:50001231000000:2800:4FB6A5A27BA8718FF1A488298862D5904C1F39F3C7039164D8E6F0207BE85D26.png "点击放大")

[ohpm root](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-root "ohpm root")

[ohpm cache clean](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-cache "ohpm cache clean")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[参数说明](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_%E5%8F%82%E6%95%B0%E8%AF%B4%E6%98%8E)

[无参数](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_%E6%97%A0%E5%8F%82%E6%95%B0)

[newversion](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_newversion)

[major](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_major)

[minor](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_minor)

[patch](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_patch)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_options)

[prefix](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_prefix)

[parameterFile](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#section1617219566568)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version#zh-cn_topic_0000001745376462_%E7%A4%BA%E4%BE%8B)

请输入您想要搜索的关键词