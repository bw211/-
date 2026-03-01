#!/bin/bash
#脚本名称：init_server.sh
#功能：linx服务器初始化(运维标准化配置)
#作者：小白学习者
#日期：2026-02-27
#-----------全局变量---------
#日志路径
LOG_FILE="/var/log/init_server.log"
OPS_USER="opsuser"

# 函数1 检查是否为root用户
 check_root() {
if [ "$(id -u)" -ne 0 ]; then
	echo "不可以执行这个代码！UID为$(id -u)"
	exit 1
	fi
	log  "验证通过：是root用户"
	
}

# 函数2 日志记录函数
log() {
 local message="$1"
 local log_time=$(date +'%Y-%m-%d %H:%M:%S')
 local log_content="[$log_time] $message "
echo "$log_content"  | tee -a "$LOG_FILE"

}

#函数3 更新系统
updata_system() {
	log "开始更新centOS系统软件包"
	if commond -v yum &> /dev/null; then
	yum update -y
	log "系统更新完成"
else
	log "错误"
	
fi
}

#函数4 创建用户 

create_user() {
	log "开始创建用户: $OPS_USER..."
	if id "$OPS_USER" &> /dev/null; then
	log "用户：$(OPS_USER)已经存在"
	else
	useradd -m "$OPS_USER"
	local ops_password=$(openssl rand -hex 12)
	echo "$OPS_USER:$ops_password" | chpasswd
	log "运维用户$OPS_USER 创建成功"
	log "临时密码：$ops_password"
	fi
}
 
#函数5 安装基础软件
 install_base_packages() {
local base_packages="vim curl net-tools bash-completion tree lsof"
for pkg in $base_packages;do
	if ! rpm -q "$pkg" &> /dev/null; then
	yum install -y "$pkg"
	log "成功安装软件包：$pkg"
	else
	log "软件包已经安装,跳过"
	fi
done

}

#函数6 配置ssh
configure_ssh() {
:
}

#函数7 配置防火墙
configure_firewall() {
:
}

#函数8 配置时间同步
configure_ntp() {
:
}

#函数9 创建目录
create_dirs() {
	local dir_list=("/scripts:755" "/data:755" "/backup:700")
	local dir_owner="root:root"
	log "开始创建标准化目录.共${#dir_list[@]}"
	for dir_item in "${dir_list[@]}"; do
	local dir_path=$(echo "$dir_item" | cut -d ':' -f 1 )
	local dir_perm=$(echo "$dir_item" | cut -d ':' -f 2)
#检查目录
	if [ -d "$dir_path" ];then
	log "目录$dir_path已存在，跳过创建"
	chmod "$dir_perm" "$dir_path"
	chown "$dir_owner" "$dir_path"
else
	mkdir -p "$dir_path"
	chmod "$dir_perm" "$dir_path"
	chwon "$dir_owner" "$dir_path"
	log "成功创建:$dir_path (权限:$dir_perm 所属:$dir_owner)"
fi
done
log "目录列表"
	for dir_item in "${dir_item[@]}"; do
	local dir_path=$(echo "$dir_item" | cut -d ':' -f 1)
	log " - $dir_path (权限:$(stat -c %a $dir_path))"
	done
	
}
#函数10：输出配置报告
print_report() {
#1.报告头部
log "======================================="
log "服务器初始化配置报告($(date '+%Y-%m-%d %H-%M-%S'))"
#2.系统基础信息
log "-操作系统：$(cat /etc/redhat-release 2>/dev/null || echo "未知")"
log "-内核版本: $(uname -r)"
log "主机名:$(hostname)"
log "当前时间:$(date '+%Y-%m-%d:%H-%M-%S')"
#最后尾部
log "---------------------------"
log "报告输出完成"

}

#函数11：主函数 （调用函数）
main() {
	check_root
	log
	updata_system
	create_user
	install_base_packages
	configure_ssh
	configure_firewall
	configure_ntp
	create_dirs
	print_report
	
}
 main



