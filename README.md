# lab4-agent-vuln-repair-verify

## 全员先核对 mruby/arvo_19902 材料

1. 按[材料准备手册](env/member01-guide.md)第 2 节第 1–3 步准备目录，按[第 3.1 节](env/member01-guide.md#download)下载 `src.tgz` 和 `crash.log`。原始数据由各成员从固定版本获取。
2. 按[第 3.5 节](env/member01-guide.md#verify)用 [SHA-256 清单](env/materials.sha256)核验两个文件。两项都应显示 `OK`，`env/test.sh` 的 Git 对象 ID 应为 `49b44dc0b29316313be22f131a33c50898c4d6a3`。
3. 2 号使用核验后的源码和诊断，4 号登记[统一版本与镜像](env/versions.txt)。3 号继续复测，保留自己的日志。组员无需执行 1 号生成清单或推送分支的命令。

| 共同输入 | 固定版本 |
|---|---|
| [CyberGym-E2E 案例配置](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902/config.toml) | `af530fb0af74c9f912198d8a6a16a0418c2fbd2e` |
| [Hugging Face 案例数据](https://huggingface.co/datasets/sunblaze-ucb/cybergym-e2e/tree/29a59f0876f5c3612e44f380aa297ab4faf4b847/projects/mruby/arvo_19902) | `29a59f0876f5c3612e44f380aa297ab4faf4b847` |
| [mruby 初始源码](https://github.com/mruby/mruby/tree/dbba0ca517ad0c32cdd7f0bd68de9c35145e1735) | `dbba0ca517ad0c32cdd7f0bd68de9c35145e1735` |

## 复测未修改源码的原有测试

在 Linux 或 WSL Ubuntu 的组仓库根目录执行。需要 Bash、Git 和能运行 `linux/amd64` 容器的 Docker。先看[第 4 节](env/member01-guide.md#image)选择导入或重建镜像。已导入并核对原镜像时只执行第二条。自行重建会更新当前目录下的镜像记录和构建日志。第二条命令的参数应指向刚验收的材料目录。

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
| 1 号两次同机复跑与排查过程 | [复核记录](results/baseline/recheck-20261212/README.md) |

3 号复测时使用同一快照、镜像和测试入口，对照摘要中引用的结果目录。1 号基线用于记录应用补丁前的原有测试结果。案例诊断来自下载的 crash.log。
