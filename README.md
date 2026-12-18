# Ansible Core 2.11.12 ARM64 离线安装包构建

此仓库通过 GitHub Actions 下载 **Python 3.6 / Linux ARM64 (aarch64)** 对应的 wheel 文件，并生成可下载的 ZIP 构建产物。

> 重要：Ansible Core 2.11 已停止维护。此方案用于旧环境兼容，不建议长期暴露在不可信网络中。
> 构建过程采用 wheel-only 策略：如果某个依赖没有匹配的 ARM64 wheel，构建会失败，而不是悄悄下载 x86_64 包或留下需要现场编译的源码包。

## 使用方法

1. 在 GitHub 创建一个新仓库，例如 `ansible-offline-arm64`。
2. 将本仓库中的所有文件上传到该仓库，保留 `.github/workflows/build.yml` 路径。
3. 打开仓库的 **Actions** 页面。
4. 选择 **Build Ansible Core 2.11.12 offline bundle**。
5. 点击 **Run workflow**。
6. 等待任务成功后，进入该次运行页面底部的 **Artifacts**，下载 `ansible-offline-arm64`。
7. 将下载的 ZIP 传到 KylinSec OS 3 服务器。

## 目标环境

- Linux ARM64 / aarch64
- Python 3.6（目标机截图显示 3.6.8）
- Ansible Core 2.11.12
- 安装到 `/opt/ansible` 独立虚拟环境，不覆盖系统 Python

## 服务器离线安装

将 ZIP 上传到服务器后：

```bash
cd /opt
unzip ansible-offline-arm64.zip
cd ansible-offline-arm64
chmod +x install.sh verify.sh
./install.sh
```

如果服务器没有 `unzip`，可在有解压工具的电脑上解压后再上传目录，或使用：

```bash
python3 -m zipfile -e ansible-offline-arm64.zip /opt/ansible-offline-arm64
```

安装完成后验证：

```bash
/opt/ansible/venv/bin/ansible --version
/opt/ansible/venv/bin/ansible localhost -i localhost, -c local -m ping
```

## 重要检查

安装前请确认：

```bash
uname -m
python3 --version
python3 -m venv --help
```

`uname -m` 应为 `aarch64`。如果不是，不能使用本 ARM64 包。

如果 `python3 -m venv` 不可用，需先从 KylinSec OS 3 安装介质或本地 RPM 仓库补齐 Python venv/ensurepip 组件。
