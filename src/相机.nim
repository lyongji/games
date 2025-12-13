import raylib,rcamera,raymath
import math

  # Camera3D* {.importc, header: "raylib.h", completeStruct, bycopy.} = object ## 相机，定义3D空间中的位置/方向
  #   position*: Vector3 ## 相机位置
  #   target*: Vector3 ## 相机观察的目标点
  #   up*: Vector3 ## 相机上向量（绕其轴旋转）
  #   fovy*: float32 ## 相机在Y轴上的视野角度（度），在透视投影中使用；在正交投影中用作世界单位中的近平面高度
  #   projection*: CameraProjection ## 相机投影类型：CAMERA_PERSPECTIVE（透视）或CAMERA_ORTHOGRAPHIC（正交）
  # Camera2D* {.importc, header: "raylib.h", completeStruct, bycopy.} = object ## 2D相机，定义2D空间中的位置/方向
  #   offset*: Vector2 ## 相机偏移（与目标的位移）
  #   target*: Vector2 ## 相机目标（旋转和缩放的原点）
  #   rotation*: float32 ## 相机旋转角度（度）
  #   zoom*: float32 ## 相机缩放比例，默认应为1.0f

type
  E摄像机模式* = enum
    mode3D, mode2D
  E相机缩放模式* = enum
    滚轮, 键盘, 鼠标
  T相机* = ref object of RootObj
    case 摄像机模式*: E摄像机模式
    of mode3D:
      相机3D*: Camera3D
      # 3D相机特有属性
      旋转速度*: float32    
      移动速度*: float32    
      缩放速度*: float32     
      视场角*: float32          
      最小视场角*: float32       
      最大视场角*: float32       
      # 欧拉角
      偏航角*: float32   ## Yaw    
      俯仰角*: float32   ## Pitch  
      # 正交投影参数
      正交投影大小*: float32  # 正交投影的视口大小
      近平面*: float32       # 近裁剪平面
      远平面*: float32       # 远裁剪平面
    of mode2D:
      相机2D*: Camera2D
      # 2D相机特有属性
      缩放模式*: E相机缩放模式
      平移速度*: float32 
      缩放速度2D*: float32
      缩放上限*: float32
      缩放下限*: float32

# 构造函数
proc 新建相机3D*( 位置: Vector3 = Vector3(x: 0.0, y: 10.0, z: 10.0),
                  目标位置: Vector3 = Vector3(x: 0.0, y: 0.0, z: 0.0),
                  上方向量: Vector3 = Vector3(x: 0.0, y: 1.0, z: 0.0),
                  视场角: float32 = 45.0,
                  投影: CameraProjection = CameraProjection.Perspective
                  ): T相机 =
  ## 创建3D相机
  result = T相机(摄像机模式: mode3D)
  result.相机3D = Camera3D(position:位置, target:目标位置,up:上方向量,fovy:视场角,projection:投影)
  result.旋转速度 = 0.3
  result.移动速度 = 0.09
  result.缩放速度 = 1.0
  result.视场角 = 视场角        
  result.最小视场角 = 10.0    
  result.最大视场角 = 80.0     
  result.偏航角 = -45.0
  result.俯仰角 = 30.0
  # 正交投影参数
  result.正交投影大小 = 10.0
  result.近平面 = 0.01
  result.远平面 = 1000.0

proc 新建相机2D*( 偏移: Vector2 = Vector2(x: 0.0, y: 0.0),
                  目标: Vector2 = Vector2(x: 0.0, y: 0.0),
                  旋转: float32 = 0.0,
                  缩放: float32 = 1.0
                  ): T相机 =
  ## 创建2D相机
  result = T相机(摄像机模式: mode2D)
  result.相机2D = Camera2D(offset: 偏移,target: 目标,rotation: 旋转,zoom: 缩放)
  result.平移速度 = 5.0
  result.缩放速度2D = 1.0
  result.缩放模式 = E相机缩放模式.滚轮
  result.缩放下限 = 0.125
  result.缩放上限 = 64.0

