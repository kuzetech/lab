# StarRocks MCP 本地服务

按 StarRocks MCP 快速开始运行一个本地集群：1 个 FE、1 个 BE 与 MinIO。当前配置使用单 BE 的 shared-nothing 模式，默认副本数为 1。

## 启动

```powershell
Copy-Item .env.example .env
docker compose up --detach --wait --wait-timeout 180
docker compose ps
```

服务端口：FE HTTP `8030`、MySQL `9030`、CN HTTP/Stream Load `8040`、MinIO API `9000`、MinIO Console `9001`。

MinIO 启动时会自动创建 `my-starrocks-bucket`；无需手动打开控制台创建 bucket。当前 BE 模式将数据保存在 BE 本地卷中；`storage_volume.sql` 仅适用于原共享数据（CN）方案。

## 验证与停止

```powershell
docker compose exec -T starrocks-fe mysql -h127.0.0.1 -P9030 -uroot -e "SHOW BACKENDS;"
docker compose down
```

如需删除所有本地数据，使用 `docker compose down --volumes`。
