import raylib
import raymath
import std/[os]
import ../model/rlimgui/rlimgui
import imguin/[cimgui, simple]
import ../utils/fonticon/IconsFontAwesome6
export IconsFontAwesome6


# let IconfontFullPath = os.joinPath(os.getAppDir(),"./utils/fonticon/fa6/fa-solid-900.ttf")
# let 主字体路径 = os.joinPath(os.getAppDir(),"./utils/font/MapleMono-CN-Regular.ttf")
let 图标字体全路径 = "E:/code/nim/naylib_game/utils/fonticon/fa6/fa-solid-900.ttf"
let 主字体路径 = "E:/code/nim/naylib_game/utils/font/MapleMono-CN-Regular.ttf"

type 
  T窗口配置* = object
    屏幕宽*, 屏幕高*: int32
    标题*: string
    背景色*: raylib.Color
    目标帧率*: int
    dpi*: float
    配置项*: Flags[ConfigFlags]
  Timgui配置* = object
    字体大小*: float
    字体路径*,图标字体路径*: string
  T配置* = object
    窗口*: T窗口配置
    imgui*: Timgui配置

proc 新建窗口配置(): T窗口配置 =
  result.屏幕宽= 1080
  result.屏幕高= 720
  result.标题= "raylib [core] example - basic window"
  result.背景色= LightGray
  result.目标帧率= 60
  result.配置项= flags(MSAA_4X_HINT, VSYNC_HINT, WINDOW_RESIZABLE)

proc 新建imgui配置(): Timgui配置 =
  result.字体大小= 20
  result.字体路径= 主字体路径
  result.图标字体路径= 图标字体全路径

proc 新建配置*(): T配置 =
  result.窗口 = 新建窗口配置()
  result.imgui = 新建imgui配置()

#--------------
# point2px
#--------------
proc point2px*(point: float32): cfloat = ((point * 96) / 72).cfloat

# Add Icon font
# Refered to  https://github.com/nimgl/nimgl/discussions/42
# ranges array should be global (we need to keep it alive during the application lifetime)
# because 'addFontFromFileTTF' does not copy its values, and it needs a pointer
# Q: How can I load multiple fonts?
# https://github.com/ocornut/imgui/blob/master/docs/FAQ.md#q-how-can-i-load-multiple-fonts

proc new_ImFontConfig(): ImFontConfig =
    #[Custom constructor with default params taken from imgui.h]#
    result.FontDataOwnedByAtlas = true    # 字体数据是否由字体图集管理
    result.FontNo = 0                     # 字体编号
    result.OversampleH = 3                # 水平方向过采样倍数，提高字体清晰度
    result.OversampleV = 1                # 垂直方向过采样倍数
    result.PixelSnapH = false             # 是否将字符对齐到像素边界
    result.GlyphMaxAdvanceX = float.high  # 字符最大水平进阶距离
    result.RasterizerMultiply = 1.0       # 光栅化倍率，用于调整字体粗细
    result.RasterizerDensity  = 1.0       # 光栅化密度
    result.MergeMode = false              # 是否启用字体合并模式
    result.EllipsisChar = cast[ImWchar](-1) # 省略号字符

proc 加载字体(self:Timgui配置): ptr ImFont =
  let pio = igGetIO()
  var 字体配置 {.global.}  = new_ImFontConfig()
  var 字体 = pio.Fonts.ImFontAtlas_AddFontFromFileTTF(self.字体路径.cstring, self.字体大小.point2px, addr 字体配置,  nil)
  # 加载图标字体（合并到主字体）
  字体配置.MergeMode = true
  # 字体配置.FontDataOwnedByAtlas = false

  var 图标字体范围 {.global.} = [ICON_MIN_FA.uint16,  ICON_MAX_FA.uint16, 0]
  字体 =  pio.Fonts.ImFontAtlas_AddFontFromFileTTF(self.图标字体路径.cstring, (self.字体大小*0.75).point2px, addr 字体配置, addr 图标字体范围[0]);
  # 返回合并字体
  result = 字体
  
proc 初始化imgui*(self: Timgui配置) =
  let pio = igGetIO_nil()
  # pio.MouseDrawCursor = true
  pio.ConfigFlags = pio.ConfigFlags or ImGui_ConfigFlags_NavEnableKeyboard.cint
  pio.ConfigFlags = pio.ConfigFlags or ImGui_ConfigFlags_NavEnableGamepad.cint
  pio.ConfigFlags = pio.ConfigFlags or ImGui_ConfigFlags_DockingEnable.cint
  pio.ConfigFlags = pio.ConfigFlags or ImGui_ConfigFlags_ViewportsEnable.cint
  pio.FontDefault = 加载字体(self)
  igGetStyle().FontScaleDpi = getWindowScaleDPI().x
  igStyleColorsClassic(nil)

