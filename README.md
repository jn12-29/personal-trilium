# personal-trilium

个人事务、日程和知识笔记统一存放在 [Trilium](https://github.com/TriliumNext/Trilium)。这个仓库管理官方容器、[oyasmi/trilium-cli](https://github.com/oyasmi/trilium-cli) 和 [Codex Skill](skills/trilium/SKILL.md)。三者可独立安装。

## 访问与使用

本机访问 `http://127.0.0.1:<端口>/`，端口取自实际配置的 `TRILIUM_PORT`。启用 Tailscale Serve 后，在服务端运行 `tailscale ip -4` 查询地址，在同一 tailnet 内使用 `http://<服务器地址>:<端口>/` 访问。

启用分享首页跳转后，未登录访问会进入 `/share/`，通过 `/login` 登录私库。**能访问此服务的设备都可以免登录查看分享树，包括子笔记、克隆和附件。**

Agent 操作笔记时使用 `$trilium` 或直接阅读 [SKILL.md](skills/trilium/SKILL.md)。日常命令可在任意目录运行。

```sh
trilium info
trilium ls root -d 2
trilium ls _lbBookmarks
trilium help search
```

在 Trilium「设置 → ETAPI」创建令牌，运行 `make configure-client` 验证并保存。服务地址和令牌由客户端保存在本机。公开文档使用占位符，实际地址、设备名、密码、令牌和备份留在仓库外。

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
2. 新库中创建「公开知识库」，启用分享并添加 `#shareRoot`。在「设置 → 其他 → 分享」开启 `redirectBareDomain` 和 `showLoginInShareTheme`。在根节点下另建「收件箱」并添加 `#inbox`，通过「插入子笔记 → 集合 → 日历」创建「日程」。
3. 如需远程访问，运行 `make serve`，在受信任设备上用未登录窗口验证首页和登录入口。

**新客户端**支持 macOS 和 Linux 的 ARM64、x86_64。需要 Make、Bash、curl、tar 和 shasum，确保 `~/.local/bin` 在 PATH 中。无需 Docker。

```sh
make install-client
make configure-client
make install-skill
```

[安装器](client/install) 校验发行包，将二进制、许可和上游手册装入 `~/.local/lib/personal-trilium/`。[启动器](client/trilium) 只向 CLI 进程提供 `TRILIUM_URL` 和 `TRILIUM_ETAPI_TOKEN`。可选的 `make install-skill` 将仓库内 Skill 链接到 Codex 的 skills 目录，默认在 `~/.codex/skills/trilium`。移动仓库后重新运行此命令。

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
