# 实验四 · 第 3 组 · 1 号操作手册

你的第一个里程碑是让 3 号能在另一台机器上，对同一份 mruby 源码运行同一组原有测试。组员在 [vigor-liuk/lab4-agent-vuln-repair-verify](https://github.com/vigor-liuk/lab4-agent-vuln-repair-verify) 协作，最后由 4 号制作 `Lab4_Group03.zip` 交 Canvas。平时在群里发提交号和文件路径。221 MB 的原始源码包由每个人从同一数据版本获取，用 SHA-256 对齐。

## 1. 明确这次用哪几份材料

| 用途 | 本次核对的值 |
|---|---|
| 实验框架 Git 提交 | `af530fb0af74c9f912198d8a6a16a0418c2fbd2e` |
| Hugging Face 数据版本 | `29a59f0876f5c3612e44f380aa297ab4faf4b847` |
| GitHub 上的案例目录 | 你看到的六个文件在这里：[打开 GitHub 目录](https://github.com/sunblaze-ucb/cybergym-e2e/tree/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902)。`config.toml` 记录任务和源码版本，`prepare.sh` 准备依赖，`compile.sh` 执行案例构建，`test.sh` 运行项目原有测试，`run_poc.sh` 是案例验证脚本，`patch.diff` 是参考补丁。 |
| Hugging Face 上的案例目录 | 另一个网站使用了相同的文件夹名：[打开 Hugging Face 数据目录](https://huggingface.co/datasets/sunblaze-ucb/cybergym-e2e/tree/29a59f0876f5c3612e44f380aa297ab4faf4b847/projects/mruby/arvo_19902)。1 号需要其中的 `src.tgz`（该版本的源码压缩包，221021693 字节）和 `crash.log`（官方已有的错误日志，3822 字节）。字节数表示文件大小，第 3 节的命令会自动核对。 |
| mruby 初始提交 | `dbba0ca517ad0c32cdd7f0bd68de9c35145e1735`，来自任务配置的 `vul_commit` |
| 案例基础镜像 | `gcr.io/oss-fuzz-base/base-builder@sha256:fba1033c6a64433642ab97b6ea987ddaa9938e06596c6cace1c786130fc1461b`，本组指定 `linux/amd64` |
| 项目测试入口 | `test.sh` 进入 `${SRC:-/src}/mruby`，先执行 `rake clean`，成功后执行 `rake test -j $(nproc)`。日志里应能找到实际测试输出 |

GitHub 案例目录提供配置和脚本，Hugging Face 提供任务数据。本组第一次交接只取源码、官方诊断和原有测试入口。公开目录中还有参考补丁，四次独立尝试结束后再由 2 号对照。下面用 mruby 自带的默认 Rake 任务构建普通项目，再调用案例原版 `test.sh`。这个范围满足 1 号的项目基线，报告中应把官方诊断标为外部证据。原有测试的通过数不能证明目标问题已经修好。

依据见[框架 README](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/README.md)、[任务配置](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902/config.toml)、[项目镜像配置](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/project.toml)、[测试脚本](https://github.com/sunblaze-ucb/cybergym-e2e/blob/af530fb0af74c9f912198d8a6a16a0418c2fbd2e/projects/mruby/arvo_19902/test.sh)、[固定版本数据目录](https://huggingface.co/datasets/sunblaze-ucb/cybergym-e2e/tree/29a59f0876f5c3612e44f380aa297ab4faf4b847/projects/mruby/arvo_19902)和 [mruby Rakefile](https://github.com/mruby/mruby/blob/dbba0ca517ad0c32cdd7f0bd68de9c35145e1735/Rakefile)。

## 2. 从当前 Ubuntu 终端克隆已有的组仓库

1. **你已完成环境检查。** Windows 版本为 `10.0.26100.4652`，WSL 为 `2.7.3.0`，内核为 `6.6.114.1-1`。`wsl -l -v` 显示 Ubuntu 和 docker-desktop 都在 WSL 2 中运行。Ubuntu 为 26.04 LTS，Docker Server 为 29.4.3。`docker ps -a` 成功显示表头，说明 Ubuntu 已连上 Docker，当时容器列表为空。当前可以继续；若后续下载超时，再根据失败的命令排查 localhost 代理提示。

   当前提示符以 `/mnt/c/Users/Lenovo$` 结尾，说明你已经进入 Ubuntu。**现在直接执行第 2 步**，只复制命令本身。以后从新的 Windows PowerShell 窗口回来时，执行 `wsl -d Ubuntu` 即可。

2. **在当前 Ubuntu 终端克隆组仓库。** 仓库已经有 `main` 分支和 `README.md`。下面将它克隆到 Ubuntu 主目录下的 `~/lab4-group03/team`。这一步只需做一次。

   ```bash
   mkdir -p ~/lab4-group03
   cd ~/lab4-group03
   git clone https://github.com/vigor-liuk/lab4-agent-vuln-repair-verify.git team
   git -C team remote get-url origin
   ```

   最后一行应输出刚才克隆的 GitHub 地址。若重新打开终端时已经克隆成功，直接执行第 3 步。仓库页面目前显示 **Public**，推送到成员分支的文件也会公开。若按组内私有协作方案，在首次推送实验材料前，由仓库所有者在 Settings → General → Danger Zone → Change repository visibility 将其设为 Private，并在 Settings → Collaborators 邀请组员。本地克隆地址保持通用。

3. 下列变量供后续命令共用。**每次新开 Ubuntu 终端先重跑这一块**。目录都位于 WSL 的 Linux 文件系统。现有两份分工文档继续放在 Windows 的 `D:\agent_vuln_fix`。

   ```bash
   export LAB="$HOME/lab4-group03"
   export TEAM="$LAB/team" TASK="projects/mruby/arvo_19902"
   export FRAME=af530fb0af74c9f912198d8a6a16a0418c2fbd2e
   export DATAREV=29a59f0876f5c3612e44f380aa297ab4faf4b847
   export BASE='gcr.io/oss-fuzz-base/base-builder@sha256:fba1033c6a64433642ab97b6ea987ddaa9938e06596c6cace1c786130fc1461b'
   export INPUT="$LAB/materials/$TASK"
   cd "$TEAM"
   ```

4. 第一次执行以下命令。在同一分支继续工作时用 `git switch member01/baseline`。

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

## 3. 获取同一份源码，完成第一次交接

### 3.1 获取源码和诊断（两种方式选一种）

**1 号这台电脑已完成下载和校验，可直接到 3.4。** 使用浏览器下载的成员，登录 Hugging Face，打开第 1 节的固定版本数据目录，将 `src.tgz` 和 `crash.log` 保存到自己的下载目录。

在 Ubuntu 执行下面一行，按提示输入下载目录的绝对路径。WSL 中的 Windows 路径写成 `/mnt/小写盘符/目录名`，原生 Linux 使用本机路径。输入含空格的目录名时也无需加引号。后文用 `$DOWNLOAD_DIR` 引用这个目录；换终端后重新执行这一行即可。

```bash
read -er -p '你的下载目录（Ubuntu 中的绝对路径）：' DOWNLOAD_DIR
```

两个文件下载完成后执行以下命令。`$INPUT` 沿用第 2 节第 3 步的设置。

```bash
mkdir -p "$INPUT"
cp -- "$DOWNLOAD_DIR/src.tgz" "$DOWNLOAD_DIR/crash.log" "$INPUT/"
stat -c '%n  %s 字节' "$INPUT/src.tgz" "$INPUT/crash.log"
```

队友使用自己机器的下载目录即可。若 Ubuntu 可连 Hugging Face，也可用下列 CLI 命令取得相同文件。登录时输入有该数据集读取权限的个人令牌。遇到 `Could not resolve host` 可使用上面的浏览器方式。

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

### 3.3 取得原版测试脚本并记录环境（1 号）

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

### 3.4 提交并通知组员（你现在从这里继续）

以下命令把 D 盘上的手册复制到组仓库并推送 1 号分支。推送成功后打开[组仓库的 Pull Requests 页面](https://github.com/vigor-liuk/lab4-agent-vuln-repair-verify/pulls)，点 New pull request，选择 base 为 `main`、compare 为 `member01/baseline`，请 3 号审阅。以后的同分支推送会更新打开的 PR。

```bash
cd "$TEAM"
cp /mnt/d/agent_vuln_fix/Lab4_Group03_Member01_Runbook.md env/member01-guide.md
git add env/versions.txt env/materials.sha256 env/test.sh env/member01-guide.md
git diff --cached --stat
git commit -m "Record mruby baseline inputs and environment instructions"
git push -u origin member01/baseline
git rev-parse HEAD
```

**发到群里**：“1 号的统一输入已就绪，组仓库提交为〈刚输出的 SHA〉。版本见 `env/versions.txt`，下载步骤见 `env/member01-guide.md`。请在各自的数据目录执行 `sha256sum -c "$TEAM/env/materials.sha256"`，两个文件都应显示 OK。2 号使用同版官方诊断，3 号使用 `env/test.sh`，4 号以此登记四次运行的共同输入。”

### 3.5 队友如何验收这次交接

在自己的组仓库中执行 `git fetch origin member01/baseline`，用 `git show --stat <1号发的提交号>` 确认已取得该提交。需要单独核验时，在仓库根目录执行 `git worktree add --detach ../lab4-input-check <1号发的提交号>`，再执行 `cd ../lab4-input-check`；尖括号及其中的文字整体替换为实际提交号。这样可以保留当前工作分支。若 PR 已合并，也可直接在含该提交的干净检出目录中核验。

在该检出目录执行以下命令，在提示出现时输入自己存放两个数据文件的目录：

```bash
read -rp '两个数据文件所在目录（输入绝对路径）：' material_dir
manifest="$PWD/env/materials.sha256"
(cd "$material_dir" && sha256sum -c "$manifest")
git hash-object env/test.sh
```

预期输出为两个 `OK` 和 `49b44dc0b29316313be22f131a33c50898c4d6a3` （脚本标识，见 3.3 的 `expected`）。2 号读取同版诊断，3 号等待 1 号提供基线镜像和测试记录后执行第 5 节，4 号记录统一输入版本。A1 的人工干预仅登记正式计时运行中的操作；本节的下载与校验记在环境准备记录里。

## 4. 创建普通项目测试环境

在 Ubuntu 执行下面的命令，创建只包含 Dockerfile 的构建上下文。基础镜像来自项目配置，额外安装的是 mruby 默认构建与原有测试的工具。这里运行的是普通 Rake 构建，案例的 `compile.sh` 是另一条 OSS-Fuzz 构建入口。两者的结果应分别命名。

```bash
cd "$TEAM"
mkdir -p env/image
cat > env/image/Dockerfile <<'EOF'
ARG BASE
FROM ${BASE}
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    build-essential ruby rake bison git
WORKDIR /src/mruby
EOF
(
  set -eo pipefail
  docker pull --platform linux/amd64 "$BASE"
  docker image inspect "$BASE" --format '{{.Os}}/{{.Architecture}} {{json .RepoDigests}}' > env/base-image.txt
  docker build --platform linux/amd64 --build-arg BASE="$BASE" \
    -t group03-mruby-baseline:1 env/image 2>&1 | tee results/baseline/image-build.log
  docker image inspect group03-mruby-baseline:1 --format '{{.Id}}' > env/baseline-image-id.txt
  docker run --rm --network none --platform linux/amd64 --entrypoint bash \
    group03-mruby-baseline:1 -ec 'cat /etc/os-release; uname -m; gcc --version; ruby -v; rake --version; bison --version; dpkg-query -W build-essential ruby rake bison git' \
    > env/container-tools.txt
)
```

若遇到 apt 源失效、镜像拉取失败等错误，先保留首条具体错误。不要自行换基础镜像后继续沿用原版本清单。相同 Dockerfile 在不同日期可能装到不同软件包。3 号若要复用你构建出的**完全相同的镜像**，你可以在 Ubuntu 运行 `docker save group03-mruby-baseline:1 | gzip > "$LAB/baseline-image.tar.gz"`，单独通过组内文件渠道传给 3 号。对方用 `gzip -dc baseline-image.tar.gz | docker load` 导入，用 `docker image inspect group03-mruby-baseline:1 --format '{{.Id}}'` 对照 `env/baseline-image-id.txt`。镜像传输只用于环境交接。

## 5. 一次运行留下构建日志、测试日志和退出码

在 Ubuntu 的组仓库根目录执行。下面定义一次基线运行，每次新建一个带 UTC 时间的结果目录。容器只读挂载两个输入文件，在自身的 `/src` 内解压和构建，关闭网络。为避免把多个实验混在同一份日志里，每次重试都保留旧目录。

```bash
cd "$TEAM"
(
  set -eu
  (cd "$INPUT" && sha256sum -c "$TEAM/env/materials.sha256")
  run=$(mktemp -d "$TEAM/results/baseline/$(date -u +%Y%m%dT%H%M%SZ)-XXXX")
  printf '本次记录 %s\n' "$run"
  cid=$(docker create --platform linux/amd64 --network none \
    --mount "type=bind,src=$INPUT/src.tgz,dst=/inputs/src.tgz,readonly" \
    --mount "type=bind,src=$TEAM/env/test.sh,dst=/inputs/test.sh,readonly" \
    -e SRC=/src -w /src --entrypoint bash group03-mruby-baseline:1 -c 'exec sleep infinity')
  trap 'docker rm -f "$cid" >/dev/null' EXIT
  docker start "$cid" >/dev/null
  docker inspect --format '{{.Image}}' "$cid" > "$run/image-id.txt"
  stage() {
    local name=$1 rc=0
    shift
    printf '%q ' "$@" > "$run/$name.command"
    printf '\n' >> "$run/$name.command"
    docker exec "$cid" "$@" > "$run/$name.log" 2>&1 || rc=$?
    printf '%s\n' "$rc" > "$run/$name.exit"
    tail -n 12 "$run/$name.log"
    return "$rc"
  }
  stage extract bash -ec 'tar -xzf /inputs/src.tgz -C /src && test -f /src/mruby/Rakefile'
  stage build bash -ec 'cd /src/mruby && rake'
  stage test bash /inputs/test.sh
)
```

**怎样读结果**：`extract.exit` 或 `build.exit` 非零时，后续步骤没有执行，摘要填“未运行”。`test.exit` 非零时，从 `test.log` 找第一条具体错误；可能是 `rake clean`、测试编译或某个断言失败。退出码为 0 时也要查看测试汇总和跳过项，按日志填数量，缺失的统计填“日志未提供”。不要将脚本末尾的通用提示当作失败原因。

在 `results/baseline/summary.md` 写下本次结果目录、镜像 ID、测试范围、实际通过／失败／跳过、第一处失败和未运行范围。把 Windows 的 WSL 版本及 Ubuntu 的 `cat /etc/os-release`、`docker version` 版本信息汇入 `env/versions.txt`。在组内 README 加入手册、版本、摘要的相对链接。审查待提交文件，移除令牌、个人路径等信息后再分享。

```bash
cd "$TEAM"
git add README.md env results/baseline
git diff --cached --stat
git commit -m "Record unpatched mruby build and original test results"
git push
git rev-parse HEAD
```

**交给 3 号**：“请检出〈提交号〉，核对 `env/materials.sha256` 和镜像 ID，使用第 5 节在干净容器复测。我的运行目录是〈相对路径〉，构建退出码〈值〉、测试退出码〈值或未运行〉、已知失败〈项〉。请回传你的测试范围、退出码和结果目录。”若复测不同，先比较数据哈希、镜像 ID、`nproc` 和日志中的测试范围。

## 6. 何时找我，何时独立运行 A1

| 时间点 | 你给我的内容 | 期望得到的具体帮助 |
|---|---|---|
| 下载、镜像或环境出错 | 写明 PowerShell／Ubuntu／容器，贴失败命令、第一条错误和前后约十行。401/403 时说明网页是否已获访问权即可 | 确定卡在账户授权、网络、镜像或软件包哪一步，给出针对该步的重试方式 |
| 首次取得材料 | 提供组仓库本地路径或贴 `env/versions.txt`、`materials.sha256` 的内容 | 核对输入标识，整理发给全员的第一条交接消息 |
| 构建和测试结束 | 发结果目录、各个 `.exit`、测试汇总；失败时另附第一条具体错误 | 核对实际覆盖范围，起草 `summary.md` 和给 3 号的交接消息 |
| 准备 A1 | 向 **4 号** 领取最终 A 提示、模型、权限、工具、单次时限、总预算、轨迹导出方式及统一输入清单 | 配置有缺项时可在本聊天核清记录方式；正式运行使用**全新会话**，与 A2 使用相同首条提示 |
| 四次均已结束 | 发脱敏的 A1 记录和基线摘要 | 整理 1 号报告小节和一页汇报，把结论对应到具体日志 |

**A1 的操作顺序**

1. 让 4 号确认时限、剩余总预算和四人共用的隔离环境。用新的干净源码副本，只开放实验目录和必要的模型服务。上面的离线基线容器用于项目测试，正式 A1 采用 4 号统一的 Agent 配置。
2. 在本地 `private/A1/` 保存 4 号的 A 提示和配置，记下 UTC 开始时间。在新会话提交原样提示。按统一要求让 Agent 审查和修复源代码、运行原有测试。当前规划聊天不作为正式 A1 轨迹。
3. 开始前确认能导出完整可见对话、工具调用和结果。运行中如确需人工补充，逐条记时间和原文。达到时限或预算即停止，记录结束时间、结束原因、费用或用量；界面无数据就写“不可见”。
4. 保存 `prompt.md`、`config.md`、可见轨迹、测试日志和 `outcome.md`。若产出补丁，保存相对初始源码的候选 diff，并标注 A1、初始提交和有无人工修改。四次都结束前保存在本地，共享仓库的其他分支对组员同样可见。
5. 四次结束后，向 4 号交脱敏的 `agent_logs/A1/`、报告小节及汇报页，向 2 号交候选补丁及来源。根目录最终 `patch.diff` 由 2 号定稿。你的汇报页放三项实际数据即可：版本和环境、原有测试的范围与结果、3 号复测是否一致及尚未验证的范围。

最后由 4 号在全员验收的提交上整理 `report.pdf`、`patch.diff`、`tests/`、`agent_logs/`、`results/`、`README.md` 和汇报文件，确认 README 引用的环境文件也一并入包，打开 ZIP 核对目录后交 Canvas。你负责检查版本、基线和 A1 三处引用能在包内找到。
