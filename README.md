# Compiling-Principles-Course-Experiment
# Cool语言栈数据结构实现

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
