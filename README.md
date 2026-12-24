# personal-trilium

这个仓库管理 [Trilium](https://github.com/TriliumNext/Trilium) 官方容器、[oyasmi/trilium-cli](https://github.com/oyasmi/trilium-cli) 和 [Codex Skill](skills/trilium/SKILL.md)。多台设备可以通过 Tailscale 直接读写同一个 Trilium 实例。

## 新设备一键接入

可以直接把这句话发给新设备上的 Agent：

> 按 https://github.com/jn12-29/personal-trilium 的 README 在本机安装并验证 Trilium 客户端和 Skill，缺少凭据时告诉我在终端运行哪条命令。

在运行 Agent 的用户环境下操作。设备需能通过 Tailscale 访问服务器端口。安装器支持 macOS 和 Linux 的 ARM64、x86_64，需要 Git、Make、Bash、curl、tar 和 shasum，无需 Docker。

首次安装在终端执行：

```sh
git clone --depth 1 https://github.com/jn12-29/personal-trilium.git && make -C personal-trilium setup-client
```

已有仓库时，在仓库内运行 `make setup-client`。它安装 CLI 和 Skill，优先验证已保存的连接。首次配置需要两项信息：

- **Trilium URL**：在已通过 Tailscale 连接的设备上运行 `head -n 1 ~/.config/personal-trilium/client` 查看地址。使用 `http://<Tailscale-IP>:<端口>`，不要填新设备的回环地址。
- **ETAPI Token**：在 Trilium「设置 → ETAPI」为该设备新建令牌，便于单独撤销。仅在受信任的设备上配置，令牌允许读写笔记。

**Agent 自动配置**：在 Agent 的运行环境中预先注入 `TRILIUM_URL` 和 `TRILIUM_ETAPI_TOKEN`，运行 `make setup-client </dev/null` 即可无人值守安装。缺少凭据时，CLI 和 Skill 会保留，Agent 应给出在仓库中执行 `make configure-client` 的命令，让用户在本机终端补录。不要在聊天、命令参数或日志中暴露令牌。

连接通过 `trilium info` 验证后才会写入 `~/.config/personal-trilium/client`。轮换令牌或更换服务器时运行 `make configure-client`。确保 Agent 的 `PATH` 包含 `~/.local/bin`，新开会话加载 Skill。可用 `trilium ls root -d 1` 测试读取。多个 Agent 同时工作时，避免并发修改同一篇笔记。

## 访问与使用

本机访问 `http://127.0.0.1:<端口>/`，端口取自 `TRILIUM_PORT`。已启用分享首页跳转时，通过 `/login` 登录私库。开放远程访问前，检查未登录用户能看到的分享内容。

Agent 操作笔记时使用 `$trilium` 或直接阅读 [SKILL.md](skills/trilium/SKILL.md)。日常命令可在任意目录运行。

个人规范和使用指南在 Trilium 中维护。Skill 通过根笔记的 `~personalConventions` 关系读取本库规范。

```sh
trilium info
trilium ls root -d 2
trilium ls _lbBookmarks
trilium help search
```

## 服务维护

在仓库根目录运行 Make。服务端命令读取 `~/.config/personal-trilium/server.env`。Compose 仅发布本机回环端口。可选的 Tailscale Serve 通过 TCP 转发该端口，访问范围由 tailnet 规则控制。

| 命令 | 用途 |
| --- | --- |
| `make status` | 查看容器健康状态和 Serve 转发 |
| `make start` | 启动容器并等待健康检查 |
| `make stop` | 停止容器，保留卷和转发。Docker 重启后只自动恢复之前运行的容器 |
| `make serve` | 初始化完成后启用持久转发。撤销时将实际端口填入 `tailscale serve --tcp=<端口> off` |

排查连接问题时，先用 `make status` 和 `trilium info` 核对服务与客户端地址，再用 `docker compose --env-file "$HOME/.config/personal-trilium/server.env" logs --tail 50 trilium` 查看日志。若启动后意外出现初始化向导，先检查 Compose 项目和数据卷，避免创建空库。

## 安装

**新服务器**需要 Docker Compose 和 Make。使用远程转发时还需登录 Tailscale CLI。

[server.env.example](server.env.example) 仅供新部署参考。首次安装时复制一份到仓库外，再编辑实际配置。已有部署请沿用原项目名、端口和时区。更换 `COMPOSE_PROJECT_NAME` 会改变数据卷名称，可能打开空库。

```sh
mkdir -p -m 700 "$HOME/.config/personal-trilium"
(umask 077 && cp -n server.env.example "$HOME/.config/personal-trilium/server.env")
```

| 变量 | 用途 |
| --- | --- |
| `COMPOSE_PROJECT_NAME` | 确定容器和数据卷所属的 Compose 项目 |
| `TRILIUM_PORT` | 本机监听端口和可选的 Tailscale 转发端口 |
| `TRILIUM_TZ` | 服务器时区，使用 IANA 时区名 |

1. 运行 `make install-server && make start`，在本机打开 `http://127.0.0.1:<端口>/`。已有备份时选恢复。新建空库时设置密码。
2. 如需远程访问，运行 `make serve`，在受信任设备上用未登录窗口验证首页和登录入口。

**客户端**的完整流程见[新设备一键接入](#新设备一键接入)。只需 CLI 时可分别运行 `make install-client` 和 `make configure-client`。

[安装器](client/install) 校验发行包，将二进制、许可和上游手册装入 `~/.local/lib/personal-trilium/`。[启动器](client/trilium) 只向 CLI 进程提供 `TRILIUM_URL` 和 `TRILIUM_ETAPI_TOKEN`。

`make install-skill` 将仓库内 Skill 链接到 Codex 的 skills 目录，默认在 `~/.codex/skills/trilium`。保留仓库目录，移动后重新运行此命令。其他支持 Skill 的 Agent 可在安装时指定目录，例如 `make setup-client SKILL_DIR="$HOME/.claude/skills"`。Skill 直接读取安装包内的 `skills/trilium/SKILL.md` 和 `references/`。手册缺失时运行 `make install-client`。

## 备份、恢复与升级

可在「设置 → 备份」创建并下载备份。也可在服务器上确认 `trilium info` 指向本机实例后运行以下命令，将数据库快照和服务端配置复制到卷外。目录含私有数据，请另存到受保护的异机位置。

```sh
config="$HOME/.config/personal-trilium/server.env"
name="manual_$(date +%Y%m%d_%H%M%S)"
dir="$HOME/Backups/trilium/$name"
mkdir -p -m 700 "$dir" &&
  trilium backup "$name" &&
  docker compose --env-file "$config" cp "trilium:/home/node/trilium-data/backup/backup-$name.db" "$dir/document.db" &&
  docker compose --env-file "$config" cp trilium:/home/node/trilium-data/config.ini "$dir/config.ini" &&
  chmod 600 "$dir/document.db" "$dir/config.ini"
```

试恢复时用独立项目和空闲的本机端口，避免覆盖正式库。下例使用示例端口 `18080`。

```sh
project="trilium-restore-$(date +%Y%m%d_%H%M%S)"
COMPOSE_PROJECT_NAME="$project" TRILIUM_PORT=18080 make start
```

在[本机向导](http://127.0.0.1:18080/)选择从备份恢复，上传 `document.db`。登录核对笔记、附件和分享范围。完成后在同一终端运行 `COMPOSE_PROJECT_NAME="$project" TRILIUM_PORT=18080 make stop`，恢复卷会保留。

升级前先备份。修改 [compose.yaml](compose.yaml) 的镜像标签，将可选的源码子模块 `upstream/Trilium` 切到同名标签并一起提交，再运行 `make install-server && make start`。普通部署无需下载源码，查阅时运行 `git submodule update --init --depth 1`。升级 CLI 时修改 `client/install` 的版本，重新运行 `make install-client`。最后用 `trilium info` 验证连接。
