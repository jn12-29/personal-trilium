# personal-trilium

个人 Trilium 的部署与使用配置。服务端运行 [TriliumNext](https://github.com/TriliumNext/Trilium) 官方镜像，客户端使用 [oyasmi/trilium-cli](https://github.com/oyasmi/trilium-cli)，Codex 通过同一个 CLI 操作笔记。三个部分可独立安装。

`upstream/Trilium/` 是可选的 Git submodule，固定到部署版本对应的提交。普通克隆和部署都无需下载上游源码。查阅源码时运行 `git submodule update --init --depth 1`。

## 这台 Mac

```sh
make status    # Container health and Tailscale routes
trilium info   # Client URL and authentication
```

本机未入库的 `.env` 只有一行 `COMPOSE_PROJECT_NAME=workspace-trial`，用于沿用已有的 `workspace-trial_trilium-data` 卷。**在这台 Mac 上重新克隆仓库时，先恢复这一行。** 新机器默认使用独立的 `personal-trilium` 项目和空卷。两个实例不能同时写入同一卷。

日常用 `make stop` 停止容器，`make start` 启动并等待健康检查。停止会保留数据卷和 Serve 规则。当前没有配置容器开机自启。

## 服务端

需要 Docker Compose、Make 和已登录的 Tailscale CLI。

1. 首次部署运行 `make install-server` 拉取 [compose.yaml](compose.yaml) 固定的镜像，再运行 `make start`。Docker 只监听 [127.0.0.1:8080](http://127.0.0.1:8080/)。
2. 在服务器本机浏览器完成初始化并设置登录密码。创建「公开知识库」笔记，启用原生分享并添加 `#shareRoot` 标签。在设置的「其他 → 分享」中开启 `redirectBareDomain` 和 `showLoginInShareTheme`。
3. 运行一次 `make serve` 开启持久的 Tailscale TCP 转发。用 `tailscale ip -4` 查看服务器地址。在受信任设备上访问 `http://<Tailscale IPv4>:8080/`，用未登录窗口验证首页和登录入口。

| 路径 | 行为 |
| --- | --- |
| `/` | 未登录进入分享首页，登录后打开私库 |
| `/share/` | 查看分享内容 |
| `/login` | 登录单用户私库 |

**能访问该端口的设备都可免登录查看分享内容。** 公开分支中的子笔记、附件和克隆会随修改即时更新。私密草稿放在分享树外。Serve 沿用 tailnet 访问规则，浏览器使用 HTTP。撤销默认端口的转发用 `tailscale serve --tcp=8080 off`。

## 客户端与 Codex

macOS 或 Linux 的 ARM64、x86_64 客户端需要 Make、Bash、curl、tar 和 shasum。将 `~/.local/bin` 加入 PATH。客户端无需 Docker。

```sh
make install-client
make configure-client
trilium search '关键词'
make install-skill
```

- [安装器](client/install) 校验发行包并将二进制、许可和上游手册放在 `~/.local/lib/personal-trilium/`。
- 配置时输入服务器根地址和在 Trilium「设置 → ETAPI」生成的令牌。令牌输入不回显，验证成功后写入仅当前用户可读写的 `~/.config/personal-trilium/client`。换令牌时重新运行 `make configure-client`。
- [启动器](client/trilium) 仅为 CLI 进程设置 `TRILIUM_URL` 和 `TRILIUM_ETAPI_TOKEN`。日常直接用 `trilium`，用 `trilium help <command>` 查看参数。
- 可选的 `make install-skill` 把 [Trilium Skill](skills/trilium/SKILL.md) 所在目录链接到 `${CODEX_HOME:-~/.codex}/skills/trilium`。新会话可使用 `$trilium`。

## 备份与升级

服务端可在「设置 → 备份」创建和下载备份。也可在这台 Mac 确认 `trilium info` 指向本机实例后运行以下命令。第一条备份命令在数据卷内生成快照，第二条将其复制到卷外。

```sh
name="manual_$(date +%Y%m%d_%H%M%S)"
mkdir -p -m 700 "$HOME/Backups/trilium"
trilium backup "$name" &&
  docker compose cp "trilium:/home/node/trilium-data/backup/backup-$name.db" "$HOME/Backups/trilium/"
```

将快照另存到其他设备。升级前可先用独立空卷验证恢复，运行 `COMPOSE_PROJECT_NAME=trilium-restore TRILIUM_PORT=18080 make start`，在本机 `http://127.0.0.1:18080/` 的初始化向导中选择从备份恢复。验证完运行 `COMPOSE_PROJECT_NAME=trilium-restore TRILIUM_PORT=18080 make stop`，恢复卷会保留。

升级服务端时修改 `compose.yaml` 的镜像标签，将 `upstream/Trilium` 切到同名标签并一起提交，再运行 `make install-server && make start`。升级 CLI 时修改 `client/install` 的版本，重新运行 `make install-client`。两者都可用 `trilium info` 验证连接。