proc 处理输入*(self: T相机) =
  ## 处理相机输入
  case self.摄像机模式
  of mode3D:
        # 3D相机输入处理
    let 移动量 = self.移动速度 * getFrameTime()
    let 旋转量 = self.旋转速度 * getFrameTime()
        # 计算相机到目标的距离
    let 相机到目标向量 = self.相机3D.target - self.相机3D.position
    let 距离 = 相机到目标向量.length
    # 鼠标中键平移控制 
    if isMouseButtonDown(MouseButton.Middle):
      var 鼠标增量 = getMouseDelta()
      # 鼠标增量 /= self.相机3D.fovy / 180.0 * PI
      # 根据距离和视野调整平移灵敏度
      let 平移灵敏度 = 距离 * 0.001  # 距离越远，平移速度越快
  
      # 计算正确的平移方向
      let 前向量 = normalize(crossProduct(self.相机3D.getCameraRight, self.相机3D.up))
      let 上向量 = self.相机3D.up
      let 右向量 = normalize(crossProduct(上向量, 前向量))
      
      # 应用平移 
      let 平移量 = add(
        scale(右向量, -鼠标增量.x * 平移灵敏度),
        scale(前向量, -鼠标增量.y * 平移灵敏度)
      )
      self.相机3D.position +=  平移量
      self.相机3D.target +=  平移量

    # 鼠标滚轮缩放控制 
    let 滚轮移动 = getMouseWheelMove()
    if 滚轮移动 != 0:
      if self.相机3D.projection == CameraProjection.Perspective:
        # 获取相机朝向向量并归一化
        let 朝向向量 = normalize(相机到目标向量)
        # 计算缩放移动量
        let 缩放移动量 = 滚轮移动 * self.缩放速度 * 距离 * 0.1
        # 应用缩放
        self.相机3D.position +=  scale(朝向向量, 缩放移动量)
      else:
        self.相机3D.fovy = clamp(
          self.相机3D.fovy - 滚轮移动 * self.缩放速度,
          self.最小视场角,
          self.最大视场角
        )
        self.正交投影大小 = self.相机3D.fovy
        
    # 投影模式切换
    if isKeyPressed(KeyboardKey.Q):
      if self.相机3D.projection == CameraProjection.Perspective:
        self.相机3D.projection = CameraProjection.Orthographic
        echo "切换到正交投影模式"
        # 切换到正交投影时初始化参数
        self.正交投影大小 = 15.0
        self.相机3D.fovy = self.正交投影大小

      else:
        self.相机3D.projection = CameraProjection.Perspective
        echo "切换到透视投影模式"
        # 切换回透视投影时恢复原始视场角
        self.相机3D.fovy = self.视场角
    # 更新正交投影参数 
    # 计算相机到目标的距离
    let 新距离 = length(subtract(self.相机3D.target, self.相机3D.position))
    # 根据距离调整近平面和远平面
    self.近平面 = max(0.01, 新距离 - 10.0)
    self.远平面 = 距离 + 10.0
    # 更新正交投影大小
    self.正交投影大小 = self.相机3D.fovy

  of mode2D:
    # 鼠标中键平移控制
    if isMouseButtonDown(MouseButton.Middle):
      var 鼠标增量 = getMouseDelta() 
      鼠标增量 /= -self.相机2D.zoom
      self.相机2D.target += 鼠标增量

    proc 设置缩放中心() =
        # 获取鼠标下方的世界坐标点
        let 鼠标世界位置 = getScreenToWorld2D(getMousePosition(), self.相机2D)
        # 设置偏移到鼠标位置
        self.相机2D.offset = getMousePosition()
        # 设置目标以匹配，使相机在任何缩放级别下都能将光标下的世界空间点
        # 映射到光标下的屏幕空间点
        self.相机2D.target = 鼠标世界位置

    case self.缩放模式:
    of 滚轮:
      # 鼠标滚轮缩放控制
      var 滚动 = getMouseWheelMove()
      if 滚动 != 0:
        设置缩放中心()
        var 缩放增量 = 1 + (0.25*abs(滚动)) * self.缩放速度2D
        if 滚动 < 0: 缩放增量 = 1/缩放增量
        self.相机2D.zoom = clamp(self.相机2D.zoom*缩放增量, self.缩放下限, self.缩放上限)
    of 鼠标:
      # 基于鼠标右键缩放
      if isMouseButtonPressed(Right):
        设置缩放中心()
      if isMouseButtonDown(Right):
        # 缩放增量
        let deltaX = getMouseDelta().x
        var 缩放增量 = 1 + (0.01*abs(deltaX)) * self.缩放速度2D
        if deltaX < 0: 缩放增量 = 1/缩放增量
        self.相机2D.zoom = clamp(self.相机2D.zoom*缩放增量, self.缩放下限, self.缩放上限)
    of 键盘:
      设置缩放中心()
      # 键盘缩放控制
      if isKeyDown(Z):
        self.相机2D.zoom = clamp(self.相机2D.zoom * 1.1 * self.缩放速度2D, self.缩放下限, self.缩放上限)
      elif isKeyDown(X):
        self.相机2D.zoom = clamp(self.相机2D.zoom * 0.9 * self.缩放速度2D, self.缩放下限, self.缩放上限)

template 进入相机*(相机:T相机, 代码:untyped): untyped =
  ## 获取相机模式
  case 相机.摄像机模式
  of mode3D:
    mode3D(相机.相机3D):
      代码
  of mode2D:
    mode2D(相机.相机2D):
      代码
  

# 示例使用
when isMainModule:
  # 初始化窗口
  initWindow(800, 600, "Nim Raylib Camera Example")
  setTargetFPS(60)
  
  # 创建3D相机
  var camera3D = 新建相机3D()
  
  # 创建2D相机
  var camera2D = 新建相机2D()
  
  # 当前使用的相机
  var currentCamera = camera3D
  
  while not windowShouldClose():
    # 处理输入
    if isKeyPressed(One):
      currentCamera = camera3D
    elif isKeyPressed(Two):
      currentCamera = camera2D

    if currentCamera ==  camera2D:
      if isKeyPressed(Three):
        currentCamera.缩放模式 = E相机缩放模式.键盘
      elif isKeyPressed(Four):
        currentCamera.缩放模式 = E相机缩放模式.滚轮
      elif isKeyPressed(Five):
        currentCamera.缩放模式 = E相机缩放模式.鼠标
  
    currentCamera.处理输入()
    
    # 开始绘制
    beginDrawing()
    clearBackground(RAYWHITE)
    
    # 使用当前相机
    进入相机(currentCamera):
      case currentCamera.摄像机模式
      of mode3D:
        # 3D绘制
        drawGrid(10, 1.0)
        drawCube(Vector3(x: 0.0, y: 0.5, z: 0.0), 1.0, 1.0, 1.0, RED)
        drawCubeWires(Vector3(x: 0.0, y: 0.5, z: 0.0), 1.0, 1.0, 1.0, MAROON)
        drawSphere(Vector3(x: 2.0, y: 0.5, z: 0.0), 0.5, GREEN)
      of mode2D:
        # 2D绘制
        drawRectangle(100, 100, 200, 200, BLUE)
        drawCircle(400, 300, 50, RED)
        drawText("2D Camera Mode", 10, 10, 20, DARKGRAY)
    # UI信息
    drawText("Press 1 for 3D Camera, 2 for 2D Camera", 10, 40, 20, DARKGRAY)
    
    endDrawing()
  
  closeWindow()

