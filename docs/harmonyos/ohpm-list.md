---
title: "ohpm list-常用命令-三方依赖管理工具（ohpm）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list"
author:
published:
created: 2025-11-01
description: "ohpm list 列出已安装的三方库。 命令格式ohpm list [options] [[<@group>/]<pkg>[@<version>]]alia……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
列出已安装的三方库。

## 命令格式

收起

自动换行

深色代码主题

复制

```lua
ohpm list [options] [[<@group>/]<pkg>[@<version>]]alias: ls
```

说明

- @group：三方库的命名空间，可选。
- pkg：三方库名称，可选。
- version：三方库的版本号，可选。

## 功能描述

以树形结构列出当前项目安装的所有三方库信息，以及它们的依赖关系。

当指定三方库名称时，会列出指定三方库名称的所有父依赖；当未指定三方库名称时，默认只列出所有的直接依赖，可通过添加选项 depth 来指定要打印的依赖层级。

## Options

### depth

- 默认值：0
- 类型：number
- 别名：d

可以在 list 命令后面配置 -d <number> 或者 --depth <number> 参数，设置输出树形结构的最大深度，超过该深度则不进行输出，不配置则取默认值 0，只展示直接依赖。

### json

- 默认值：无
- 别名：j

可以在 list 命令后面配置 -j 或者 --json 参数，以 json 格式输出当前项目安装的所有三方库信息，以及它们的依赖关系。

### prefix

- 默认值：""
- 类型： string

可以在 list 命令后面配置 --prefix <string> 参数，用来指定包的根目录，该目录下必须存在 oh-package.json5 文件。

### parameterFile

- 默认值：无
- 类型： string
- 别名：pf

可以在 list 命令后面配置 --pf <string> 或者 --parameterFile <string> 参数，用来指定参数化配置文件地址。使用该命令前需保证项目级别的oh-package.json5中已配置parameterFile参数。

### recursive

- 默认值：无
- 别名：r

OHPM客户端从5.2.0版本开始，可以在 list 命令后面配置 -r 或者 --recursive 参数，以打印工程所有module安装的三方库信息，以及它们的依赖关系。

### target\_path

- 默认值：无
- 类型：string

可以在 list 命令后面配置 --target\_path <string> 参数，用来指定在特定目标产物target语境下各模块的依赖配置文件（oh-package.json5）的路径。在执行ohpm list时，ohpm会优先安装<target\_path>/<moduleName>/oh-package.json5文件中依赖。详情参见 [target\_path](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-install#section79331822125611) 。

## 示例

- 查看当前项目安装的 **所有** 三方库及依赖关系。
  执行以下命令：
  收起
  自动换行
  深色代码主题
  复制
  ```lua
  ohpm list
  ```
  结果示例：
  ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171329.33055484744063842047218483404155:50001231000000:2800:BF82DE87553138647C568C0D478F595B30CDFAB5FEC5591C69AC92B095390A27.png "点击放大")
- 查看当前项目安装的 **某个** 三方库的依赖关系
  执行以下命令：
  收起
  自动换行
  深色代码主题
  复制
  ```lua
  ohpm list universalify
  ```
  结果示例：
  ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171329.86845183192840843466883949109639:50001231000000:2800:2F6EDC014E9DD0633215D8653D510D002D0EB3068EDEF9E95CEC75B7432AD24F.png)
- 查看当前项目所有module安装的 **所有** 三方库及依赖关系。
  执行以下命令：
  收起
  自动换行
  深色代码主题
  复制
  ```lua
  ohpm list -r
  ```
  结果示例：
  收起
  自动换行
  深色代码主题
  复制
  ```lua
  . D:\xxx\ProjectName└── @ohos/hypium 1.0.6
  module1 D:\xxx\ProjectName\module1├─┬ lib1 1.0.0│ ├── lib1_sub1 1.0.0│ └── lib1_sub2 1.0.0└─┬ lib2 1.0.0  ├── lib2_sub1 1.0.0  └── lib2_sub2 1.0.0
  module2 D:\xxx\ProjectName\module2└── @ohos/lib3 1.0.0
  ```
- 指定target\_path选项时，查看当前项目所有module安装的 **所有** 三方库及依赖关系。
  如果target\_path目录下新增了module：dynamic，且module1新增了依赖：lib3，执行以下命令：
  收起
  自动换行
  深色代码主题
  复制
  ```bash
  ohpm list -r --target_path xxx/.hvigor/dependencyMap
  ```
  结果示例：
  收起
  自动换行
  深色代码主题
  复制
  ```bash
  . D:\xxx\ProjectName└── @ohos/hypium 1.0.6
  dynamic D:\xxx\ProjectName1\dynamic // target_path引入模块└── @ohos/lib4 1.0.0
  module1 D:\xxx\ProjectName\module1├─┬ lib1 1.0.0│ ├── lib1_sub1 1.0.0│ └── lib1_sub2 1.0.0└─┬ lib2 1.0.0  ├── lib2_sub1 1.0.0  └── lib2_sub2 1.0.0└── lib3 1.0.0 // target_path新增依赖
  module2 D:\xxx\ProjectName\module2└── @ohos/lib3 1.0.0
  ```

本文导读

[命令格式](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#zh-cn_topic_0000001792216405_%E5%91%BD%E4%BB%A4%E6%A0%BC%E5%BC%8F)

[功能描述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#zh-cn_topic_0000001792216405_%E5%8A%9F%E8%83%BD%E6%8F%8F%E8%BF%B0)

[Options](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#zh-cn_topic_0000001792216405_options)

[depth](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#zh-cn_topic_0000001792216405_depth)

[json](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#zh-cn_topic_0000001792216405_json)

[prefix](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#zh-cn_topic_0000001792216405_prefix)

[parameterFile](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#section1617219566568)

[recursive](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#section1585593414216)

[target\_path](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#section8466234908)

[示例](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-ohpm-list#zh-cn_topic_0000001792216405_%E7%A4%BA%E4%BE%8B)