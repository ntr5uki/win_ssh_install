# Windows SSH 管理脚本

这是一个用于在Windows系统上管理SSH服务的PowerShell脚本和批处理文件。

## 功能特性

- ✅ 检测SSH服务安装状态和运行状态
- ✅ 自动安装OpenSSH服务器和客户端
- ✅ 启动/停止SSH服务
- ✅ 配置SSH端口并自动更新防火墙规则
- ✅ 自动备份配置文件
- ✅ 友好的中文界面

## 文件说明

- `ssh_manager_en.ps1` - 主要的PowerShell脚本，包含所有功能（英文界面，无编码问题）⭐ **核心文件**
- `ssh_manager.bat` - 批处理文件，提供图形化菜单界面（英文界面）⭐ **推荐使用**
- `ssh_manager_cn.bat` - 简化版批处理文件（英文界面，更简洁）
- `README.md` - 使用说明文档

## 编码问题解决方案

✅ **已解决编码问题**：
- 使用纯英文PowerShell脚本 `ssh_manager_en.ps1`，避免中文编码导致的语法错误
- 批处理文件使用英文界面，兼容性最佳
- 所有功能保持完整，只是界面语言改为英文

## 使用方法

### 方法一：使用批处理文件（推荐新手）

**选择批处理文件：**
- `ssh_manager.bat` - 英文界面，兼容性最好（推荐）
- `ssh_manager_cn.bat` - 简化版英文界面

**使用步骤：**
1. 右键点击批处理文件（如 `ssh_manager.bat`）
2. 选择"以管理员身份运行"
3. 根据菜单提示选择相应操作

### 方法二：直接使用PowerShell脚本

以管理员身份打开PowerShell，然后执行：

```powershell
# 检查SSH服务状态
.\ssh_manager_en.ps1 -Action check

# 安装SSH服务
.\ssh_manager_en.ps1 -Action install

# 启动SSH服务
.\ssh_manager_en.ps1 -Action start

# 停止SSH服务
.\ssh_manager_en.ps1 -Action stop

# 配置SSH端口（例如改为2222）
.\ssh_manager_en.ps1 -Action config -Port 2222

# 显示帮助信息
.\ssh_manager_en.ps1 -Action help
```

## 详细功能说明

### 1. 检查SSH服务状态 (check)
- 检查OpenSSH客户端和服务器的安装状态
- 显示SSH服务的运行状态和启动类型
- 显示当前配置的SSH端口

### 2. 安装SSH服务 (install)
- 自动安装OpenSSH客户端和服务器
- 启动SSH服务并设置为自动启动
- 自动添加防火墙规则允许SSH连接

### 3. 启动SSH服务 (start)
- 启动SSH服务
- 设置服务为自动启动

### 4. 停止SSH服务 (stop)
- 停止SSH服务
- 设置服务为手动启动

### 5. 配置SSH端口 (config)
- 修改SSH服务端口
- 自动备份原配置文件
- 更新防火墙规则允许新端口
- 重启SSH服务应用新配置

## 系统要求

- Windows 10 版本 1809 或更高版本
- Windows Server 2019 或更高版本
- 管理员权限

## 注意事项

1. **管理员权限**：所有操作都需要管理员权限
2. **防火墙**：脚本会自动管理防火墙规则
3. **配置备份**：修改端口时会自动备份原配置文件
4. **服务重启**：修改端口后会自动重启SSH服务

## 常见问题

### Q: 执行脚本时提示"无法加载文件，因为在此系统上禁止运行脚本"
A: 这是PowerShell执行策略限制。可以：
1. 使用批处理文件 `ssh_manager.bat`（推荐）
2. 或者临时修改执行策略：
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

### Q: SSH服务安装失败
A: 请确保：
1. 以管理员身份运行
2. 系统版本支持OpenSSH
3. 网络连接正常

### Q: 无法连接到SSH服务
A: 请检查：
1. SSH服务是否正在运行
2. 防火墙是否允许SSH端口
3. 网络连接是否正常
4. 用户账户是否有SSH登录权限

## 安全建议

1. **修改默认端口**：建议将SSH端口从默认的22改为其他端口
2. **强密码**：确保用户账户使用强密码
3. **密钥认证**：考虑使用SSH密钥而不是密码认证
4. **防火墙**：只允许必要的IP地址访问SSH端口

## 许可证

此脚本仅供学习和个人使用。使用时请遵守相关法律法规。
