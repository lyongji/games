import std/logging

var consoleLog = newConsoleLogger()
var fileLog = newFileLogger("errors.log", levelThreshold=lvlError)
var rollingLog = newRollingFileLogger("rolling.log")

addHandler(consoleLog)
addHandler(fileLog)
addHandler(rollingLog)

var logger = newConsoleLogger(fmtStr="[$time] - $levelname: ")
logger.log(lvlInfo, "this is a message")
# Output: [19:50:13] - INFO: this is a message

# 各种级别的日志示例
debug "这是调试信息，用于开发调试"
info "这是一般信息，记录程序正常运行状态"
notice "这是通知信息，提醒重要事件"
warn "这是警告信息，表示可能存在问题"
error "这是错误信息，记录错误情况"
fatal "这是致命错误信息，表示严重错误"

import strformat
# 带参数的日志示例
let userId = 12345
let action = "login"
info fmt"用户 {userId} 执行了 {action} 操作"  # 使用 fmt 宏
import strutils
info "用户 $1 执行了 $2 操作" % [$userId, action] # 使用 % 格式化字符串

# 使用特定日志记录器记录
consoleLog.log(lvlInfo, "这条信息只会显示在控制台")
fileLog.log(lvlError, "这条错误只会记录在文件中")
rollingLog.log(lvlInfo, "这条信息会记录在滚动日志文件中")

# 条件日志记录
let success = true
if success:
  info "操作成功完成"
else:
  error "操作失败"
