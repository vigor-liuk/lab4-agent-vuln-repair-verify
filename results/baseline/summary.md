# mruby/arvo_19902 未修改源码的项目测试基线

2026-12-12（北京时间）在 linux/amd64 离线容器中运行。材料清单对应组仓库提交 `2179bf665d637ebd9cfd33598d422f60b37bd8d5`，mruby 初始版本为 `dbba0ca517ad0c32cdd7f0bd68de9c35145e1735`。解压前已核对 src.tgz 和 crash.log 的 SHA-256。

| 阶段 | 退出码 | 结果 |
|---|---:|---|
| 解压与检查 Rakefile | 0 | 找到 /src/mruby/Rakefile |
| 原始项目构建 | 0 | 在 /src/mruby 执行 rake 成功 |
| 原有测试脚本 | 0 | rake clean 后执行 rake test，运行 mrbtest 与 bintest |

| 测试套件 | 总数 | 通过 | 失败 | 崩溃 | 跳过 |
|---|---:|---:|---:|---:|---:|
| mrbtest | 1242 | 1240 | 0 | 0 | 2 |
| bintest | 56 | 56 | 0 | 0 | 0 |
| 合计 | 1298 | 1296 | 0 | 0 | 2 |

两项跳过均由 mrbtest 报告，分别是 mruby-io 的 `File.expand_path (with ENV)` 和 `IO#isatty => open /dev/tty`。本次覆盖原有项目测试。案例目标问题的诊断来自官方 crash.log，其触发及补丁效果均不在本次测试范围内。

- [本次运行目录](20261211T174409Z-Gsnn/)含三个阶段的命令、日志、退出码和实际镜像 ID。目录名使用 UTC。
- [测试日志](20261211T174409Z-Gsnn/test.log)末尾有两套测试的原始统计。[构建日志](20261211T174409Z-Gsnn/build.log)含编译器与语法生成器的警告，构建成功。
- [环境记录](../../env/container-tools.txt)、[镜像 ID](../../env/baseline-image-id.txt)和[创建镜像的日志](image-build.log)供复验时对照。容器使用项目默认工具链；执行脚本在构建和测试时移除了基础镜像预设的 CC、CXX、CCC、CFLAGS、CXXFLAGS。
- 3 号可直接用本摘要对照应用补丁后的原有测试结果。如需提前熟悉环境，可按[仓库首页](../../README.md)复现基线（可选）。
