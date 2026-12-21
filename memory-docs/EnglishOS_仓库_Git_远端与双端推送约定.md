---
name: EnglishOS 仓库 Git 远端与双端推送约定
description: 在 EnglishOS 仓库提交或推送代码;为个人项目配置 GitHub Gitee 双远端;排查 Gitee 推送分支映射失败
metadata:
  type: project
  category: project_environment_configuration
  source: auto
  keywords: EnglishOS Git 远端, main 映射 master, git ls-remote 探测
---

EnglishOS 工程（/Users/xuexin/Documents/study/project/EnglishOS）自 2026-12-19 起纳入 Git，本地分支 main。EnglishOS Git 远端有两个：origin 指向 GitHub 私有仓库 git@github.com:Zhangxx1119/EnglishOS.git，gitee 指向 Gitee 私有仓库 git@gitee.com:zhang-xuezx/EnglishOS.git；Gitee 侧只有 master 分支，推送需把 main 映射 master，GitHub 侧直接推 main。仓库内提交身份单独覆盖为个人仓库既有的姓名与邮箱，机器全局 git 身份是另一套，不要改动全局配置。vendored GRDB 与内置 B01 课包二进制随仓库整体入库且未使用 LFS；构建产物忽略范围含 DerivedData、build、.build、.swiftpm、Tools/out、__pycache__ 与 xcuserstate。推送复用 ~/.ssh/config 中按主机配置的 GitHub 与 Gitee 专用密钥，无需另配凭据；判断远端仓库是否已存在用 git ls-remote 探测，匿名 GitHub REST 列举仓库会被限流。

## 来源
- EnglishOS 代码纳入 Git 并推送 GitHub 与 Gitee 双远端
