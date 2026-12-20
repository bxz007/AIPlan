# 腾讯云轻量服务器部署测试 VPN（Docker + 3X-UI + v2rayN）标准指南

> **文档定位**：本指南基于腾讯云海外轻量应用服务器（新加坡）与既有 Web 服务同机共存的完整实测链路沉淀而成。所有步骤均已修正实操偏差、剔除过时命令，并在易踩坑环节标注 **`注意常见错误：`**，后续部署新服务器可直接按顺序逐段执行。
>
> **占位符说明**：后文中的 `<SERVER_IP>` 请统一替换为你新购服务器的真实公网 IP。

---

## 整体架构与执行链路

```mermaid
flowchart LR
    subgraph Local["本地开发机 (Windows / 手机)"]
        Browser["本地浏览器 (仅管理时使用)"]
        Client["v2rayN 客户端"]
    end

    subgraph CloudFW["腾讯云轻量防火墙 (白名单)"]
        FW_Web["TCP 80 / 443 (既有 Web)"]
        FW_SSH["TCP 22 (SSH)"]
        FW_Node["TCP 8443 (测试节点)"]
    end

    subgraph Server["腾讯云海外轻量 (2核 2G Ubuntu LTS)"]
        WebApp["既有 Web 服务 (独立运行, 不冲突)"]
        SSHD["SSH 服务 (仅临时转发管理隧道)"]
        subgraph Docker["Docker 隔离容器 3xui_app (内存上限 256M)"]
            Panel["管理面板 (仅监听 127.0.0.1:2053)"]
            Xray["Xray 核心 (VLESS + TCP + Reality)"]
        end
    end

    Browser -->|"ssh -L 2053:127.0.0.1:2053"| FW_SSH --> SSHD --> Panel
    Client -->|"TLS 1.3 / Reality 加密流量"| FW_Node --> Xray
    FW_Web --> WebApp
```

---

## 一、服务器选型与镜像规范

| 选型维度 | 推荐配置 | 说明 |
| :--- | :--- | :--- |
| **产品类型** | **轻量应用服务器（Lighthouse）** | 同价位峰值带宽大（20M–200M），比 CVM 性价比高得多 |
| **地域** | **新加坡**（或中国香港） | 免 ICP 备案，适合海外网络测试与免备案测试建站 |
| **规格** | **2核 2G** 起步（30M+ 带宽） | 足够同时承载个人测试 Web（Nginx/API/DB）+ 2–3 人测试节点 |
| **操作系统镜像** | **系统镜像 → `Ubuntu 24.04 LTS` 或 `Ubuntu 26.04 LTS`** | 纯净无冗余、内核原生内置 BBR，Docker 兼容性好 |

> [!WARNING]
> **注意常见错误：**
> 1. **不要选应用镜像里的 AI 推荐镜像（如 Hermes Agent 等）**：这类预装镜像会自带大量后台进程并占用宝贵的 2G 内存，还可能抢占默认端口。购买页务必切到 **“系统镜像”** 选纯净的 Ubuntu LTS。
> 2. **不要因为看到别人用 Xshell（Windows）就把云服务器买成 Windows**：Xshell 只是装在你**本地 Windows 电脑**上的 SSH 连接软件，**云服务器本身必须选 Linux**（Windows Server 版权费贵且开机即吃掉 1.5G+ 内存）。
> 3. **“一机多用”端口规划**：把 `80` / `443` 完整留给测试网站，测试节点使用高位端口（本文统一使用 `8443/tcp`），后台端口 `2053` 仅绑定宿主机回环 `127.0.0.1`，彻底避免端口打架。

---

## 二、环境预检、开启原生 BBR 与安装 Docker

通过腾讯云网页终端或 SSH 登录服务器后，依次执行以下检查与初始化。

