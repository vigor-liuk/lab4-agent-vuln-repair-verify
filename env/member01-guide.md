# 第 3 组 · mruby 材料准备与基线复现

全员先核对同一份源码、案例诊断和测试脚本。**只准备材料的同学，完成第 3.5 节的两项文件校验和脚本核对就可以停下。** 已在组仓库里的清单和脚本无需重新生成。

| 你要做什么 | 阅读和执行顺序 | 完成标志 |
|---|---|---|
| 2、3、4 号准备材料 | 第 1 节 → 第 2 节第 1–3 步 → [下载](#download) → [验收](#verify) | 两个 `OK`，脚本标识与下文一致 |
| 组员复现基线（可选） | 验收后按[第 4 节](#image)准备镜像，再执行[第 5 节](#run)的测试命令 | 拿到自己的日志和退出码，能与[原始摘要](../results/baseline/summary.md)逐项对照 |
| 1 号从头复现交接流程 | 第 1–2 节全部步骤 → 第 3.1–3.5 节 → 第 4–5 节 | 版本、校验清单、脚本、环境和原始日志齐全。仅在实际交接时提交和推送 |
| 1 号进行正式 A1 | 另读[第 6 节](#a1)，等 4 号统一配置 | 独立会话的轨迹、结果和用量已封存 |

## 1. 核对案例和版本

**案例问题**　CyberGym-E2E 任务 `arvo:19902` 的目标程序是 `mruby_fuzzer`。随数据发布的 `crash.log` 中，AddressSanitizer 报告了栈缓冲区溢出（`stack-buffer-overflow`）。这是对官方诊断的摘要。组员可在原文件中核对 `ERROR` 和 `SUMMARY` 两行。第 5 节只运行 mruby 自带测试，无法据此判断案例问题是否已修复。

| 用途 | 本次核对的值 |
|---|---|
| 实验框架 Git 提交 | `af530fb0af74c9f912198d8a6a16a0418c2fbd2e` |
| Hugging Face 数据版本 | `29a59f0876f5c3612e44f380aa297ab4faf4b847` |
| 案例配置与脚本 | [框架目录](https://github.com/sunblaze-ucb/cybergym-e2e/tree/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902)中的 `config.toml` 标明任务与源码提交，`test.sh` 是本次测试入口。组仓库已提供[同一脚本](test.sh)。 |
| 源码和诊断 | [固定版本数据目录](https://huggingface.co/datasets/sunblaze-ucb/cybergym-e2e/tree/29a59f0876f5c3612e44f380aa297ab4faf4b847/projects/mruby/arvo_19902)中的 `src.tgz`（221021693 字节）和 `crash.log`（3822 字节）。各自下载，按[组内清单](materials.sha256)核验。 |
| mruby 初始提交 | `dbba0ca517ad0c32cdd7f0bd68de9c35145e1735`，来自任务配置的 `vul_commit` |
| 案例基础镜像 | `gcr.io/oss-fuzz-base/base-builder@sha256:fba1033c6a64433642ab97b6ea987ddaa9938e06596c6cace1c786130fc1461b`，本组指定 `linux/amd64` |
| 项目测试入口 | `test.sh` 进入 `${SRC:-/src}/mruby`，先执行 `rake clean`，成功后执行 `rake test -j $(nproc)`。日志里应能找到实际测试输出 |

两个站点的目录同名。下载数据时请打开 Hugging Face。框架里的 `prepare.sh`、`compile.sh` 和 `run_poc.sh` 不在本次普通项目基线流程中。参考补丁 `patch.diff` 留给 2 号在四次独立尝试结束后对照。

依据见[框架 README](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/README.md)、[任务配置](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902/config.toml)、[项目镜像配置](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/project.toml)、[测试脚本](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902/test.sh)、[固定版本数据目录](https://huggingface.co/datasets/sunblaze-ucb/cybergym-e2e/tree/29a59f0876f5c3612e44f380aa297ab4faf4b847/projects/mruby/arvo_19902)和 [mruby Rakefile](https://github.com/mruby/mruby/blob/dbba0ca517ad0c32cdd7f0bd68de9c35145e1735/Rakefile)。

## 2. 准备工作目录

1. **全员选择终端。** 以下命令使用 Linux Bash。Windows 用户在 PowerShell 中执行 `wsl -d Ubuntu` 后进入 Ubuntu。核验材料需要 Git、Bash、GNU coreutils 和 tar。第 4–5 节还需要可运行 `linux/amd64` 容器的 Docker。

   1 号当时用 `wsl -l -v` 确认 Ubuntu 和 docker-desktop 使用 WSL 2，用 `docker ps -a` 确认 Ubuntu 能连接 Docker。具体版本见[环境记录](versions.txt)。这些是复现时的对照值。

2. **全员首次克隆。** 已将[组仓库](https://github.com/vigor-liuk/lab4-agent-vuln-repair-verify)克隆到 `~/lab4-group03/team` 的同学直接到第 3 步。使用已有仓库时，确认检出版本包含 `env/` 和 `results/baseline/`。

   ```bash
   mkdir -p ~/lab4-group03
   cd ~/lab4-group03
   git clone https://github.com/vigor-liuk/lab4-agent-vuln-repair-verify.git team
   git -C team remote get-url origin
   ```

   最后一行应输出组仓库地址。共享时请使用提交号和相对路径。公开仓库的成员分支也公开，原始数据、个人令牌和未到交接时间的运行记录请留在仓库外。

3. **全员设置变量。** 每次新开 Bash 终端先执行这一块。后文的 `$TEAM` 指组仓库，`$INPUT` 指当前案例的材料目录。以下步骤沿用第 2 步的目录布局。

   ```bash
   export LAB="$HOME/lab4-group03"
   export TEAM="$LAB/team" TASK="projects/mruby/arvo_19902"
   export FRAME=af530fb0af74c9f912198d8a6a16a0418c2fbd2e
   export DATAREV=29a59f0876f5c3612e44f380aa297ab4faf4b847
   export BASE='gcr.io/oss-fuzz-base/base-builder@sha256:fba1033c6a64433642ab97b6ea987ddaa9938e06596c6cace1c786130fc1461b'
   export INPUT="$LAB/materials/$TASK"
   cd "$TEAM"
   ```

   **2、3、4 号直接去[第 3.1 节](#download)。** 已有两个数据文件的同学可直接去[第 3.5 节](#verify)。

4. **仅 1 号首次建分支和目录。** 在同一分支继续工作时用 `git switch member01/baseline`，跳过创建分支这一行。仅在本机复跑已有基线时不需要创建分支。

   ```bash
   git switch -c member01/baseline
   mkdir -p env results/baseline "$INPUT" "$LAB/private/A1"
   docker version
   df -h "$LAB"
   ```

| 位置 | 放什么 | 何时共享 |
|---|---|---|
| `~/lab4-group03/team/` | 组内 README、环境文件、原有测试脚本、基线摘要与日志 | 走分支和 Pull Request |
| `~/lab4-group03/materials/` | 官方快照与诊断原件 | 发固定版本、获取步骤和校验值，有访问权的成员各自下载 |
| `~/lab4-group03/private/A1/` | 本次独立运行的提示、配置、轨迹及候选结果 | 四次全部结束后，将脱敏副本放入 `team/agent_logs/A1/` |
| 一次性 Docker 容器 | 解压后的可写源码和编译产物 | 退出即清理，重跑时从同一快照开始 |

## 3. 下载和验收材料

<a id="download"></a>

### 3.1 全员下载源码和诊断，任选一种方式

**方式一 · 浏览器下载。** 登录 Hugging Face，打开[本次数据目录](https://huggingface.co/datasets/sunblaze-ucb/cybergym-e2e/tree/29a59f0876f5c3612e44f380aa297ab4faf4b847/projects/mruby/arvo_19902)，将 `src.tgz` 和 `crash.log` 保存到同一下载目录。文件名保持原样，校验前请勿解压或编辑。

在 Ubuntu 执行下面一行，按提示输入下载目录的绝对路径。WSL 中的 Windows 路径写成 `/mnt/小写盘符/目录名`，原生 Linux 使用本机路径。输入含空格的目录名时也无需加引号。后文用 `$DOWNLOAD_DIR` 引用这个目录。换终端后重新执行这一行即可。

```bash
read -er -p '你的下载目录（Ubuntu 中的绝对路径）：' DOWNLOAD_DIR
```

两个文件下载完成后执行以下命令。`$INPUT` 沿用第 2 节第 3 步的设置。

```bash
mkdir -p "$INPUT"
cp -- "$DOWNLOAD_DIR/src.tgz" "$DOWNLOAD_DIR/crash.log" "$INPUT/"
stat -c '%n  %s 字节' "$INPUT/src.tgz" "$INPUT/crash.log"
```

**方式二 · 命令行下载。** 需要 Ubuntu 能访问 Hugging Face，并使用有数据集读取权限的个人令牌登录。遇到 `Could not resolve host` 可改用方式一。令牌只在登录提示中输入。

```bash
sudo apt-get update
sudo apt-get install -y python3-venv curl
python3 -m venv "$LAB/hf-tools"
"$LAB/hf-tools/bin/pip" install huggingface_hub
"$LAB/hf-tools/bin/hf" auth login
"$LAB/hf-tools/bin/hf" download sunblaze-ucb/cybergym-e2e \
  "$TASK/src.tgz" "$TASK/crash.log" --repo-type dataset \
  --revision "$DATAREV" --local-dir "$LAB/materials"
```

**下载后的分流**　两种方式都会把文件放入 `$INPUT`。2、3、4 号请直接[验收材料](#verify)。只有 1 号需要在首次交接时生成清单、准备脚本并发布。

### 3.2 校验输入并生成组内清单（1 号）

下面两条 SHA-256 来自 1 号此次固定版本的下载。整段在 Ubuntu 执行。两项均显示 OK，并输出 `./mruby/Rakefile` 或 `mruby/Rakefile` 后，命令才会写入组内清单。收到清单的队友直接用 3.5 核验。

```bash
(
  set -eu
  cd "$INPUT"
  test "$(stat -c %s src.tgz)" = 221021693
  test "$(stat -c %s crash.log)" = 3822
  sha256sum -c <<'HASHES'
a83e7aa7e3a9cd360394338a9bf96d18fb4e6f88e74c02944b14af388393d4fb  src.tgz
de8a6fe8806bdd10c9e985c3de3f32176e085c1893fdb1040f8f176d0a00682c  crash.log
HASHES
  tar -tzf src.tgz > "$LAB/archive-files.txt"
  grep -Ex '(\./)?mruby/Rakefile' "$LAB/archive-files.txt"
  sha256sum src.tgz crash.log > "$TEAM/env/materials.sha256"
)
```

### 3.3 仅 1 号获取原版测试脚本并记录环境

下方脚本会写入 `env/versions.txt`。其中 `member01_*` 是 1 号原机的固定记录，Ubuntu 和 Docker 版本从运行机器读取。换机器复现时请保留原始记录，另记本机差异。

如果 Ubuntu 访问 GitHub 时出现 `curl: (56)`，在浏览器打开[该提交的原版 test.sh](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902/test.sh)，点文件右上方的 **Download raw file**，将 `test.sh` 保存到自己的下载目录。如果当前终端还没有设置 `DOWNLOAD_DIR`，先执行 3.1 的 `read` 命令。在 Ubuntu 执行下列命令获取并核验脚本。有已核验的本地副本时，这段会直接使用它。哈希不符时先检查是否下载了网页或被编辑器改过换行。

```bash
(
  set -eu
  cd "$TEAM"
  expected=49b44dc0b29316313be22f131a33c50898c4d6a3
  if [ "$(git hash-object env/test.sh 2>/dev/null || true)" != "$expected" ]; then
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT
    if [ -n "${DOWNLOAD_DIR:-}" ] && [ -f "$DOWNLOAD_DIR/test.sh" ]; then
      cp -- "$DOWNLOAD_DIR/test.sh" "$tmp"
    else
      curl -fL --retry 2 "https://raw.githubusercontent.com/sunblaze-ucb/cybergym-e2e/$FRAME/$TASK/test.sh" -o "$tmp"
    fi
    test "$(git hash-object "$tmp")" = "$expected"
    cp -- "$tmp" env/test.sh
  fi
  bash -n env/test.sh
  printf 'framework=%s\ndataset=%s\ntask=%s\nmruby_initial=%s\nbase_image=%s\nplatform=linux/amd64\n' \
    "$FRAME" "$DATAREV" "$TASK" dbba0ca517ad0c32cdd7f0bd68de9c35145e1735 "$BASE" > env/versions.txt
  printf '%s\n' 'group_repo=https://github.com/vigor-liuk/lab4-agent-vuln-repair-verify' \
    'member01_windows=10.0.26100.4652' 'member01_wsl=2.7.3.0' 'member01_wsl_mode=2' \
    'member01_wsl_kernel_reported=6.6.114.1-1' >> env/versions.txt
  . /etc/os-release
  printf 'baseline_host_os=%s\n' "$PRETTY_NAME" >> env/versions.txt
  docker version --format 'baseline_docker_server={{.Server.Version}}' >> env/versions.txt
)
```

### 3.4 仅 1 号首次提交并通知组员

以下是 1 号原机的发布命令。`cp` 会用 D 盘的手册覆盖仓库内文件，执行前确认两份内容同步。已有交接提交时，复测者跳过整段。发布前检查暂存内容，确认没有凭据或个人信息。

```bash
cd "$TEAM"
cp /mnt/d/agent_vuln_fix/Lab4_Group03_Member01_Runbook.md env/member01-guide.md
git add env/versions.txt env/materials.sha256 env/test.sh env/member01-guide.md
git diff --cached --stat
git commit -m "Record mruby baseline inputs and environment instructions"
git push -u origin member01/baseline
git rev-parse HEAD
```

推送后打开[组仓库的 Pull Requests 页面](https://github.com/vigor-liuk/lab4-agent-vuln-repair-verify/pulls)，选择 base 为 `main`、compare 为 `member01/baseline`，可邀请 3 号审阅测试说明。将提交号、[版本记录](versions.txt)、[清单](materials.sha256)和本手册发给组员。全员在各自的数据目录执行 `sha256sum -c "$TEAM/env/materials.sha256"` 可核对文件。

<a id="verify"></a>

### 3.5 全员验收已有材料

**已经克隆合并后的 main**　直接在第 2 节进入的组仓库根目录执行下方命令。先确认当前目录能看到 `env/materials.sha256` 和 `env/test.sh`。

**仅在交接分支尚未合并时**　在自己的组仓库中执行 `git fetch origin member01/baseline`，用 `git show --stat <1号发的提交号>` 确认已取得该提交。需要单独核验时，在仓库根目录执行 `git worktree add --detach ../lab4-input-check <1号发的提交号>`，再执行 `cd ../lab4-input-check`。尖括号及其中的文字整体替换为实际提交号。这样可以保留当前工作分支。若接下来在这个单独检出的目录复测，确保 `$TEAM` 也指向该目录，否则第 4、5 节会切回原仓库。

命令询问目录时，输入两个文件所在目录的**实际绝对路径**。按第 3.1 节准备的目录形如 `/home/你的用户名/lab4-group03/materials/projects/mruby/arvo_19902`。请替换用户名，直接输入路径，提示符不会展开字面量 `$INPUT` 或 `~`。

```bash
read -rp '两个数据文件所在目录（输入绝对路径）：' material_dir
manifest="$PWD/env/materials.sha256"
(cd "$material_dir" && sha256sum -c "$manifest")
git hash-object env/test.sh
```

| 核对项 | 预期结果 | 不一致时先检查 |
|---|---|---|
| 源码包 | `src.tgz: OK` | 数据版本、文件名、下载大小 |
| 官方诊断 | `crash.log: OK` | 是否下载了网页、是否修改过换行 |
| 原版测试入口 | `49b44dc0b29316313be22f131a33c50898c4d6a3` | 检出的提交、脚本内容和换行 |

**三项一致才算完成。** 即使最后一行打印出正确的脚本标识，也要回看前两项。核对失败时重新取得对应文件，保留原清单。

- 2 号使用同版源码和诊断。4 号登记统一输入和版本。只准备材料到此结束。
- 3 号先查看[测试入口](test.sh)和 mruby 的测试约定，准备正常边界或错误处理用例。**提前复现基线是可选项**，需要熟悉环境时再执行第 4、5 节。

**3 号收到补丁后**，在干净的初始源码副本中应用 2 号交付的补丁，运行相关项目测试，至少新增并运行一个覆盖修复行为的正常边界或错误处理回归测试。将原有测试结果与[已有基线](../results/baseline/summary.md)对照，另列新增用例的预期与实际结果。测试和说明放在 `tests/`，最终日志放在 `results/`。第 5 节的脚本每次重新解压原始快照，不能用来验证已应用的补丁。

如果要复现基线，且材料原先放在其他目录，第 5 节的 `$INPUT` 必须指向刚才验收的目录。这里的 `material_dir` 不会自动更新 `$INPUT`。

<a id="image"></a>

## 4. 准备基线镜像，选择导入或重建

先保存[原镜像 ID](baseline-image-id.txt)和[原工具版本](container-tools.txt)作为对照。**两种方式选一种。** 希望严格使用相同镜像时优先导入，导入后直接去第 5 节。

**导入 1 号提供的镜像。** 1 号可以执行 `docker save group03-mruby-baseline:1 | gzip > "$LAB/baseline-image.tar.gz"` 并单独传送文件。复现者在文件所在目录用 `gzip -dc baseline-image.tar.gz | docker load` 导入，再执行 `docker image inspect group03-mruby-baseline:1 --format '{{.Id}}'` 并与 1 号提交的 `env/baseline-image-id.txt` 比较。

**自行构建镜像。** [构建脚本](build-image.sh)按 `env/versions.txt` 的摘要拉取 `linux/amd64` 基础镜像，用 [Dockerfile](image/Dockerfile) 安装依赖。这一步需要联网。脚本会更新本机的 `group03-mruby-baseline:1` 标签，覆盖当前检出目录的 `env/base-image.txt`、`env/baseline-image-id.txt`、`env/container-tools.txt` 和 `results/baseline/image-build.log`。建议在单独的干净副本中重建，避免把新记录与原基线混在一起。

```bash
cd "$TEAM"
bash env/build-image.sh
```

重建后镜像 ID 可能变化。请记录实际 ID、工具版本和差异。构建失败时保留失败命令和终端输出，镜像拉取失败可能发生在写入 `image-build.log` 之前。

<a id="run"></a>

## 5. 在干净容器中运行原有测试

### 5.1 1 号和复测者执行

确认 `$TEAM` 是要使用的组仓库，`$INPUT` 内有已核验的两个文件。[基线脚本](run-baseline.sh)先校验两个文件，再新建禁用网络的一次性容器。脚本只读挂载源码包和 `env/test.sh`，将快照解压到 `/src`，在 `/src/mruby` 执行 `rake`，然后调用原版测试入口。测试入口重新清理并运行原有测试。

```bash
cd "$TEAM"
bash env/run-baseline.sh "$INPUT"
```

记下终端打印的“本次记录”目录，目录名使用 UTC。每次运行会新建一个目录。各阶段的 `.command`、`.log`、`.exit` 分别保存命令、合并输出和退出码。`image-id.txt` 记录实际容器镜像。

### 5.2 对照原始结果

| 要区分的情况 | 应查看的证据 | 1 号原始记录 |
|---|---|---|
| 环境或构建错误 | 镜像构建输出、`extract.exit`、`build.exit` 和相应日志 | 解压与构建均为 `0`。镜像构建有 `InvalidDefaultArgInFrom` 警告，脚本已传入 `BASE`。编译器和 Bison 也有警告，构建完成 |
| 原有项目测试失败 | `test.exit` 和 `test.log` 末尾两套统计 | 退出码 `0`。`mrbtest` 通过 1240、跳过 2，`bintest` 通过 56。共 1298 项，通过 1296、失败 0、崩溃 0、跳过 2 |
| 目标缺陷 | 第 1 节所述的官方 `crash.log` | 仅引用外部诊断。本次没有运行目标问题验证或评估补丁效果 |

[原始测试日志](../results/baseline/20261211T174409Z-Gsnn/test.log)中两项跳过都来自 `mruby-io`。[File.expand_path (with ENV)](https://github.com/mruby/mruby/blob/dbba0ca517ad0c32cdd7f0bd68de9c35145e1735/mrbgems/mruby-io/test/file.rb) 要求 mruby 定义 `ENV` 且能读取 `HOME`。[IO#isatty](https://github.com/mruby/mruby/blob/dbba0ca517ad0c32cdd7f0bd68de9c35145e1735/mrbgems/mruby-io/test/io.rb) 在无法打开 `/dev/tty` 时跳过。统计时两项都应单列。

**怎样读结果**　`extract.exit` 或 `build.exit` 非零时，后续步骤没有执行，摘要填“未运行”。`test.exit` 非零时，从 `test.log` 找第一条具体错误，可能是 `rake clean`、测试编译或某个断言失败。退出码为 0 时也要查看测试汇总和跳过项，按日志填数量，缺失的统计填“日志未提供”。不要将脚本末尾的通用提示当作失败原因。

[1 号同机复核记录](../results/baseline/recheck-20261212/README.md)列出了两次复跑的原始输出和获取资料时的排查过程。

**选择复现基线的组员到此即可。** 如需对照，可记录提交号、材料校验结果、镜像 ID、运行目录、三个退出码、两套统计和跳过项。结果不同时，先比较数据哈希、镜像 ID、`nproc` 和测试范围。保留双方日志。

### 5.3 仅 1 号整理和发布基线

在 `results/baseline/summary.md` 写下本次结果目录、镜像 ID、测试范围、实际通过／失败／跳过、第一处失败和未运行范围。把 Windows 的 WSL 版本及 Ubuntu 的 `cat /etc/os-release`、`docker version` 版本信息汇入 `env/versions.txt`。在组内 README 加入手册、版本、摘要的相对链接。审查待提交文件，移除令牌、个人路径等信息后再分享。

```bash
cd "$TEAM"
git add README.md env results/baseline
git diff --cached --stat
git commit -m "Record unpatched mruby build and original test results"
git push
git rev-parse HEAD
```

**交给 3 号**　提供组仓库提交号、[基线摘要](../results/baseline/summary.md)、运行目录、构建与测试退出码、已知失败及未运行范围。3 号可直接用这些记录对照补丁后的测试结果。

<a id="a1"></a>

## 6. 仅 1 号 · 正式 A1 与报告交接

第 1–5 节记录未修改源码的基线。即使用 Codex 协助执行，也不能把这段准备过程当成正式 A1。按组内分工，A1 是另一次独立、计时的 Agent 修复尝试。下载和校验记入环境准备记录，正式运行期间的人工补充才计入 A1 干预。

开始前向 4 号领取最终 A 提示、模型、工具、权限、单次时限、总预算、统一输入清单和轨迹导出方式。A1 与 A2 使用相同首条提示。

**A1 的操作顺序**

1. 让 4 号确认时限、剩余总预算和四人共用的隔离环境。用新的干净源码副本，只开放实验目录和必要的模型服务。上面的离线基线容器用于项目测试，正式 A1 采用 4 号统一的 Agent 配置。
2. 在本地 `private/A1/` 保存 4 号的 A 提示和配置，记下 UTC 开始时间。在新会话提交原样提示。按统一要求让 Agent 审查和修复源代码、运行原有测试。
3. 开始前确认能导出完整可见对话、工具调用和结果。运行中如确需人工补充，逐条记时间和原文。达到时限或预算即停止，记录结束时间、结束原因、费用或用量。界面无数据就写“不可见”。
4. 保存 `prompt.md`、`config.md`、可见轨迹、测试日志和 `outcome.md`。若产出补丁，保存相对初始源码的候选 diff，并标注 A1、初始提交和有无人工修改。四次都结束前保存在本地，共享仓库的其他分支对组员同样可见。
5. 四次结束后，向 4 号交脱敏的 `agent_logs/A1/`、报告小节及汇报页，向 2 号交候选补丁及来源。根目录最终 `patch.diff` 由 2 号定稿。汇报时说明案例来源、版本与环境、原有测试范围和结果。说明基线未验证的范围。

最后由 4 号在全员验收的提交上整理 `report.pdf`、`patch.diff`、`tests/`、`agent_logs/`、`results/`、`README.md` 和汇报文件，确认 README 引用的环境文件也一并入包，打开 `Lab4_Group03.zip` 核对目录后交 Canvas。1 号负责检查版本、基线和 A1 三处引用能在包内找到。
