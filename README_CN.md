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

批量加载按顺序执行，遇到错误时停止。已经完成的操作仍然有效。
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
