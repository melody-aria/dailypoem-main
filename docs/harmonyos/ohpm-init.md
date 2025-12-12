---
title: "ohpm init-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-init"
author:
published:
created: 2025-11-01
description: "ohpm init 创建 oh-package.json5 文件。 命令格式ohpm init [options]  功能描述在工作目录下，生成一个新的 oh-package.json5 文件，初……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
创建 oh-package.json5 文件。

## 命令格式

收起

自动换行

深色代码主题

复制

```csharp
ohpm init [options]
```

## 功能描述

在工作目录下，生成一个新的 oh-package.json5 文件，初始化一个 package。

执行命令时，命令行会出现交互界面，可填写一系列关于三方库的基本信息，例如：三方库名称、版本等。ohpm 会根据现有字段、依赖项和所选选项做出合理的猜测，它会保留已设置的任何字段和值，在工作目录下创建一个 oh-package.json5 文件。

## Options

### yes

- 默认值：null
- 类型：null 或 Boolean
- 别名：y

可以在 init 命令后面指定 -y或者--yes 参数，命令行将会完全跳过交互界面，创建默认的 oh-package.json5 文件。

默认内容如下：

收起

自动换行

深色代码主题

复制

```csharp
{    "name": "work_dir",    "version": "1.0.0",    "description": "",    "main": "index.ets",    "author": "",    "license": "ISC",    "dependencies": {}  }
```

说明

若当前工作目录下不存在 oh-package.json5 文件，则文件中 name 字段默认为当前工作目录名称；若当前工作目录下已存在 oh-package.json5 文件，则新文件中 name 字段复用已存在文件中的 name 字段，并且最后覆盖原有oh-package.json5文件。

### group

- 默认值：当前项目的命名空间 或 ""
- 类型：String
- 别名：g

可以在 init 命令后面配置 -g <group\_name> 或者 --group <group\_name>参数，创建一个 oh-package.json5 文件，其中 name 字段的命名空间为 @group\_name。

## 示例

- 当前工作目录下不存在 oh-package.json5 文件。
  在" D:\\demo " 路径下，执行如下命令：
  收起
  自动换行
  深色代码主题
  复制
  ```csharp
  ohpm init -y
  ```
  执行结果为：
  收起
  自动换行
  深色代码主题
  复制
  ```csharp
  Wrote to D:\demo\oh-package.json5:
  {    "name": "demo",    "version": "1.0.0",    "description": "",    "main": "index.ets",    "author": "",    "license": "ISC",    "dependencies": {}}
  ```
- 当前工作目录下已存在其中 name 字段为 demo\_name 的 oh-package.json5 文件。
  在" D:\\demo " 路径下，执行如下命令：
  收起
  自动换行
  深色代码主题
  复制
  ```csharp
  ohpm init -y
  ```
  执行结果为：
  收起
  自动换行
  深色代码主题
  复制
  ```csharp
  Wrote to D:\demo\oh-package.json5:
  {    "name": "demo_name",    "version": "1.0.0",    "description": "",    "main": "index.ets",    "author": "",    "license": "ISC",    "dependencies": {}}
  ```
- 创建一个 oh-package.json5 文件，其中参数 name 字段为 "@group\_name/demo" ，而不是仅为 "demo"。
  收起
  自动换行
  深色代码主题
  复制
  ```csharp
  ohpm init -g group_name
  ```
  执行结果为：问卷中 name 字段自动显示为 @group\_name/demo。
  收起
  自动换行
  深色代码主题
  复制
  ```csharp
  package name: (@group_name/demo)
  ```

[ohpm info](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-info "ohpm info")

[ohpm install](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-install "ohpm install")

意见反馈

以上内容对您是否有帮助？

意见反馈

如果您有其他疑问，您也可以通过开发者社区问答频道来和我们联系探讨。

[社区提问](https://developer.huawei.com/consumer/cn/forum/) [智能客服提问](https://developer.huawei.com/consumer/cn/customerService/#/bot-dev-top/faq-top/faq-talk-top)

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-init#zh-cn_topic_0000001745376454_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-init#zh-cn_topic_0000001745376454_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-init#zh-cn_topic_0000001745376454_options)

[yes](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-init#zh-cn_topic_0000001745376454_yes)

[group](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-init#zh-cn_topic_0000001745376454_group)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-init#zh-cn_topic_0000001745376454_%E7%A4%BA%E4%BE%8B)

请输入您想要搜索的关键词