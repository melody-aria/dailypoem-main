---
title: "ohpm root-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-root"
author:
published:
created: 2025-11-01
description: "ohpm root 在标准输出中打印有效的 oh_modules 目录路径信息。 命令格式ohpm root  功能描述可以在模块的任意子目录下执行，用于打印命令工作路径下所在包的有效 oh_mo……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
在标准输出中打印有效的 oh\_modules 目录路径信息。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm root
```

## 功能描述

可以在模块的任意子目录下执行，用于打印命令工作路径下所在包的有效 oh\_modules 目录路径信息。

## Options

### prefix

- 默认值：""
- 类型： string

可以在 root 命令后面配置 --prefix <string> 参数，用来指定包的根目录，该目录下必须存在 oh-package.json5 文件，将会打印该根目录中有效的 oh\_modules 目录路径信息。

## 示例

项目结构为：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.30841155443290229844655027282953:50001231000000:2800:24DC1F846C092E40ECC452844DADEBBC81A275F9DE22A449FC389A9076643ED0.png)

在entry模块的src目录下执行：

收起

自动换行

深色代码主题

复制

```
ohpm root
```

结果示例：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.44471927285652462390477245681638:50001231000000:2800:8535D850FE2E8453E48AC7B3BD405CB1D95613C84C8C47B9C2984EA6EE1A0546.png)

[ohpm update](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-update "ohpm update")

[ohpm version](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version "ohpm version")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-root#zh-cn_topic_0000001792256149_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-root#zh-cn_topic_0000001792256149_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-root#zh-cn_topic_0000001792256149_options)

[prefix](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-root#zh-cn_topic_0000001792256149_prefix)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-root#zh-cn_topic_0000001792256149_%E7%A4%BA%E4%BE%8B)

请输入您想要搜索的关键词