# ----------------------------------------------------------------------------------------
# Program main entry point
# ----------------------------------------------------------------------------------------
proc main =
  # Initialization
  # --------------------------------------------------------------------------------------
  let 配置 = 新建配置()
  setConfigFlags(配置.窗口.配置项)
  initWindow(配置.窗口.屏幕宽, 配置.窗口.屏幕高, 配置.窗口.标题 )

  # setConfigFlags(flags(MSAA_4X_HINT, VSYNC_HINT, WINDOW_RESIZABLE))
  # initWindow(屏幕宽, 屏幕高, "rlImGui Window 2025/10 in Nim" )

  # Define our custom camera to look into our 3d world
  var camera = Camera(
    position: Vector3(x: 18, y: 18, z: 18), # Camera position
    target: Vector3(x: 0, y: 0, z: 0),      # Camera looking at point
    up: Vector3(x: 0, y: 1, z: 0),          # Camera up vector (rotation towards target)
    fovy: 45,                               # Camera field-of-view Y
    projection: Perspective                 # Camera projection type
  )

  var image = loadImage("./assets/istockphoto_com-1209065219-128.png") # https://www.istockphoto.com  search "grayscale height map"
  let texture = loadTextureFromImage(image) # Convert image to texture (VRAM)
  let mesh = genMeshHeightmap(image, Vector3(x: 16, y: 8, z: 16)) # Generate heightmap mesh (RAM and VRAM)
  var model = loadModelFromMesh(mesh) # Load model from generated mesh
  Model(model).materials[0].maps[MaterialMapIndex.Diffuse].texture = texture # Set map diffuse texture

  let mapPosition = Vector3(x: -8, y: 0, z: -8) # Define model position
  reset(image) # Unload heightmap image from RAM, already uploaded to VRAM

  setTargetFPS(144) # Set our game to run at 60 frames-per-second

  #-----------------
  rlImGuiSetup(true)
  #-----------------
  配置.imgui.初始化imgui()

  var mapColor = ccolor(elm:(x:152/255, y:203/255, z:47/255, w:1.0))

  # --------------------------------------------------------------------------------------
  # Main game loop
  while not windowShouldClose(): # Detect window close button or ESC key
    # Update
    # ------------------------------------------------------------------------------------
    # TODO: Update your variables here
    updateCamera(camera, Orbital) # Set an orbital camera mode
    # ------------------------------------------------------------------------------------
    # Draw
    # ------------------------------------------------------------------------------------
    beginDrawing()
    clearBackground(DarkGreen)
    rlImGuiBegin()

    #-------------
    # ImGui block
    #-------------
    block:
      igShowDemoWindow(nil)

      igBegin("Test Window " & ICON_FA_DOG  , nil, 0)
      igText("%s", ICON_FA_SUN & " Sun")
      igText("%s",ICON_FA_SUN & "测试下")
      igText("%s", ICON_FA_CLOUD_RAIN & "Rain" )
      igText("Change Color")
      igColorEdit3("##Change color", mapColor.array3, 0)
      igEnd()


    #------------------------
    # Raylib draw height map
    #------------------------
    beginDrawing()
    clearBackground(RayWhite)

    beginMode3D(camera)
    let color = raylib.Color(r: (mapColor.elm.x * 255).uint8, g: (mapColor.elm.y * 255).uint8, b: (mapColor.elm.z * 255).uint8, a: (mapColor.elm.w * 255).uint8)
    drawModel(Model(model), mapPosition, 1, color)
    drawGrid(20, 1)
    endMode3D()

    drawTexture(texture,配置.窗口.屏幕宽 - texture.width - 20, 20, White)
    drawRectangleLines(配置.窗口.屏幕宽 - texture.width - 20, 20, texture.width, texture.height, Green)
    drawFPS(10, 10)

    drawText("Congrats! You created your first window!", 50, 250, 20, Orange)
    #----------
    # end proc
    #----------
    rlImGuiEnd()
    endDrawing()

  # end while

  # ------------------------------------------------------------------------------------
  # De-Initialization
  # --------------------------------------------------------------------------------------
  rlImGuiShutdown()
  closeWindow() # Close window and OpenGL context
  # --------------------------------------------------------------------------------------

when isMainModule:
  main()