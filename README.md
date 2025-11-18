# Compiling-Principles-Course-Experiment
一 、 # Cool语言栈数据结构实现

## 项目描述

本项目使用Cool语言（Classroom Object-Oriented Language）实现了一个完整的栈数据结构。栈是一种后进先出（LIFO）的数据结构，本实现包含了栈的基本操作。

## 功能特性

- `push(item)` - 将元素压入栈顶
- `pop()` - 移除并返回栈顶元素（空栈时报错）
- `peek()` - 返回栈顶元素但不移除
- `isEmpty()` - 检查栈是否为空
- `print()` - 打印栈内所有元素（调试用）

## 如何运行

### 前提条件

需要安装Cool语言编译器（如`coolc`）和运行时环境。

### 运行步骤

1. 将代码保存为`stack.cl`文件
2. 使用Cool编译器编译：
   ```bash
   coolc stack.cl
运行生成的可执行文件：

bash
cool stack
预期输出
程序将执行一系列测试操作，输出如下：

text
栈是否为空: true
压入元素: 10, 20, 30
Stack: [30, 20, 10]
栈顶元素: 30
弹出元素: 30
弹出后的栈: Stack: [20, 10]
继续弹出两个元素
栈是否为空: true

二 、 #PA3语法分析器实现说明

## 一、工程概述
本工作完成了 COOL 语言的语法分析器（parser），使用 **Bison**（生成 C++ 解析器）将词法分析器输出的 token 流转换为抽象语法树（AST）。  
`cool.y` 为本次作业关键文件（已包含语法规则与语义动作）。其余辅助源文件（如 `cool-tree.cc`、`utilities.cc` 等）使用课程提供的标准实现。

---

## 二、主要实现内容
1. **语法规则**：实现了 COOL 语言的全部核心语法，包括但不限于：
   - 类定义、继承 (`class ... inherits ... { ... }`)
   - 特征（方法、属性）定义
   - 表达式：赋值、算术、比较、布尔、取反、isvoid、new、方法动态/静态调用、if/then/else、while/loop/pool、case/of/esac、let（单/多绑定）、块表达式 `{ ... }` 等
2. **语义动作**：在每条规则中构建对应的 AST 节点，调用 `cool-tree.h` 中的构造函数（如 `class_()`、`method()`、`attr()`、`plus()` 等）。
3. **运算优先级**：使用 `%left`/%right/%nonassoc 等指令声明运算优先级与结合性，确保表达式优先级正确解析。
4. **错误恢复**：在 `class`、`feature`、表达式的关键位置添加 `error` 分支（例如 `class: ... | error ';'`），在遇到语法错误时可以跳过并继续解析，尽可能生成占位 AST 以便收集更多错误并输出行号信息。
5. **位置/行号管理**：通过 `@$`、`@n` 以及 `SET_NODELOC` 宏（设置 `node_lineno`）来为 AST 节点设置位置，以利于后续语义分析阶段给出精确的错误报告。

---

## 三、关键设计决策与注意事项
- **let 多绑定**：COOL 规范要求 `let x:T <- e, y:U <- f in body` 应被解析为嵌套的 let：`let(x,T,e, let(y,U,f, body))`。在 `cool.y` 中为简洁性给出了 `let_binding_list` 的语法，语义动作需要将列表转换为嵌套的 `let()` 调用。你可以在 `cool.y` 中直接用循环或递归构造嵌套 let（示例见下）。
- **方法调用**：支持三种调用形式：
  - `expr . id ( args )`（动态分派）
  - `expr @ Type . id ( args )`（静态分派）
  - `id ( args )`（隐式 `self` 调用）
- **错误恢复策略**：优先在顶层（class 与 feature）添加 `error` 分支，保证编译器在遇到常见拼写/缺失符号类错误时仍能继续解析其余文件结构，输出更多错误信息以帮助调试。
- **与 course-provided 工具兼容**：遵循作业说明中 `cool-tree.h` 中的构造函数签名与命名约定；若你在本地实现有所不同，请在 `cool.y` 中相应替换函数名。

---

## 四、如何编译与测试
假设你在作业目录（PA3）中并已放置 `cool.y`：

```bash
# 链接官方 lexer（如果需要）
ln -s /usr/class/bin/lexer .

# 生成 parser 并编译
make parser

# 测试（使用官方 lexer 或你的 lexer）
./lexer good.cl | ./parser      # 输出 AST（或 parser 的错误信息）
./myparser good.cl              # 如果你做了 myparser wrapper
make dotest                     # 如果 Makefile 提供了 dotest 目标