### 2.1 检查内存、已占端口与 Docker 状态
```bash
# 查看可用内存与 Swap（确认非吃紧状态）
free -h

# 检查 80 / 443 / 2053 / 8443 占用情况（确保 2053 与 8443 未被既有服务占用）
sudo ss -tulpn | grep -E "80|443|2053|8443"

# 检查是否已安装 Docker 及 Compose 插件
docker -v
docker compose version
```

### 2.2 开启 Linux 原生 BBR 拥塞控制加速
使用独立的配置文件 `/etc/sysctl.d/99-bbr.conf`，便于管理且不污染系统主配置：

```bash
sudo tee /etc/sysctl.d/99-bbr.conf > /dev/null << 'EOF'
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
EOF

sudo sysctl --system
sysctl net.ipv4.tcp_congestion_control
```
**预期结果**：最后一行输出 `net.ipv4.tcp_congestion_control = bbr`。

### 2.3 安装 Docker（若 2.1 步未检测到 Docker）
```bash
sudo apt update && sudo apt install -y curl
curl -fsSL https://get.docker.com | sudo sh
sudo systemctl enable --now docker
```

> [!WARNING]
> **注意常见错误：**
> * **不要运行网上老教程里的“第三方一键换内核 BBR 脚本”**：Ubuntu 24.04 / 26.04 内核已原生内置 BBR，随意运行第三方换内核脚本极易导致云服务器重启后失联。

---

## 三、腾讯云防火墙放行与 SSH 密码准备

### 3.1 腾讯云控制台配置防火墙
进入 **腾讯云轻量应用服务器控制台 → 目标实例 → 防火墙 → 添加规则**：
* **必须新增**：应用类型自定义、协议 **`TCP`**、端口 **`8443`**、来源 `0.0.0.0/0`、策略 **允许**。
* **保留原有**：`TCP 22`（SSH）及既有 Web 端口（如 `TCP 80` / `443`）。
* **绝对不要放行**：**不要添加 `2053` 端口规则**！

### 3.2 确认 `ubuntu` 用户 SSH 密码可用（供后续本地建隧道）
如果你此前是通过腾讯云控制台网页终端免密登录的，建议在服务器终端直接给 `ubuntu` 设置一个密码（**免重启立即生效，不影响正在运行的 Web 服务**）：

```bash
# 1. 为 ubuntu 设置登录密码（输入时屏幕不会显示星号，盲打输完按回车，共两次）
sudo passwd ubuntu

# 2. 确认 SSH 允许密码登录（输出 passwordauthentication yes 即正常）
sudo sshd -T | grep -i passwordauthentication
```

> [!WARNING]
> **注意常见错误：**
> 1. **照搬 Vultr 教程漏开腾讯云防火墙**：Vultr 默认全端口放通，而腾讯云轻量自带外层白名单防火墙，漏放 `TCP 8443` 会直接导致节点延迟 `-1`。
> 2. **本地 PowerShell 执行 SSH 时密码一直验证失败**：
>    * 腾讯云 Ubuntu 默认登录用户名是 **`ubuntu`**（不是 `root`），命令里写 `ubuntu@<SERVER_IP>` 后终端不会再让你输用户名，而是直接要密码；
>    * 这里要求输入的是 **Linux 系统的 `ubuntu` 密码**，**千万不要填成 3X-UI 的网页后台密码**；
>    * 如果只在控制台点过“重置密码”但未重启服务器，密码可能未生效——用上面的 `sudo passwd ubuntu` 改密无需重启即可立即生效；
>    * PowerShell 里输入 SSH 密码时**光标不动、不显示 `*` 号**是正常安全机制，输完直接按回车即可。

---

## 四、Docker 一键部署 3X-UI 容器

创建独立目录 `/opt/3x-ui`，配置 **后台仅本机回环监听（`127.0.0.1:2053`）** 及 **内存硬上限（`256M`）**：

