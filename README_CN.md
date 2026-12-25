# AutoLibR

作者 SillyWolf117 · GPL-3

包缺失时显示“空”，尝试安装并加载。已安装的包直接加载，加载错误会保留。

## 从 GitHub 安装

```r
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
remotes::install_github("sillywolf117/AutoLibR", upgrade = "never")
```

## 安装和使用

下载源码压缩包，在弹出的文件选择框中选中它。

```r
install.packages(file.choose(), repos = NULL, type = "source")
AutoLibR::autolib(c("ggplot2", "ape"))
```

### 批量失败汇总与可选加速

`autolib()` 和 `fav.library()` 遇到单包失败会继续处理，最后统一警告，列出未安装和未加载的包及原因。自动化脚本请检查返回值。前者隐式返回成功的包名，后者可用 `fav.library(01, logical.return = TRUE)` 判断是否全部成功。

```r
options(AutoLibR.pak = TRUE)  # 默认关闭，未安装 pak 时使用 install.packages
requested <- c("ggplot2", "ape")
loaded <- autolib(requested)
setdiff(requested, loaded)    # 获取失败名单
```

开启后使用已安装的 pak 逐包处理缺包及其依赖，保留确认、软件源和重试设置。失败时保留安装器原始信息，并按可识别的原因提示排查网络、写权限、目录锁、磁盘空间、依赖、编译工具和 R 版本。只有配置的软件源与 Bioconductor 源码索引均成功查询且无匹配时，才提示检查拼写、大小写或 GitHub 来源。不会据此自动安装 GitHub 包。

想让当前会话中的 library 自动安装缺包，可以运行以下代码。

```r
library(AutoLibR)
options(AutoLibR.confirm = TRUE)
library(ggplot2)
base::library(stats) # 跳过自动安装
```

安装包可以执行代码，请核对包名，只使用可信的脚本和软件源。

## 设置

- AutoLibR.confirm 默认 FALSE。设为 TRUE 后，安装前询问，非交互环境拒绝安装。
- AutoLibR.retries 默认重试一次，可设为 0 到 3。
- AutoLibR.log 默认关闭。指定可写文件路径即可追加安装日志。
- AutoLibR.repos 默认沿用会话仓库，未选择 CRAN 镜像时使用 cloud.r-project.org。
- AutoLibR.bioc 默认开启。若已安装 BiocManager，常规仓库找不到包时会查询 Bioconductor。设为 FALSE 可关闭。

## 软件包收藏夹

```r
library(AutoLibR)
fav.set(01, c("ggplot2", "ape", "vegan"))
fav.library(01)
fav.add(01, "dplyr")
fav.remove(01, "ape")
fav.list()
fav.path(01)
# fav.delete(01)
```

每个收藏夹对应一个本地纯文本文件（每行一个包名，例如 `fav-01.txt`），
默认保存在 `tools::R_user_dir("AutoLibR", "config")` 返回的目录。
可通过 `options(AutoLibR.fav.dir = "path/to/favorites")` 更改目录。
保存收藏夹时创建文件，重启 R 后仍可使用。
收藏夹可以使用名称或正整数编号，`01` 与 `1` 在 R 中等价，也可以使用 `fav.library("01")`。
`fav.library()` 沿用原有安装策略与确认设置，支持 `quietly`、`lib.loc`、`logical.return` 等加载参数。
原有 `library()` 包装函数保持不变。需要 R 4.0.0 或以上版本，请仅使用可信的收藏夹和软件源。

## 保存和分享收藏夹

在分析结束时保存当前挂载的包。下例将收藏夹导出到工作目录。

```r
library(AutoLibR)
fav.save("生态学", exclude = "devtools")
fav.export("生态学", "ecology.txt")
```

在另一台电脑上，先导入并查看包名，再决定是否加载。

```r
library(AutoLibR)
fav.import(file.choose())
fav.list()[["生态学"]]
options(AutoLibR.confirm = TRUE)
fav.library("生态学")
```

`fav.save()` 排除基础包、AutoLibR 自身和仅载入命名空间的依赖。记录可用的直接包版本。名称最长 96 个 UTF-8 字节，纯数字按编号处理。`fav.path()` 可查看编码后的文件路径。上述三个新函数默认拒绝覆盖，可用 `overwrite = TRUE` 明确替换。导入时可用 `id = "新名称"` 另存，导入本身不会安装或加载包。

## 版本与隔离更新

新建或保存收藏夹时记录已安装的直接包版本。旧清单和未安装包没有版本约束。导出也带版本，导入后可运行下列命令。

```r
install.packages(c("pak", "callr"))
library(AutoLibR)
fav.versions("analysis")
fav.sysreqs("analysis")
fav.restore("analysis")  # request saved versions
# OR update with an optional project check
fav.update("analysis", test = function() isTRUE(1 + 1 == 2))
```

更新按当前软件源重新解析，可能降级。恢复要求版本可获取。两者均在独立库试装并用新 R 进程加载，sf 测试坐标转换，igraph 测试建图。可传入自包含、返回 TRUE 的实际分析测试。全部通过才切换，失败保留原清单。切换后请重启 R 再加载。旧库保留并占用磁盘。只锁定直接包，不锁定传递依赖、R 或操作系统。系统依赖报告取决于平台，系统软件需自行安装。
