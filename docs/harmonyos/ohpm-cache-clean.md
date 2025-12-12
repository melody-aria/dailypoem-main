---
title: "ohpm cache clean-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-cache"
author:
published:
created: 2025-11-01
description: "ohpm cache clean 清理 ohpm 缓存文件夹。 命令格式ohpm cache clean  功能描述用于清理 ohpm 缓存文件夹。  示例清理 ohpm 缓存文件夹，可执行以下命……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
您当前正在浏览HarmonyOS最新文档，覆盖已发布的所有API版本，可在API参考中 [筛选您使用的API版本](https://developer.huawei.com/consumer/cn/doc/harmonyos-releases/doc-updates#section1810915471038) 。详细的版本配套关系请参考 [版本说明](https://developer.huawei.com/consumer/cn/doc/harmonyos-releases/overview-allversion) 。

清理 ohpm 缓存文件夹。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm cache clean
```

## 功能描述

用于清理 ohpm 缓存文件夹。

## 示例

清理 ohpm 缓存文件夹，可执行以下命令：

收起

自动换行

深色代码主题

复制

```
ohpm cache clean
```

结果示例：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171330.80941353370220060649719354951901:50001231000000:2800:3DEB3EAB01EB3130461EA466502E9DE9DD6C416EF03DB1F30A0B330C67ED2451.png)

### 关于缓存设计的说明

ohpm 将缓存数据存储在配置的 cache 目录下名为 content-v1 的文件夹中，存储所有通过 http 请求获取的 HAR 包数据。包的路径使用包的 sha512 哈希值分割成 3 端，第 1、2 位作为第一级目录，哈希值第 3、4 位作为第二级目录，哈希值第 5 位到结尾的所有字符作为文件名。使用哈希值可以将文件较均匀地分布在各个目录下，分成 3 层目录结构避免一个目录下文件数量过多，可以提升文件索引效率。

### 配置

缓存的配置方式见 [ohpmrc](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpmrc) 。

[ohpm version](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-version "ohpm version")

[ohpm run](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-run "ohpm run")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-cache#zh-cn_topic_0000001745217278_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-cache#zh-cn_topic_0000001745217278_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-cache#zh-cn_topic_0000001792256153_%E7%A4%BA%E4%BE%8B)

[关于缓存设计的说明](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-cache#zh-cn_topic_0000001745217278_%E5%85%B3%E4%BA%8E%E7%BC%93%E5%AD%98%E8%AE%BE%E8%AE%A1%E7%9A%84%E8%AF%B4%E6%98%8E)

[配置](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-cache#zh-cn_topic_0000001745217278_%E9%85%8D%E7%BD%AE)

请输入您想要搜索的关键词