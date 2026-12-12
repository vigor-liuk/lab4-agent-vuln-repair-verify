# lab4-agent-vuln-repair-verify

## mruby/arvo_19902 普通项目基线

在 Linux 或 WSL Ubuntu 中进入本仓库根目录。需要 Bash、Git 和可运行 linux/amd64 容器的 Docker。先按[材料准备说明](env/member01-guide.md)第 3.1 节下载固定版本的 src.tgz 和 crash.log，放到同一目录。下例沿用手册的目录；其他成员可把最后一行的参数换成自己的数据目录。

```bash
bash env/build-image.sh
bash env/run-baseline.sh "$HOME/lab4-group03/materials/projects/mruby/arvo_19902"
```

第一条命令创建测试镜像并记录镜像及工具版本。第二条命令检查输入校验值，在一次性离线容器中从快照解压源码，在 /src/mruby 执行 rake，然后调用[案例的原有测试入口](env/test.sh)。测试脚本先运行 rake clean，再运行 rake test。每次执行产生独立的 UTC 时间目录，包含各阶段的实际命令、合并的标准输出与错误输出、退出码和实际使用的镜像 ID。

| 查什么 | 文件 |
|---|---|
| 框架、数据、源码版本和基础镜像 | [版本记录](env/versions.txt) |
| 校验源码快照和诊断 | [SHA-256 清单](env/materials.sha256) |
| 容器依赖与创建命令 | [Dockerfile](env/image/Dockerfile) 和[构建脚本](env/build-image.sh) |
| 基线执行命令 | [基线脚本](env/run-baseline.sh) |
| 本次构建与测试结果 | [基线摘要](results/baseline/summary.md) |

3 号复测时使用同一快照、镜像和测试入口，对照摘要中引用的结果目录。1 号基线用于记录应用补丁前的原有测试结果。案例诊断来自下载的 crash.log。
