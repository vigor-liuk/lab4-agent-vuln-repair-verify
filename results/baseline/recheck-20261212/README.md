# mruby/arvo_19902 · 1 号基线复核记录

2026-12-12 在原机的 WSL 2 Ubuntu 和 Docker Desktop 上复查[组仓库提交 ae088a7](https://github.com/vigor-liuk/lab4-agent-vuln-repair-verify/tree/ae088a73fc8e2b71fa97b905dd312584b0e10edf)。两次复跑均在新建的禁网容器中从同一快照开始。这里记录的是同机复现，3 号异机复测和 A1 独立运行另行记录。

## 三份日志的对照

| 运行及原始输出 | 解压 / 构建 / 测试退出码 | mrbtest 通过 / 跳过 | bintest 通过 / 跳过 | 失败 / 崩溃 |
|---|---|---|---|---|
| [原始基线](../20261211T174409Z-Gsnn/test.log) | 0 / 0 / 0 | 1240 / 2 | 56 / 0 | 0 / 0 |
| [复跑一，原镜像](20261212T143027Z-VPwg/test.log) | 0 / 0 / 0 | 1240 / 2 | 56 / 0 | 0 / 0 |
| [复跑二，重建镜像](20261212T143140Z-eSo5/test.log) | 0 / 0 / 0 | 1240 / 2 | 56 / 0 | 0 / 0 |

每次共 1298 项，1296 项通过，2 项跳过。三次构建日志逐字节相同，三份测试日志只有两行耗时不同。日志中的进度字符也与统计一致，mrbtest 有 1240 个点和 2 个问号，bintest 有 56 个点。两项跳过均为 mruby-io 的环境条件，见[手册第 5.2 节](../../../env/member01-guide.md#run)。

**目标缺陷单独记录。** 数据集随附的 crash.log 报告 AddressSanitizer 检出的栈缓冲区溢出。两次复跑只执行项目原有测试，未验证该缺陷能否触发或补丁是否有效。汇报时请把官方诊断标为外部证据。

## 输入核查

- [案例配置](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902/config.toml)的 vul_commit 与[版本记录](../../../env/versions.txt)一致。比较 src.tgz 的 mruby/ 子目录与 [mruby 指定提交](https://github.com/mruby/mruby/tree/dbba0ca517ad0c32cdd7f0bd68de9c35145e1735)源码归档，去掉外层目录后 404 个文件路径和内容全部相同。未比较文件时间和权限。
- 两次运行前 src.tgz 与 crash.log 均通过 [SHA-256 清单](../../../env/materials.sha256)校验。另查[固定版本目录元数据](https://huggingface.co/api/datasets/sunblaze-ucb/cybergym-e2e/tree/29a59f0876f5c3612e44f380aa297ab4faf4b847/projects/mruby/arvo_19902)，本地诊断文件的 Git 对象 ID 为 `82b0d1e0835cc43ffd0d07936c642bfeb92f3992`。以本地源码包的 SHA-256 和大小构造的标准 Git LFS 指针对象 ID 为 `1cfa2eccf616c8783fd9be5a245409d992c943d6`。两者均与目录元数据一致。
- `git hash-object env/test.sh` 得到 `49b44dc0b29316313be22f131a33c50898c4d6a3`，与[框架的原版 test.sh](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902/test.sh)一致。

## 运行环境和命令

宿主为 Ubuntu 26.04 LTS、Docker Server 29.4.3。容器为 Ubuntu 20.04.6 LTS、linux/amd64，GCC 9.4.0、Ruby 2.7.0p0、Rake 13.0.1、Bison 3.5.1。[复建工具记录](container-tools.txt)与[原工具记录](../../../env/container-tools.txt)一致。各次目录的 .command、.exit、.log 保存容器内命令、退出码和原始输出。解压成功时 extract.log 为空。

1. 复跑一从 main 提交导出干净副本，直接使用[原镜像 ID](20261212T143027Z-VPwg/image-id.txt)。执行 `bash env/run-baseline.sh "$HOME/lab4-group03/materials/projects/mruby/arvo_19902"`。
2. 复跑二在临时副本中仅将两个包装脚本的镜像标签从 `group03-mruby-baseline:1` 改为 `group03-mruby-baseline:recheck-2wen0q`，防止改写原标签。执行 `timeout 150 bash env/build-image.sh > build-image-full.log 2>&1`，再执行与复跑一相同的基线命令。保留[构建输出](image-rebuild.log)与[新镜像 ID](20261212T143140Z-eSo5/image-id.txt)。仓库脚本、Dockerfile 和测试入口均未修改。
3. [原镜像构建日志](../image-build.log)与复建输出中，平台镜像的 manifest 和 config 摘要一致。构建证明及顶层镜像 ID 不同。Docker 复用了依赖安装层缓存，这次未验证从空缓存重新下载全部软件包。

## 排查记录与证据边界

- 本次复核时，WSL 访问上述 Hugging Face 目录 API 返回 `curl: (6) Could not resolve host: huggingface.co`。改用 Windows PowerShell 的 `Invoke-RestMethod` 读取同一目录成功。基线输入取自本机已经下载的固定版本文件。
- 请求 GitHub 的 mruby 提交文件树 API 时收到 `403 (rate limit exceeded)`。改用该提交的 [GitHub 源码归档](https://codeload.github.com/mruby/mruby/tar.gz/dbba0ca517ad0c32cdd7f0bd68de9c35145e1735)完成比对。
- 镜像构建提示 `InvalidDefaultArgInFrom`，构建脚本实际传入了固定的 BASE。GCC 和 Bison 有警告，构建退出码为 0。原始交接材料给出了下载异常的处理办法，未见首次下载失败的完整终端日志。本节只记录本次实际观察，不追补历史报错。
