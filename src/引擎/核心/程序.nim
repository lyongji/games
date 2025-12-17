import raylib
import std/logging
# 设置日志系统
var consoleLog = newConsoleLogger(fmtStr="[$time] - $levelname: ")
# var fileLog = newFileLogger("game.log", levelThreshold=lvlInfo)
addHandler(consoleLog)
# addHandler(fileLog)


type 
  T配置 = ref object
    运行中: bool
  T游戏程序 = ref object
    运行中: bool
    配置: T配置

proc 新建配置*(配置:T配置):bool =
  debug "加载游戏配置"
  return true

proc 初始化(程序: T游戏程序):bool =
  debug "开始初始化程序"
  程序.运行中 = true
  程序.配置 = T配置()
  if not 程序.配置.新建配置():
    error "初始化配置失败"
    return false

  info "程序初始化成功"
  return true


proc 事件(程序: T游戏程序) =
  debug "处理游戏事件"

proc 更新(程序: T游戏程序) =
  debug "更新游戏状态"

proc 渲染(程序: T游戏程序) =
  debug "渲染游戏画面"

proc 退出(程序: T游戏程序) =
  debug "开始退出游戏程序"
  程序.运行中 = false
  info "程序退出"

proc 运行*(程序: T游戏程序) =
  debug "开始运行游戏程序"

  if not 初始化(程序): error "初始化失败"

  while 程序.运行中:
    事件(程序)
    更新(程序)
    渲染(程序)

  退出(程序)



when isMainModule:
  var 程序 = T游戏程序()
  运行(程序)
