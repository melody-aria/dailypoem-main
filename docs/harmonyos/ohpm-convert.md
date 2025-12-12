---
title: "ohpm convert-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-convert"
author:
published:
created: 2025-11-01
description: "ohpm convert 将npm三方库转换为ohpm三方库。 命令格式ohpm convert [[<@group>/]<pkg>[@<version> | ……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
将npm三方库转换为ohpm三方库。

## 命令格式

收起

自动换行

深色代码主题

复制

```
ohpm convert [[<@group>/]<pkg>[@<version> | @tag:<tag>]] --registry <string> [--publish]ohpm convert <node_modules_path> [--publish]
```

说明

- @group：三方库的命名空间，可选。
- pkg：三方库名称，必选。
- version：三方库的版本号，可选。
- tag：三方库的标签，标签会标记三方库的某个版本号，可选。

## 功能描述

将指定npm仓库中的某个包或者本地node\_modules目录下的包转换成满足ohpm格式要求的HAR包，并保存至当前工作目录，转换后的包将支持上传至ohpm-repo私仓或OpenHarmony三方库中心仓。

- ohpm convert @group/pkg@version --registry <npm仓库地址>
  下载指定仓库中的某个包及其所有依赖项，并且将该包及其依赖转换为满足ohpm格式要求的HAR包。
- ohpm convert <node\_modules\_path>
  转换本地node\_modules中的所有包为满足ohpm格式要求的HAR包，<node\_modules\_path>必须为npm执行install命令后生成的node\_modules目录。
  示例：
  收起
  自动换行
  深色代码主题
  复制
  ```bash
  ohpm convert ./xxxx/node_modules
  ```

## Options

### registry

- 默认值：无
- 类型：URL

可以在convert命令后面配置 --registry <registry> 参数，指定仓库地址。如果指定了--registry，convert命令将从远程仓库地址下载指定的包及其依赖后，进行转换处理。如果没有指定--registry，convert命令将从本地node\_modules目录进行转换处理。

### publish

- 默认值：false
- 类型： Boolean

可以在 convert命令后面配置 --publish 参数 ，若指定该参数，执行convert命令前请确认.ohpmrc推包相关配置无误，当所有包转换完成后将根据.ohpmrc中的配置依次进行推包。

## 示例

**转换远程npm三方库中的包**

转换npm三方库中的axios包，执行以下命令：

收起

自动换行

深色代码主题

复制

```sql
ohpm convert axios --registry https://registry.npmjs.org/
```

结果示例：

收起

自动换行

深色代码主题

复制

```sql
PS C:\Users\xxxxx\Desktop> ohpm convert axios --registry https://registry.npmjs.org...ohpm INFO: > start convert package: asynckit@0.4.0ohpm INFO: > start convert package: axios@1.6.8ohpm INFO: > start convert package: combined-stream@1.0.8...ohpm INFO: A total of 9 packets are converted successfully.ohpm INFO: Converted packages are saved to the "C:\Users\xxxxx\Desktop\convert_1712127991590" directory.
```

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171331.12609765367803607856627206353840:50001231000000:2800:C7E62E1CFB1DB5E4D4B30525B6C0AEB2D72E8D8B2D16E7B3A9F5606D3B283F81.png "点击放大")

**转换本地node\_modules目录中的包**

执行npm install uuid后，转换本地node\_modules目录中的包，执行以下命令：

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171331.07107793301416937281007261909747:50001231000000:2800:52CE688BD51531A8F46D87970E219CD6D03F9A334A76C493920AE6A713869870.png)

收起

自动换行

深色代码主题

复制

```sql
ohpm convert C:\Users\xxxxx\Desktop\uuidInstallDir\node_modules
```

结果示例：

收起

自动换行

深色代码主题

复制

```sql
PS C:\Users\xxxxx\Desktop> ohpm convert C:\Users\xxxxx\Desktop\uuidInstallDir\node_modulesohpm INFO: > start convert package: uuid...ohpm INFO: A total of 1 package(s) are converted successfully.ohpm INFO: Converted packages are saved to the "C:\Users\xxxxx\Desktop\convert_1712128912583" directory.
```

![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171331.21303433083194065049133342706983:50001231000000:2800:0F0F497CEC912EBF7B90E222B194BDE41916C19AF879DFD75BCBE00DEE9D4903.png)

[ohpm dist-tags](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-dist-tags "ohpm dist-tags")

[搭建流水线](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-command-line-building-app "搭建流水线")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-convert#zh-cn_topic_0000001745217270_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-convert#zh-cn_topic_0000001745217270_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-convert#zh-cn_topic_0000001745217270_options)

[registry](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-convert#zh-cn_topic_0000001745217270_registry)

[publish](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-convert#zh-cn_topic_0000001745217270_fetch_timeout)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-convert#zh-cn_topic_0000001745217270_%E7%A4%BA%E4%BE%8B)

请输入您想要搜索的关键词