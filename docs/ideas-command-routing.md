# 想法：跨 Project 的命令路由约定

## 背景

当前 `start.sh` 接收一个字符串，直接透传给 Claude Code 作为 prompt：

```bash
./start.sh "做某件事"
```

如果要在某个具体的 project 里执行任务，需要手动 `cd` 到那个 project 目录。

## 讨论结论

**不需要为 Claude 定义命令约定**——Claude Code 理解自然语言，像 `task@lark_bot:` 这样的前缀不会让它更理解，自然语言已经足够。

约定有意义的前提是**有程序（脚本）需要解析它**。

## 可行的优化方向

在 `start.sh` 里加路由逻辑，让前缀真正驱动行为：

```bash
# 支持 task@<project>: 语法 → 自动路由到对应 project
if [[ "$1" =~ ^task@([^:]+):(.*) ]]; then
    PROJECT="${BASH_REMATCH[1]}"
    TASK="${BASH_REMATCH[2]}"
    exec "$PROJECT_DIR/projects/$PROJECT/start.sh" "$TASK"
fi

# 支持 project@<name>: 语法 → 新建 project 再执行
if [[ "$1" =~ ^project@([^:]+):(.*) ]]; then
    NAME="${BASH_REMATCH[1]}"
    DESC="${BASH_REMATCH[2]}"
    "$PROJECT_DIR/bin/new_project.sh" "$NAME"
    exec "$PROJECT_DIR/projects/$NAME/start.sh" "$DESC"
fi
```

这样用法就变成：

```bash
# 在根目录统一调度，无需手动 cd
./start.sh "task@lark_bot: 实现消息推送功能"
./start.sh "project@data-pipeline: 处理日志聚合的 pipeline"
```

## 优先级

低。当前自然语言已够用，这个优化适合在管理多个 project 时感到 cd 繁琐时再做。
