---
title: "代码检查工具（codelinter）-命令行工具"
source: "https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-command-line-codelinter"
author:
published:
created: 2025-11-01
description: "代码检查工具（codelinter） codelinter同时支持使用命令行执行代码检查与修复，可将codelinter工具集成到门禁或持续集成环境中。 codelinter命令行格式为： cod……欲了解更多信息欢迎访问华为HarmonyOS开发者官网"
tags:
  - "clippings"
---
codelinter同时支持使用命令行执行代码检查与修复，可将codelinter工具集成到门禁或持续集成环境中。

codelinter命令行格式为：

收起

自动换行

深色代码主题

复制

```
codelinter [options] [dir]
```

options：可选配置，请参考 [表1](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ide-command-line-codelinter#table25697717185) 。

dir：待检查的工程根目录；为可选参数，如不指定，默认为当前上下文目录。

| 指令 | 说明 |
| --- | --- |
| \--config/-c *<filepath>* | 指定执行codelinter检查的规则配置文件， *<filepath>* 指定执行检查的规则配置文件位置。 |
| \--fix | 设置codelinter检查同时执行QuickFix。 |
| \--format/-f | 设置检查结果的输出格式。目前支持default/json/xml/html四种格式；不指定时，默认是default格式（文本格式）。 |
| \--output/-o *<filepath>* | 指定检查结果保存位置，且命令行窗口不展示检查结果。 *<filepath>* 指定存放代码检查结果的文件路径，支持使用相对/绝对路径。不使用--output指令时，检查结果默认会显示在命令行窗口中。 |
| \--version/-v | 查看codelinter版本。 |
| \--product/-p *<productName>* | 指定当前生效的product。 <productName> 为生效的product名称。 |
| \--incremental/-i | 对Git工程中的增量文件（包含新增/修改/重命名的文件）执行Code Linter检查。 |
| \--help/-h | 查询codelinter命令行帮助。 |

1. 进行codelinter代码检查与修复。若您的工程存在多个product，请使用--product/-p指令，指定生效的product和执行检查的工程根目录。
   ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171324.72537208840365279661227167205821:50001231000000:2800:8DA8B5001D8DF379AC1738C35C8F10A1F4604E091768FC4FB5180483B7D40645.png)
    - 在工程根目录下使用命令行工具：
        1. 直接执行 **codelinter** 指令。此时根据默认codelinter检查规则，对该工程中的TS/ArkTS文件进行代码检查。默认的规则清单可在检查完成后，根据命令行提示，查看相应位置的code-linter.json5文件。
           收起
           自动换行
           深色代码主题
           复制
           ```cpp
           codelinter // 进行codelinter检查
           ```
           ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171324.43510103092429808790744273122822:50001231000000:2800:E614E4949C392280C1283D77A96AD2ABDDF4E44FEEF131A62682F8208B5B7DCE.png "点击放大")
        2. 执行如下命令，指定codelinter检查所使用的code-linter.json5规则配置文件，并进行代码检查。
           收起
           自动换行
           深色代码主题
           复制
           ```cpp
           codelinter -c filepath // 指定执行检查的规则配置文件位置
           ```
           ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171324.27725178200702440594340216877570:50001231000000:2800:89445F71DF6040458D4237B8FB7CB42FBD3A24D100917300B5466487A44032CF.png "点击放大")
        3. 执行如下命令，对指定工程将根据指定的规则配置文件执行codelinter检查，并对部分支持修复的告警信息进行自动修复。
           收起
           自动换行
           深色代码主题
           复制
           ```cpp
           codelinter -c filepath --fix // 对工程中的告警进行修复
           ```
           ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171324.64763739736337257429829170818498:50001231000000:2800:A3342D5BBFFA1EF59A7CC8B934FEA7CB9832A9DFDD114645B4BEF1E9264037F1.png)
    - 在非工程根目录下使用命令行工具：
        1. 执行如下命令，指定需要进行检查的工程目录或文件路径。此时根据默认codelinter检查规则，对该工程中的TS/ArkTS文件进行代码检查。默认的规则清单可在检查完成后，根据命令行提示，查看相应位置的code-linter.json5文件。
           收起
           自动换行
           深色代码主题
           复制
           ```cpp
           codelinter dir [filepath] [dir1] // 指定执行检查的工程目录或文件路径。支持同时配置多个文件/文件夹路径。 filepath为待检查的文件所在位置，dir、dir1指定待检查的工程目录
           ```
           ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171324.58818349034087999858448605479092:50001231000000:2800:79450F7C050FD283E9B4B08D5D8F0A2DE0811D1D677EBD99A1C86E22D9E99179.png "点击放大")
        2. 在指定的工程目录下，根据指定的codelinter规则配置文件进行代码检查。
           收起
           自动换行
           深色代码主题
           复制
           ```bash
           codelinter -c filepath dir // filepath为指定的规则配置文件所在位置，dir指定执行检查的工程根目录
           ```
        3. 执行如下命令，对指定工程重新执行codelinter检查，并对部分支持修复的告警进行自动修复。
           收起
           自动换行
           深色代码主题
           复制
           ```cpp
           codelinter -c filepath dir --fix // 对指定工程中的告警进行修复。支持配置同时多个工程路径
           ```
           ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171324.63367383035035803101872278830572:50001231000000:2800:5EBF53E827DC9AF88875DEC2D38D823D7E78762519D1FC554E6496DD2B352623.png "点击放大")
2. 如需指定检查结果输出格式（以json格式为例），执行如下指令。检查结果将在命令行窗口展示。
   收起
   自动换行
   深色代码主题
   复制
   ```bash
   codelinter [dir] -f json  //[dir]为待检查的工程根目录
   ```
   ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171325.23434369722005963065889120878936:50001231000000:2800:41108451F527E97F75142AE44E72E1F77047590C0E86C24C45A26643365C4111.png)
3. 执行如下指令，指定代码检查输出格式及结果保存位置。此时将不在命令行窗口中打印检查结果，可在指定的文件存放路径下查看。
   收起
   自动换行
   深色代码主题
   复制
   ```bash
   codelinter [dir] -f json -o filepath2     // [dir]为待检查的工程根目录，filepath2为指定存放代码检查结果的文件路径
   ```
   ![](https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyPub/011/111/111/0000000000011111111.20251031171325.42666372433005061099358600999961:50001231000000:2800:7680D796709E3FA402C80EF0CDCD2F8B105F437ECFA844AC02452D95433CA4BB.png)