```bash
sudo mkdir -p /opt/3x-ui && cd /opt/3x-ui

sudo tee docker-compose.yml > /dev/null << 'EOF'
services:
  3xui:
    image: ghcr.io/mhsanaei/3x-ui:latest
    container_name: 3xui_app
    cap_add:
      - NET_ADMIN
      - NET_RAW
    volumes:
      - ./db/:/etc/x-ui/
      - ./cert/:/root/cert/
    environment:
      XRAY_VMESS_AEAD_FORCED: "false"
      XUI_ENABLE_FAIL2BAN: "true"
    ports:
      - "127.0.0.1:2053:2053"   # 管理面板仅监听本机回环，公网不可见
      - "8443:8443/tcp"         # 节点通信端口，避开 Web 的 80/443
    deploy:
      resources:
        limits:
          memory: 256M          # 内存上限保护，防止异常拖垮同机 Web 服务
    tty: true
    restart: unless-stopped
EOF

sudo docker compose up -d
```

启动完成后，立刻执行以下 4 条核对命令，确认端口隔离并获取初始随机账密：

```bash
# 1. 确认容器为 Up 且未影响其他容器
sudo docker ps

# 2. 确认 2053 严格绑定在 127.0.0.1:2053（绝不出现 0.0.0.0:2053）
sudo ss -tulpn | grep -E "2053|8443"

# 3. 查看当前面板端口与路径配置
sudo docker exec 3xui_app x-ui settings

# 4. 查看首次启动日志，获取系统自动生成的随机初始用户名与密码
sudo docker logs 3xui_app
```

> [!WARNING]
> **注意常见错误：**
> 1. **命令拼写偏差**：`ghcr.io/mhsanaei/3x-ui:latest`（Alpine 镜像）中查看配置的子命令是带复数 `s` 的 **`x-ui settings`**，不是 `x-ui setting -show`（后者会直接打印帮助菜单）。
> 2. **默认账密不再是 `admin / admin`**：当 `x-ui settings` 输出 `hasDefaultCredential: false` 时，说明容器首次启动已自动生成随机用户名和密码，必须从 `sudo docker logs 3xui_app` 中查看；如果日志未显示或想直接重设，可执行 `sudo docker exec -it 3xui_app x-ui` 通过交互菜单重置。
> 3. **忽略日志中的 `No SSL certificate` 警告**：该提示针对把 `2053` 裸奔在公网的场景；我们已将 `2053` 锁在 `127.0.0.1` 并通过 SSH 隧道加密访问，无需为面板配 SSL。

---

## 五、通过 SSH 加密隧道登录后台并修改账密

### 5.1 本地建立 SSH 端口转发隧道
在**你自己本地 Windows 电脑**打开一个新的 PowerShell 窗口，运行：

```powershell
ssh -L 2053:127.0.0.1:2053 ubuntu@<SERVER_IP>
```
输入第 3 步设置的 `ubuntu` 系统密码连上后，**保持该 PowerShell 窗口不要关闭**。

### 5.2 登录面板并修改为好记的强账密
1. 打开本地电脑浏览器，访问：`http://127.0.0.1:2053/`（若 `x-ui settings` 输出了非 `/` 的 `webBasePath`，请拼接到 URL 末尾）。
2. 输入第 4 步查到的初始随机账号密码登录，右上角可将界面语言切换为 **简体中文**。
3. 点击左侧 **面板设置 → 安全设置 / 用户设置**：输入当前随机账密，设置一个**好记的新用户名 + 高强度新密码**，点击保存并用新账密重新登录。

> [!WARNING]
> **注意常见错误：**
> 1. **弹窗提示“安全警告：您的面板可能已暴露（明文 HTTP / 默认端口 2053 / 根路径 `/`）”**：直接关闭忽略即可！面板程序不知道外层已有 `127.0.0.1` 回环隔离 + 腾讯云防火墙拦截。
> 2. **严禁在网页后台修改“面板监听端口 `2053`”**：`docker-compose.yml` 固定映射了 `127.0.0.1:2053:2053`，一旦在网页里改掉容器内监听端口，映射会立即失效导致无法进入后台。

