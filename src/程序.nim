import raylib
import raymath
import std/[os]
import ../model/rlimgui/rlimgui
import imguin/[cimgui, simple]
import ../utils/fonticon/IconsFontAwesome6
export IconsFontAwesome6
import ../src/配置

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