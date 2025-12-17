# ****************************************************************************************
#   raylib 示例 - 程序化网格生成
#
#   此示例展示如何使用 raylib 生成各种程序化网格，并将它们加载为模型进行渲染。
#
#   许可证: zlib/libpng 许可证 (OSI 认证的类 BSD 许可证)
#   版权所有 (c) 2017-2023 Ramon Santamaria (@raysan5)
# ****************************************************************************************

import raylib, std/importutils

const
  SCREEN_WIDTH = 800
  SCREEN_HEIGHT = 450
  NUM_MODELS = 9  # 模型数量

proc memAlloc(size: uint32): pointer {.importc: "MemAlloc".}

# 生成自定义三角形网格
proc genMeshCustom(): Mesh =
  # 生成一个简单的三角形网格
  privateAccess(Mesh)  # 允许访问 Mesh 的私有字段
  
  result = Mesh()
  result.triangleCount = 1
  result.vertexCount = result.triangleCount * 3
  
  # 为顶点、纹理坐标和法线分配内存
  result.vertices = cast[ptr UncheckedArray[float32]](
    memAlloc(uint32(result.vertexCount * 3 * sizeof(float32))))
  
  result.texcoords = cast[ptr UncheckedArray[float32]](
    memAlloc(uint32(result.vertexCount * 2 * sizeof(float32))))
  
  result.normals = cast[ptr UncheckedArray[float32]](
    memAlloc(uint32(result.vertexCount * 3 * sizeof(float32))))

  # 顶点 1: (0, 0, 0)
  result.vertices[0] = 0
  result.vertices[1] = 0
  result.vertices[2] = 0
  result.normals[0] = 0
  result.normals[1] = 1  # 法线向上
  result.normals[2] = 0
  result.texcoords[0] = 0
  result.texcoords[1] = 0

  # 顶点 2: (1, 0, 2)
  result.vertices[3] = 1
  result.vertices[4] = 0
  result.vertices[5] = 2
  result.normals[3] = 0
  result.normals[4] = 1
  result.normals[5] = 0
  result.texcoords[2] = 0.5
  result.texcoords[3] = 1

  # 顶点 3: (2, 0, 0)
  result.vertices[6] = 2
  result.vertices[7] = 0
  result.vertices[8] = 0
  result.normals[6] = 0
  result.normals[7] = 1
  result.normals[8] = 0
  result.texcoords[4] = 1
  result.texcoords[5] = 0

  # 将网格数据从 CPU (内存) 上传到 GPU (显存)
  uploadMesh(result, false)

# 模型名称常量
const
  MODEL_NAMES = [
    "PLANE",
    "CUBE", 
    "SPHERE",
    "HEMISPHERE",
    "CYLINDER",
    "TORUS",
    "KNOT",
    "POLY",
    "Custom (triangle)"
  ]

# 模型显示位置
const MODEL_POSITIONS = [
  Vector3(x: 0, y: 0, z: 0),
  Vector3(x: 0, y: 0, z: 0),
  Vector3(x: 0, y: 0, z: 0),
  Vector3(x: 0, y: 0, z: 0),
  Vector3(x: 0, y: 0, z: 0),
  Vector3(x: 0, y: 0, z: 0),
  Vector3(x: 0, y: 0, z: 0),
  Vector3(x: 0, y: 0, z: 0),
  Vector3(x: 0, y: 0, z: 0)
]

# 主程序
proc main =
  # 初始化窗口
  initWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [模型] 示例 - 网格生成")
  defer: closeWindow()
  
  # 生成棋盘格纹理
  var checkedImage = genImageChecked(2, 2, 1, 1, Red, Green)
  let texture = loadTextureFromImage(checkedImage)
  reset(checkedImage)  # 释放图像内存
  
  # 生成各种程序化网格
  let meshes = [
    genMeshPlane(2, 2, 5, 5),       # 平面网格
    genMeshCube(2, 1, 2),           # 立方体网格
    genMeshSphere(2, 32, 32),       # 球体网格
    genMeshHemiSphere(2, 16, 16),   # 半球体网格
    genMeshCylinder(1, 2, 16),      # 圆柱体网格
    genMeshTorus(0.25, 4, 16, 32),  # 圆环体网格
    genMeshKnot(1, 2, 16, 128),     # 扭结体网格
    genMeshPoly(5, 2),              # 多边形网格
    genMeshCustom()                 # 自定义三角形网格
  ]
  
  # 从网格加载模型
  var models: array[NUM_MODELS, ModelFromMesh]
  for i in 0..<NUM_MODELS:
    models[i] = loadModelFromMesh(meshes[i])
    # 设置纹理
    Model(models[i]).materials[0].maps[MaterialMapIndex.Diffuse].texture = texture
  
  # 设置相机
  var camera = Camera(
    position: Vector3(x: 5, y: 5, z: 5),
    target: Vector3(x: 0, y: 0, z: 0),
    up: Vector3(x: 0, y: 1, z: 0),
    fovy: 45,
    projection: Perspective
  )
  
  var currentModel: int32 = 0
  setTargetFPS(60)
  
  # 主游戏循环
  while not windowShouldClose():
    # 更新
    # ----------------------------------------------------------------------
    updateCamera(camera, ThirdPerson)
    
    # 鼠标左键切换模型
    if isMouseButtonPressed(Left):
      currentModel = (currentModel + 1) mod NUM_MODELS
    
    # 键盘方向键切换模型
    if isKeyPressed(Right):
      inc(currentModel)
      if currentModel >= NUM_MODELS:
        currentModel = 0
    elif isKeyPressed(Left):
      dec(currentModel)
      if currentModel < 0:
        currentModel = NUM_MODELS - 1
    # ----------------------------------------------------------------------
    
    # 绘制
    # ----------------------------------------------------------------------
    beginDrawing()
    
    clearBackground(RayWhite)
    
    # 3D 绘制
    beginMode3D(camera)
    
    drawModel(Model(models[currentModel]), MODEL_POSITIONS[currentModel], 1, White)
    drawGrid(10, 1)
    
    endMode3D()
    
    # UI 绘制
    # 底部信息框
    drawRectangle(30, 400, 310, 30, fade(SkyBlue, 0.5))
    drawRectangleLines(30, 400, 310, 30, fade(DarkBlue, 0.5))
    drawText("MOUSE LEFT BUTTON to CYCLE PROCEDURAL MODELS", 40, 410, 10, Blue)
    
    # 模型名称显示
    let modelName = MODEL_NAMES[currentModel]
    let textWidth = measureText(modelName, 20)
    let textX = SCREEN_WIDTH - textWidth - 20
    drawText(modelName, textX, 10, 20, DarkBlue)
    
    endDrawing()
    # ----------------------------------------------------------------------

# 程序入口
main()