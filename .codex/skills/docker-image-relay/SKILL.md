---
name: docker-image-relay
description: 在当前环境中拉取 Docker 镜像，并在本机 `docker pull` 因网络、代理、registry 超时等原因失败时使用中转机兜底。用户要求拉取、更新、导入、保存、转移 Docker 镜像，或提到“拉镜像失败就去 root@10.4.196.74 下载”时使用；流程是先本机拉取，失败后到 `root@10.4.196.74` 拉取并保存到 `/mnt/openebs/caidanfeng/docker_images`，再拷贝回本机 `/data/caidanfeng/docker_images`，最后本机 `docker load`。
---

# Docker 镜像中转

## 概览

当本机 Docker 拉镜像失败时，按这个流程使用 `root@10.4.196.74` 作为中转机下载镜像。镜像 tar 包需要在远端和本机都落盘保存，然后再导入本机 Docker daemon。

## 操作流程

1. 先尝试本机直接拉取：

```bash
docker pull <image-ref>
```

2. 如果本机拉取失败，根据镜像名生成安全的 tar 文件名：

- 将 `/`、`:` 和其他不适合放进文件名的字符替换成 `_`。
- 示例：`ollama/ollama:latest` -> `ollama_ollama_latest.tar`。
- 中转机保存目录固定为 `/mnt/openebs/caidanfeng/docker_images`。
- 本机保存目录固定为 `/data/caidanfeng/docker_images`。

3. 在中转机上拉取并保存镜像：

```bash
ssh root@10.4.196.74 'mkdir -p /mnt/openebs/caidanfeng/docker_images && docker pull <image-ref> && docker save <image-ref> -o /mnt/openebs/caidanfeng/docker_images/<image-file>.tar && ls -lh /mnt/openebs/caidanfeng/docker_images/<image-file>.tar'
```

4. 创建本机目录，并把 tar 包从中转机拷贝回来：

```bash
mkdir -p /data/caidanfeng/docker_images
scp root@10.4.196.74:/mnt/openebs/caidanfeng/docker_images/<image-file>.tar /data/caidanfeng/docker_images/<image-file>.tar
```

5. 在本机导入镜像：

```bash
docker load -i /data/caidanfeng/docker_images/<image-file>.tar
```

6. 验证本机镜像可用：

```bash
docker images <repository>
docker inspect <image-ref> --format '{{.Id}} {{.RepoTags}} {{.RepoDigests}}'
```

## 注意事项

- 本机访问 Docker daemon、SSH、SCP，以及写入 `/data/caidanfeng/docker_images` 被沙箱拦截时，使用 `require_escalated` 请求权限。
- 权限前缀尽量保持窄范围，例如 `docker pull`、`docker load`、`docker images`、`ssh root@10.4.196.74`，以及具体的 `scp` 源路径。
- 不要随意用不同镜像覆盖已有本机 tar 包；如果用户没有明确要求刷新，先检查文件大小、修改时间，或使用更明确的文件名。
- 如果中转机上的 `docker pull` 长时间无输出，但另一个会话里已经能看到镜像，也要等原始 `docker pull` 命令退出后再信任 `docker save` 结果。
- 完成后告诉用户：远端 tar 路径、本机 tar 路径、以及本机已经可用的镜像 tag。

