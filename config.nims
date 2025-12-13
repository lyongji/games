### 通用设置
#switch "path","../../imguin/src"
switch "hint","User:off"
switch "hint","Name:off"
switch "hint","XDeclaredButNotUsed:off"
switch "warning","HoleEnumConv:off"

# switch "app","gui" # 隐藏后台窗口

#switch "passC","-std=c++17"

#const LTO = true # 进一步减少代码大小
const LTO = false

#include "version.nims"

# 选择编译器
var TC = "gcc"         # 可用
#var TC = "clang"       # 可用
#var TC = "vcc"         # 部分示例会出错
#var TC = "zigcc"       # zig  0.14.0: 不可用
                        # 参考 https://github.com/enthus1ast/zigcc
                        # 不可用：glfw_opengl3_filedialog,imnodes,knobs ...


### 本地设置
# switch "app","gui" # 隐藏后台窗口

#---------------------------------------
# 选择静态链接或动态链接
#---------------------------------------
when defined(windows):
  const STATIC_LINK_GLFW = false   # true: 当前不支持
  const STATIC_LINK_CC = true      # true: 包含 libstd++ 或 libc
  if TC == "vcc":
    switch "passL","-LE:/code/nim/glfw/lib-mingw-w64" # 添加 glfw 库路径
    switch "passL","d3d9.lib kernel32.lib user32.lib gdi32.lib winspool.lib"
    switch "passL","comdlg32.lib advapi32.lib shell32.lib ole32.lib oleaut32.lib"
    switch "passL","uuid.lib odbc32.lib odbccp32.lib"
    switch "passL","imm32.lib"
  else:
    switch "passL","-lgdi32 -limm32 -lcomdlg32 -luser32 -lshell32"
else: # Linux 系统
  const STATIC_LINK_GLFW = false
  const STATIC_LINK_CC= false

#
when STATIC_LINK_GLFW: # GLFW 静态链接
  switch "define","glfwStaticLib"
else: # 动态链接
  when defined(windows):
    if TC == "vcc":
      discard
    else:
      switch "passL","-LE:/code/nim/glfw/lib-mingw-w64" # 指定 MinGW 库文件夹
      switch "passL","-lglfw3"
      switch "define", "glfwDLL"
      #switch "define","cimguiDLL"
  else:
    switch "passL","-lglfw"
    switch "passL","-lX11"

when STATIC_LINK_CC: # gcc 静态链接
  case TC
    of "vcc":
      discard
    else:
      switch "passC", "-static"
      switch "passL", "-static "


### 结尾设置
# 设置编译器选项
case TC
  of "vcc" , "clang_cl":
    switch "define","lto"
  else:
    if "" == findExe(TC): # 如果 TC 不在 PATH 中，则使用 GCC 作为默认编译器
      echo "#### 设置 cc = ",TC
      TC = "gcc"
    if "" == findExe(TC): # 如果 gcc 不存在，尝试 clang
      TC = "clang"
      echo "#### 设置 cc = ",TC

# 进一步减少代码大小
when false:
  #switch "mm","arc" # nim-1.6.8 或更高版本
  switch "gc", "arc"
  switch "define", "useMalloc"
  switch "define", "noSignalHandler"
  #switch "panics","on"

#switch "verbosity","1"

proc commonOpt() = # 用于 gcc 和 clang
#  switch "passL", "-s" # 从 elf 文件中移除调试信息
  switch "passC", "-ffunction-sections"
  switch "passC", "-fdata-sections"
  switch "passL", "-Wl,--gc-sections"

#const NIMCACHE = ".nimcache_" & TC
switch "nimcache", ".nimcache"

case TC
  of "gcc":
    commonOpt()
    switch "cc",TC
  of "clang":
    switch "cc.exe","clang"
    switch "cc.linkerexe","clang"
    switch "cc",TC
  of "zigcc":
    # 首先执行: nimble install zigcc
    switch "cc","clang"
    var ext = ""
    when defined(windows):
      ext = ".cmd"
      switch "passL","-Wl,--subsystem,windows"
      switch "passL","-Lc:/drvdx/msys64/mingw64/lib" # 指定 MinGW 库
      switch "passL","-LE:/code/nim/glfw/lib-mingw-w64" # 添加 glfw 库路径
    switch "clang.exe","zigcc" & ext
    switch "clang.linkerexe","zigcpp" & ext
    switch "passL","-lgcc_s"
  of "vcc":
    switch "cc",TC
    switch "passL","/Zc:strictStrings-" # 消除 C++ 的 C2440 错误。注意：TODO
    switch "passC","/MP /EHsc"

when LTO: # 这些选项会减慢链接时间但能减少代码大小
  switch "define", "lto"

echo "#### [ ", TC, " ] 编译器 ####"