---

## 六、创建 `VLESS + TCP + Reality` 入站并导出节点

### 6.1 添加入站（严格核对以下每一项）
点击左侧 **入站列表 → 添加入站**，按表逐项填写：

| 字段 | 必须配置的值 | 备注 |
| :--- | :--- | :--- |
| **备注** | 如 `sg-test` | 方便在 v2rayN 中识别 |
| **协议** | **`vless`** | — |
| **监听 IP** | 留空 | 默认监听容器内 `0.0.0.0` |
| **端口** | **`8443`** | 必须与 `docker-compose.yml` 及腾讯云防火墙完全一致 |
| **客户端（Client）→ 启用** | **开启** | 需确保至少有 1 个带 UUID 的启用客户端；2–3 人使用时点 `+` 新增多个客户端并区分 Email |
| **客户端（Client）→ Flow** | **`xtls-rprx-vision`** | 配合 Reality 的标准流控参数 |
| **传输（Transmission）** | **`TCP`** | — |
| **安全（Security）** | **必须切换为 `Reality`** | **切勿停留在默认的“无（None）”！** |
| **Reality → uTLS** | **`chrome`** | — |
| **Reality → Dest（目标网站）** | `www.apple.com:443` 或 `www.microsoft.com:443` | 填支持 TLS 1.3 的主流大站（新加坡附近节点优选） |
| **Reality → Server Names（SNI）** | `www.apple.com` 或 `www.microsoft.com` | 与 Dest 域名一致，**不带 `:443`** |
| **Reality → 公钥 / 私钥** | 点击下方 **`Get New Cert`** 自动生成 | 确认 `Private Key` 与 `Public Key` 均有非空字符 |
| **Reality → ShortIds** | 确保非空 | 若为空，点生成按钮或填 8 位十六进制字符如 `a1b2c3d4` |

填写完毕点击最下方 **“创建”** 保存。

### 6.2 导出 v2rayN 节点链接并做肉眼自检
1. 回到 **入站列表**，点击刚建好的 `sg-test` 操作菜单 → 点击 **“导出链接”** 复制（如需单人二维码，点击该行**最左侧 `+` 号 / 小箭头**展开客户端子行即可看到）。
2. **肉眼检查复制出来的链接**，正确格式必须同时包含以下关键参数：
   ```text
   vless://<UUID>@127.0.0.1:8443?type=tcp&encryption=none&security=reality&pbk=<PUBLIC_KEY>&fp=chrome&sni=www.microsoft.com&sid=<SHORT_ID>&flow=xtls-rprx-vision#sg-test
   ```

> [!WARNING]
> **注意常见错误：**
> 1. **点“导出链接”弹窗里一片空白**：说明入站中缺必填项——点击“编辑”检查：客户端是否启用且有 UUID、`Private Key`/`Public Key` 是否点了 `Get New Cert`、`ShortIds` 与 `Dest/SNI` 是否为空。
> 2. **导出链接里出现 `security=none`（后续必导致延迟 `-1`）**：说明你忘记把 **安全（Security）** 切换成 **`Reality`** 并点 `Get New Cert` 保存！看到 `security=none` 务必回去编辑开启 `Reality` 后重新导出。
> 3. **新版 3X-UI 入站菜单里没有直接叫“二维码”的选项**：直接点 **“导出链接”** 即可拿 `vless://` 链接，或点该行最左侧的 **`+`** 展开子行查看单个客户端二维码。

---

## 七、导入 v2rayN 与全链路验收

### 7.1 导入 v2rayN 并修正服务器 IP（最关键一步！）
1. 打开本地电脑的 **v2rayN**（确保内置 Xray 内核已更新至支持 Reality 的较新版本）。
2. 在主界面直接按 **`Ctrl + V`**（或菜单：服务器 → 从剪贴板导入批量 URL）。
3. **双击刚导入的节点**，找到 **“地址（address）”** 栏：
   * 将 **`127.0.0.1`** 手动修改为你的新加坡服务器真实公网 IP：**`<SERVER_IP>`**；
   * 点击 **确定** 保存。

