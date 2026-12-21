---
name: EnglishOS 导航先刷新状态再切页面栈的时序约定
description: 给 EnglishOS 新增页面或改导航逻辑;排查 EnglishOS 页面数据不刷新或卡加载态;调整 EnglishOS 状态层与视图绑定
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: 状态层页面栈, 出现回调时序, Published 首帧空值
---

EnglishOS 应用层用单一 AppStore（ObservableObject）同时持有页面栈与各页面所需的 @Published 数据，约定是导航方法必须在把新页面追加进页面栈之前先调用页面出现回调刷新该页数据；若顺序颠倒，SwiftUI 会先用尚未更新的 @Published 值渲染新页面，导致学习报告页在数据其实已算完（调试确认报告对象非空且 store 为同一实例）的情况下永久停在 ProgressView 加载态。同一约定适用于返回与前进：出栈后也要让目标页数据就绪再切换当前页，且不要在出栈动画事务里刷新状态，否则动画帧会放大状态与视图的错位。该缺陷在 App/AppStore.swift 的导航、返回、前进三个方法中按「先刷新后切栈」修复，修复后 Release 产物进入报告页即渲染分项表现行、有效样本说明与证据抽屉。排查同类问题时，先打印视图 body 读到的状态与 store 的对象标识，再对比刷新回调完成时的状态，可区分是数据没算出来还是渲染时序问题。

## 来源
- EnglishOS 离线英语学习应用核心工程搭建与内容包生成
