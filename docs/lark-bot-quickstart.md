# 飞书机器人 Quickstart

本指南帮助你从零搭建飞书机器人，通过 WebSocket 长连接接收消息并回传结果。全程无需公网服务器。

---

## 前置条件

- Python ≥ 3.10
- [uv](https://docs.astral.sh/uv/) (推荐) 或 pip
- 能访问公网的机器（不需要公网 IP）

---

## 第一步：注册飞书企业账号

1. 打开 [飞书官网](https://www.feishu.cn/)，点击「免费使用」
2. 使用手机号注册，创建一个企业/团队（免费，100 人以内无费用）
3. 下载飞书 App（手机或桌面端）并登录

---

## 第二步：创建飞书自建应用

1. 打开 [飞书开放平台](https://open.feishu.cn/)，用你的飞书账号登录
2. 点击「创建应用」→「创建自建应用」
3. 填写应用名称（如 `My Agent Bot`）和描述，点击「创建」

### 2.1 启用机器人能力

1. 进入应用详情页 → 左侧菜单「添加应用能力」
2. 找到「机器人」，点击「添加」

### 2.2 配置权限

1. 左侧菜单 →「权限管理」
2. 搜索并开通以下权限：
   - `im:message` — 获取与发送单聊、群组消息
   - `im:message.receive_v1` — 接收消息事件

### 2.3 配置事件订阅

1. 左侧菜单 →「事件订阅」
2. 订阅方式选择「使用长连接接收事件」（不是 Webhook）
3. 添加事件：`im.message.receive_v1`（接收消息）

### 2.4 获取凭证

1. 左侧菜单 →「凭证与基础信息」
2. 记录下：
   - **App ID** (`cli_xxxx...`)
   - **App Secret** (`xxxx...`)

### 2.5 发布应用

1. 左侧菜单 →「版本管理与发布」
2. 创建版本 → 填写更新说明 → 提交发布
3. 如果你是企业管理员，直接审批通过即可
4. 发布后，应用即可在飞书中使用

---

## 第三步：配置环境变量

```bash
cd projects/lark_bot
cp .env.example .env
```

编辑 `.env`，填入你的凭证：

```
LARK_APP_ID=cli_xxxxxxxxxxxx
LARK_APP_SECRET=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TASK_COMMAND=echo
```

**TASK_COMMAND 说明：**

| 值 | 效果 |
|---|---|
| `echo` | 默认，原样返回消息（测试用） |
| `./start.sh` | 将消息作为任务传给 Claude Code 执行 |
| 任意可执行文件 | 以消息内容作为第一个参数调用 |

---

## 第四步：安装依赖并启动

**使用 uv（推荐）：**

```bash
cd projects/lark_bot
uv run bot.py
```

uv 会自动创建虚拟环境并安装依赖。

**使用 pip：**

```bash
cd projects/lark_bot
python -m venv .venv
source .venv/bin/activate
pip install lark-oapi
python bot.py
```

启动成功后你会看到：

```
INFO  Starting Lark bot (WebSocket mode)...
INFO  Task command: echo
```

---

## 第五步：测试

1. 打开飞书 App
2. 搜索你创建的机器人名称（如 `My Agent Bot`）
3. 向机器人发送一条消息，如 `hello`
4. 机器人应回复 `⏳ Processing...`，然后返回结果

---

## 常见问题

### Q: 启动报错 `LARK_APP_ID and LARK_APP_SECRET must be set`

检查 `.env` 文件是否正确配置。如果不使用 `.env` 文件，直接 export 环境变量：

```bash
export LARK_APP_ID=cli_xxxx
export LARK_APP_SECRET=xxxx
uv run bot.py
```

### Q: 机器人收不到消息

1. 确认应用已发布且审批通过
2. 确认已添加「机器人」能力
3. 确认事件订阅已添加 `im.message.receive_v1` 且选择了「长连接」模式
4. 确认权限 `im:message` 已开通

### Q: 回复消息失败 (code != 0)

检查权限是否包含 `im:message`。如果是群聊，机器人需要先被拉入群才能回复。

### Q: 如何在 Docker 中运行？

```bash
cd projects/lark_bot
docker run --rm -it \
  -e LARK_APP_ID=cli_xxxx \
  -e LARK_APP_SECRET=xxxx \
  -v "$(pwd):/app" \
  -w /app \
  python:3.12-slim \
  bash -c "pip install lark-oapi && python bot.py"
```

---

## 架构

```
用户 (飞书 App)
    ↓ 发消息给机器人
飞书开放平台 (WebSocket 长连接)
    ↓ 推送事件
bot.py (本地运行)
    ├── 解析消息文本
    ├── 调用 TASK_COMMAND 执行任务
    └── 通过飞书 API 回复结果
```

- **WebSocket 长连接**：SDK 自动维护，无需公网 IP
- **任务执行**：在子线程中运行，不阻塞消息接收
- **消息回复**：使用 reply API 回复原消息，保持对话上下文