### 7.2 端到端 4 项必做验收
1. **v2rayN 真连接延迟测试**：右键节点 → **“测试服务器真连接延迟”**，看到正常毫秒数即打通。
2. **新加坡出口 IP 验证**：启用节点后，浏览器访问 `https://ipinfo.io/json`，确认返回的 `ip` 为 `<SERVER_IP>`、`country` 为 `SG`。
3. **管理后台零暴露验证**：**关掉第 5 步的本地 PowerShell SSH 隧道窗口**，在浏览器直接访问 `http://<SERVER_IP>:2053`，**必须无法打开/超时**。
4. **既有 Web 服务与资源回归**：
   * 浏览器打开原有 Web 站点 `http://<SERVER_IP>/`，确认正常返回页面；
   * 在服务器执行 `sudo docker stats --no-stream`，确认 `3xui_app` 内存占用平稳（通常 `< 80MB`，远低于 `256M` 上限）。

> [!WARNING]
> **注意常见错误：**
> 1. **导入后测试延迟一直是 `-1`（第一高频坑）**：因为我们是通过 `http://127.0.0.1:2053` 打开面板的，3X-UI 导出的链接会自动把 `@` 后面的地址写成 **`127.0.0.1`**！导入 v2rayN 后**一定要双击改成 `<SERVER_IP>`**。
> 2. **本地开着其他 TUN 代理时排查端口被误导**：如果 Windows 当前运行了其他 TUN 虚拟网卡（如 `singbox_tun`），本地执行 `Test-NetConnection -Port 8443` 可能被虚拟网卡直接接管返回假 `True`。真实排查请使用下节的 `curl -vk --connect-to` 或服务器本机自测。
> 3. **对“真连接延迟”的正常预期**：中国华南（如深圳）直连新加坡节点，v2rayN 的 **“真连接延迟”在 `90–170ms`** 属完全正常的良好范围——它测的是“本地 → 新加坡 Reality 握手 → 新加坡请求境外测试接口 → 返回本地”的完整应用层往返时间，而非裸 ICMP Ping。
> 4. **避免泄露敏感节点信息**：切勿把包含真实 IP、UUID 和公钥的 `vless://` 链接直接发到公开群聊或代码仓库；如不慎外泄，可在后台编辑该客户端重新生成 UUID。

---

## 八、日常运维、排错速查与附录

### 8.1 日常按需启停（强烈建议闲置时停用）
以下命令仅控制 `3xui_app`，**不会影响同机任何 Web 容器**：

```bash
# 不需要跑测时停用（停止监听 8443 代理流量）
sudo docker stop 3xui_app

# 需要测试时一键拉起
sudo docker start 3xui_app
```

### 8.2 忘记后台密码重置 & 以后再次进入后台
* **以后进后台增删测试人**：重新在本地 PowerShell 跑 `ssh -L 2053:127.0.0.1:2053 ubuntu@<SERVER_IP>` → 访问 `http://127.0.0.1:2053/` → 操作完关掉 PowerShell 窗口。
* **忘记后台账号密码**：在服务器终端执行 `sudo docker exec -it 3xui_app x-ui` 按菜单重置。

### 8.3 节点延迟 `-1` 黄金 3 条排错命令
若已确认 v2rayN 里 IP 改对了且链接含 `security=reality`，仍出现 `-1`，在服务器终端运行：

