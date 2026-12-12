# SeaTunnel Web + MySQL 8 CDC 演示集群

启动：

    Copy-Item .env.example .env
    docker-compose up -d --build
    docker-compose ps

该 Compose 创建 SeaTunnel Zeta 的 1 个 master、2 个 worker、SeaTunnel Web、Web 元数据库、开启 ROW binlog 的 MySQL 8 源库和 MySQL 8 目标库。演示链路为 `mysql-source.shop.orders -> MySQL-CDC -> Jdbc -> mysql-target.shop.orders`。

首次构建会下载 Apache 发布的引擎 2.3.8 和 Web 1.0.2 二进制包，校验 SHA-512，并安装 CDC、JDBC 插件和 MySQL 驱动。控制台位于 <http://localhost:8801/ui/>，默认账号和密码均为 `admin`。

## Web 操作

1. 在 **Datasource** 新增 `mysql-source:3306/shop`（`seatunnel_cdc` / `seatunnel_cdc_123`）和 `mysql-target:3306/shop`（`root` / `.env` 中的 `TARGET_MYSQL_ROOT_PASSWORD`）。
2. 在 **Task Definition** 新建流式 SeaTunnel/Zeta 任务。
3. 粘贴 [jobs/mysql-cdc-to-mysql.conf](jobs/mysql-cdc-to-mysql.conf)，如改过目标库密码，同步修改该文件中的 `sink.Jdbc.password`。
4. 保存并执行；首次运行同步两条存量订单，之后持续读取 binlog。

Web 1.0.2 的表单用于管理连接和表元数据；CDC 专有的 `startup.mode`、`server-id` 等仍需在其作业配置编辑器填写。

## 验证

    docker exec -it st-cdc-source mysql -uroot -psource_root_123 shop -e "UPDATE orders SET status='SHIPPED' WHERE id=1001; INSERT INTO orders VALUES (1003,'ORD-1003','Carol','PAID',66.60,NOW());"
    docker exec -it st-cdc-target mysql -uroot -ptarget_root_123 shop -e "SELECT * FROM orders ORDER BY id;"

排障：`docker-compose logs -f seatunnel-web seatunnel-master`。`docker-compose down` 保留数据；需要重新初始化时运行 `docker-compose down -v`。
