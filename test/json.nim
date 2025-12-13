import std/json
import std/options

# 示例 1: 解析 JSON 并访问数据
let jsonStr = """
{
  "name": "张三",
  "age": 25,
  "isStudent": true,
  "courses": ["数学", "物理", "化学"],
  "address": {
    "city": "北京",
    "zipcode": "100000"
  },
  "graduated": null
}
"""

# 解析 JSON 字符串
let jsonNode = parseJson(jsonStr)

# 检查 JSON 节点类型
echo "根节点类型: ", jsonNode.kind  # 输出: JObject

# 访问字段 - 使用 [] 运算符（字段不存在会抛出异常）
echo "姓名: ", jsonNode["name"].getStr()  # 输出: 张三
echo "年龄: ", jsonNode["age"].getInt()    # 输出: 25

# 访问嵌套对象
echo "城市: ", jsonNode["address"]["city"].getStr()  # 输出: 北京

# 访问数组
echo "第一个课程: ", jsonNode["courses"][0].getStr()  # 输出: 数学

# 示例 2: 安全访问 - 使用 {} 运算符（字段不存在返回 nil）
echo "不存在的字段: ", jsonNode{"hobby"}.getStr("无")  # 输出: 无
echo "null 字段: ", jsonNode{"graduated"}.getBool(false)  # 输出: false

# 示例 3: 带默认值的访问
echo "年龄（带默认值）: ", jsonNode["age"].getInt(0)  # 输出: 25
echo "不存在的字段（带默认值）: ", jsonNode{"salary"}.getFloat(5000.0)  # 输出: 5000.0

# 示例 4: 反序列化为对象类型
type
  Person = object
    name: string
    age: int
    isStudent: bool
    # 使用 Option 处理可能缺失的字段
    phone: Option[string]
    # 使用反引号处理保留关键字
    `type`: Option[string]

let personJson = parseJson("""
{
  "name": "李四",
  "age": 30,
  "isStudent": false,
  "type": "employee"
}
""")

let person = to(personJson, Person)
echo "反序列化结果:"
echo "  姓名: ", person.name
echo "  年龄: ", person.age
echo "  是否学生: ", person.isStudent
if person.phone.isSome:
  echo "  电话: ", person.phone.get()
else:
  echo "  电话: 无"
if person.`type`.isSome:
  echo "  类型: ", person.`type`.get()

# 示例 5: 创建 JSON 数据
# 使用 %* 宏创建 JSON
var name = "王五"
var score = 95.5

var jsonData = %*
  {
    "student": {
      "name": name,
      "age": 22,
      "scores": {
        "math": score,
        "english": 88.0
      },
      "hobbies": ["篮球", "音乐", "编程"],
      "graduated": false
    }
  }
writeFile("output.json", jsonData.pretty)  # 将 JSON 写入文件

# 修改 JSON 数据
jsonData["student"]["age"] = %(23)  # 修改年龄
jsonData["student"]["scores"]["physics"] = %(92.0)  # 添加新字段

# 添加新对象
var newCourse = %*
  {
    "name": "人工智能",
    "credit": 3,
    "required": true
  }
jsonData["student"]["courses"] = newJArray()
jsonData["student"]["courses"].add(newCourse)

echo "\n创建的 JSON:"
echo pretty(jsonData)  # 美化输出

# 示例 6: 遍历 JSON
echo "\n遍历学生信息:"
# 遍历对象
for key, value in jsonData["student"]:
  echo "  字段: ", key, " = ", value

# 遍历数组
if jsonData["student"]["hobbies"].kind == JArray:
  echo "  爱好:"
  for hobby in jsonData["student"]["hobbies"]:
    echo "    - ", hobby.getStr()

# 示例 7: 检查字段是否存在
echo "\n字段检查:"
echo "  name 是否存在: ", jsonData["student"].hasKey("name")  # true
echo "  gender 是否存在: ", jsonData["student"].hasKey("gender")  # false

# 示例 8: JSON 比较
let json1 = parseJson("""{"a": 1, "b": 2}""")
let json2 = parseJson("""{"b": 2, "a": 1}""")  # 字段顺序不同
let json3 = parseJson("""{"a": 1, "b": 3}""")  # 值不同

echo "\nJSON 比较:"
echo "  json1 == json2: ", json1 == json2  # true（Nim 的 JSON 比较忽略字段顺序）
echo "  json1 == json3: ", json1 == json3  # false

# # 示例 9: 处理特殊数值
# let specialJson = parseJson("""
#   {
#     "normal": 3.14,
#     "infinity": Infinity,
#     "negativeInfinity": -Infinity,
#     "nan": NaN,
#     "negativeZero": -0.0
#   }
#   """)

# echo "\n特殊数值处理:"
# for key, value in specialJson:
#   echo "  ", key, ": ", value, " (类型: ", value.kind, ")"

# 示例 10: 从文件读取 JSON
# 假设有一个 data.json 文件
# let fileJson = parseFile("data.json")
# echo "从文件读取: ", pretty(fileJson)

# 示例 11: 切片操作
let arrayJson = parseJson("[0, 1, 2, 3, 4, 5, 6, 7, 8, 9]")
echo "\n数组切片:"
echo "  [2..5]: ", arrayJson[2..5]
echo "  [^3..^1]: ", arrayJson[^3..^1]  # 倒数第3个到倒数第1个

# 示例 12: 深度复制
var original = parseJson("""{"data": [1, 2, 3]}""")
var copied = copy(original)
original["data"].elems[0]  = %190 # 修改原对象
echo "\n深度复制测试:"
echo "  原对象: ", original
echo "  拷贝对象: ", copied  # 拷贝对象不受影响

# 正确方法 2: 使用 `=` 运算符重新赋值
var original2 = parseJson("""{"data": [1, 2, 3]}""")
# 需要重新构造整个路径
let newData = %[100, 2, 3]


original2["data"] = newData

echo "方法2: ", original2

# 示例 13: 创建并保存JSON
var newJson = %*
  {
    "user": {
      "id": 1001,
      "name": "张三",
      "email": "zhangsan@example.com",
      "settings": {
        "theme": "dark",
        "notifications": true
      },
      "tags": ["developer", "nim", "json"]
    }
  }

# 美化JSON格式
let formattedJson = pretty(newJson)

# 保存到文件
# writeFile("output.json", formattedJson)
echo "JSON已保存到output.json文件"