```bash
# 1. 看 3x-ui / Xray 容器日志有无启动或配置报错
sudo docker logs --tail 30 3xui_app

# 2. 检查系统内部 UFW 防火墙是否意外拦截了 8443
sudo ufw status

# 3. 在服务器本机自测 8443 的 Reality TLS 握手（排除腾讯云外层防火墙影响）
curl -vk --connect-to www.microsoft.com:443:127.0.0.1:8443 --max-time 5 -I https://www.microsoft.com/ 2>&1 | head -n 25
```
* **本机自测成功、外部连接超时** → 100% 是腾讯云控制台防火墙（或 UFW）未正确放通 `TCP 8443`。
* **本机自测也失败** → 看第 1 条日志，通常为 Reality 参数填错（如 Dest 漏写 `:443` 或未生成密钥）。

### 8.4 一键无残留卸载回滚（不影响 Web）
```bash
cd /opt/3x-ui && sudo docker compose down
sudo rm -rf /opt/3x-ui
```
随后在腾讯云控制台防火墙删除 `TCP 8443` 规则即可彻底还原。

---

### 附录 A：零服务端安装的轻量开发调试法（`ssh -D`）
如果某次仅需在本机命令行（`curl` / Python / Node）或浏览器临时调海外 API，可以保持 `3xui_app` 处于停止状态，直接在本地 PowerShell 运行：

```powershell
ssh -D 1080 -C -N ubuntu@<SERVER_IP>
```
随后即可直接使用本地 SOCKS5 入口 `127.0.0.1:1080`（在 v2rayN 中添加一个无密码的本地 SOCKS 服务器指向 `127.0.0.1:1080`，或命令行加 `--socks5-hostname 127.0.0.1:1080`），测完关掉窗口即彻底断开，服务器零常驻代理进程。

### 附录 B：合规与低风控边界提醒
* 国内实名云厂商（腾讯云 / 阿里云）的服务条款限制未经批准的跨境代理用途；本方案仅供个人/小团队低流量开发测试使用。
* 保持良好习惯：**后台不暴露公网、不对外共享、不长时间满带宽下载/刷视频、闲置时 `docker stop 3xui_app`**；未来正式上线的商业网站或高并发业务应与测试环境分机隔离。

---

## 九、同机多服务监控与本地一键快捷脚本

### 9.1 如何区分 Web 与 VPN 各自的 CPU 和流量
腾讯云控制台的监控属于**整机（宿主机）总和视图**，无法按单个容器拆分。建议按以下两种方式精确查看：
* **按容器对比 CPU / 内存 / 累计网络流量**：执行 `docker stats`（或运行同目录的 `03_一键查看_容器CPU与流量监控.bat`），直接对比各 Web 容器与 `3xui_app` 的 `CPU %`、`MEM USAGE` 与 `NET I/O`。
* **按 VPN 用户查看精准历史流量**：通过隧道进入 **3X-UI 网页后台**，在入站列表直接查看每个客户端的上行/下行累计流量。

### 9.2 同目录配套的一键执行脚本清单
以下 5 个 Windows 批处理脚本已配套生成在本文档同级目录中，可直接双击运行（换新服务器时，仅需右键编辑 `01` 脚本顶部的 `SERVER_IP`）：

| 脚本文件名 | 用途说明 |
| :--- | :--- |
| `01_首次配置_SSH免密与别名.bat` | **首次必跑一次**：自动生成 SSH 密钥、推送公钥到服务器、配置 `docker` 免 `sudo`，并写入本地快捷别名 `sg` |
| `02_一键打开_3xui后台.bat` | 自动免密建 `127.0.0.1:2053` 加密隧道并弹出浏览器打开后台；关闭黑框即自动断开 |
| `03_一键查看_容器CPU与流量监控.bat` | 一键查看宿主机内存、各容器独立 CPU/内存/累计流量（支持 `[R]` 刷新或 `[L]` 实时动态监控） |
| `04_一键启停_3xui容器.bat` | 交互菜单一键启动/停止/重启 `3xui_app`、查看日志或进入 `x-ui` 重置账密菜单（不影响 Web） |
| `05_一键直连_服务器终端.bat` | 双击直接免密打开服务器 SSH 终端（等效在 PowerShell 敲 `ssh sg`） |

