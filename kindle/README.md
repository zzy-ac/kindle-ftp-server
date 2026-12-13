# Kindle FTP（bftpd for Kindle）

一个给 Kindle 用的轻量 FTP 服务 KUAL 插件。基于静态编译的 **bftpd 6.2**，
不依赖固件自带的任何 `.so`，通过 KUAL 菜单一键启停，启动后会在屏幕顶部
常驻显示 FTP 地址。

- 适用设备：Kindle Voyage（其他越狱 Kindle 理论上可用，需自行验证）
- 监听端口：`2121`（非特权端口，无需 root 绑定 21）
- 根目录：`/mnt/us`（用户被 chroot 锁定在该目录内）
- 认证方式：文本用户表 `ftpd/users`，不依赖 `/etc/passwd`、`/etc/shadow`、PAM

## 一、目录结构

安装完成后，U 盘根目录（`/mnt/us`）下应有如下结构：

```
/mnt/us/
├── extensions/
│   └── kindle-ftp/
│       ├── config.xml        # KUAL 插件描述
│       ├── menu.json         # KUAL 菜单
│       ├── start.sh          # 启动脚本
│       └── stop.sh           # 停止脚本
└── ftpd/
    ├── bftpd               # 静态编译的 bftpd 主程序
    ├── bftpd.conf          # 配置文件
    ├── users               # 用户表（用户名/密码/home，需自行创建）
    ├── motd.txt            # 登录欢迎语
    ├── bftpd.log           # 运行日志（运行后生成）
    └── bftpd.out           # 启动输出（运行后生成）
```

## 二、前置条件

1. **Kindle 已越狱**，并已安装 **KUAL**（Kindle Unified Application Launcher）。
2. Kindle 已连接 Wi-Fi，且与你的电脑处于**同一局域网**。
3. 通过 USB 将 Kindle 连接到电脑，能看到 `Kindle` 盘符（即 `/mnt/us`）。

> 说明：插件使用 `iptables` 放行 2121 端口、用 `lipc-set-prop` 控制系统休眠与
> 屏幕提示，这些命令依赖越狱环境，原厂系统下无法使用。


## 三、安装步骤

### 1. 拷贝文件

把仓库中的两个目录整体拷到 Kindle 的 U 盘根目录：

- `extensions/kindle-ftp/` → `/mnt/us/extensions/kindle-ftp/`
- `ftpd/` → `/mnt/us/ftpd/`


### 2. 重启 KUAL

在 Kindle 上退出并重新打开 KUAL，菜单中应出现 **Kindle FTP → FTP服务器**。



## 四、运行与停止

### 启动

KUAL 菜单：**Kindle FTP → FTP服务器 → 启动FTP服务**

启动脚本会依次：

1. 清理可能残留的旧守护进程与 2121 端口占用；
2. 用 `iptables` 放行 2121 端口；
3. 以 `-D`（守护）方式启动 `bftpd`；
4. 读取 `wlan0` 的 IP；
5. 若 2121 已监听，则禁止休眠，并在屏幕顶部常驻显示
   `ftp://<IP>:2121`；否则弹出 `FTP Failed` 提示。

启动成功后，屏幕顶部会持续显示形如：

```
ftp://192.168.1.23:2121
```

### 连接

在电脑或手机上用任意 FTP 客户端连接：

- 地址：`ftp://<Kindle 的 IP>:2121`
- 用户名 / 密码：即 `kindle` 
- 模式：建议使用**被动模式（PASV）**；

例如在文件管理器地址栏输入：

```
ftp://192.168.1.23:2121
```

### 停止

KUAL 菜单：**Kindle FTP → FTP服务器 → 关闭FTP**

停止脚本会：

1. 杀掉常驻显示循环 `ftp_daemon.sh`；
2. 结束占用 2121 端口的进程；
3. 恢复系统休眠；
4. 撤销 2121 端口的 `iptables` 放行规则；
5. 在屏幕上显示 `[ killall ftpd ]` 约 3 秒后擦除。


修改配置后，需在 KUAL 中先「关闭FTP」再「启动FTP服务」使其生效。

> 若修改了 `PORT`，请同步修改 `start.sh` 与 `stop.sh` 中的 `iptables` / `fuser`
> 端口号（默认均为 `2121`），否则防火墙放行与端口清理会失效。

`motd.txt` 为登录欢迎语，可自由修改。


## 五、常见问题

**Q1：如何彻底卸载？**
- 在 KUAL 中先「关闭FTP」；
- 删除 `/mnt/us/extensions/kindle-ftp/` 与 `/mnt/us/ftpd/` 两个目录；
- 重启 KUAL。


## 六、安全提示

- 不要将本设备直接暴露到公网环境下，仅再局域网环境或可信赖的网络环境中使用。
- 默认仅放行 2121 端口，请勿在不可信网络长期开启服务。
- 使用完毕后建议通过 KUAL「关闭FTP」，以恢复系统休眠并撤销防火墙规则。


## 七、致谢

- FTP 服务端：[bftpd](http://bftpd.sourceforge.net/) 6.2（静态编译适配 Kindle）
- 插件作者：鸣庚
- 插件版本：0.3
```
