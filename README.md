# MacOS Tools

<img src="MacOSTools/Root/Base/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="144" alt="MacOS Tools app icon">

一个本地运行的 macOS SwiftUI 工具箱。目前包含三个工具：**CSV 分类统计**、**Email list** 和 **Email 列表对比**。

## 功能

- SwiftUI `TabView`：`工具` 和 `设置` 两个标签页。
- `工具` 标签页是一个列表，其中包含 `CSV 分类统计`、`Email list` 和 `Email 列表对比` 三个工具。
- 选择或拖入 CSV 文件后，按 `Category + Sub-category` 统计组合数量。
- 组合统计**不区分大小写**：例如 `Data & Analytics` 和 `data & analytics` 会合并；明细中保留原始写法。
- 组合按字母顺序排列，每一行显示该组合的记录数量。
- 点击任意组合进入下钻页面，使用 macOS `Table` 展示该组合的全部记录：
  `ID`、`课程名`、`Category`、`Sub-category`。
- `设置` 标签页提供**中文 / English** 界面语言切换；切换即时生效并在下次启动时保留。
- 只有 App 的界面文案支持中英文切换；CSV 文件内容、课程名和 `Category` / `Sub-category` 数据保持原样。
- `Email list` 工具：粘贴从 Excel 复制的单列内容，实时生成带单引号、以逗号分隔的列表，并可一键复制结果。
- `Email 列表对比` 工具：左侧粘贴原 email 列表，右侧粘贴新获取的 email 列表，下方直接列出缺失的 email，并可一键复制。
- 文件只在本机处理，不上传网络。

## 运行

系统要求：macOS 14.0 或更高版本。

1. 打开 [MacOSTools.xcodeproj](MacOSTools.xcodeproj)。
2. 选择 `MacOSTools` scheme 和 `My Mac`，点击 Run。

也可以使用命令行构建：

```bash
./Scripts/build-app.sh
open Build/MacOSTools.app
```

构建脚本会在 `Build/MacOSTools.app` 生成可直接双击运行的应用。

## CSV 格式

CSV 文件需要包含以下四个列名（列名匹配不区分大小写，`Sub-category` 也支持 `Subcategory`）：

| 列 | 用途 |
|---|---|
| `id` | 明细中的 ID |
| `name` | 明细中的课程名 |
| `Category` | 组合的第一维 |
| `Sub-category` | 组合的第二维 |

文件需要是 UTF-8 编码（允许带 BOM）。解析器支持带引号的字段、字段内逗号、双引号转义、CRLF 换行以及引号内换行。

## Email list

在“工具”页打开 `Email list`，把从 Excel 复制的单列内容粘贴到左侧输入框。右侧会实时生成如下格式，点击“复制结果”即可复制：

```text
'q@a.com',
'a@a.com',
'c@q.com'
```

- 每个非空行对应一个条目，首尾空白和不可见字符会被去除，空行会被忽略。
- 引号容错：单/双引号混用、只有一侧带引号、重复或嵌套包裹、全角引号都可以识别；不会再额外叠加引号，双引号统一改成单引号。
- 行尾的逗号、分号（包括全角形式）会被忽略；已有单引号或双引号包裹的条目不会重复加引号。
- 保留原有顺序和重复项；不校验条目内容，数字 ID 也可以直接处理。
- 每个条目使用单引号包裹，条目之间用逗号分隔，最后一行末尾不加逗号；条目中的单引号会按 SQL 规则转义为 `''`。

## Email 列表对比

在“工具”页打开 `Email 列表对比`。上方左侧粘贴原 email 列表，右侧粘贴新获取的 email 列表，下方会直接列出原名单中缺失的 email。

- 两侧会忽略单双引号（包括弯引号）、逗号和多余空白；大小写敏感（`A@x.com` 和 `a@x.com` 会算作两个 email），分号等其他字符仍按原样区分。邮箱可以按逗号分隔。
- 缺失结果按原列表顺序展示；同一个缺失邮箱只列出一次，右侧多出来的邮箱会被忽略。
- 点击“复制缺失 email”可以复制每行一个的缺失名单。

## 测试

包含 5 个 UI 测试：

- 打开页面
- 点击进入子页面
- 切换到设置
- 格式化 email list
- Email 列表对比

```bash
xcodebuild -project MacOSTools.xcodeproj \
  -scheme MacOSTools \
  -configuration Debug \
  -derivedDataPath .build/DerivedData \
  -destination 'platform=macOS' \
  test
```

## 目录结构

```text
MacOSTools/
  Root/
    Base/            全局单例、App 入口和资源
      AppManager.swift
      MacOSToolsApp.swift
      Assets.xcassets
    TabBar/          标签页与各标签页内容
      RootTabView.swift
      1-Tools/        三个工具相关代码
        Models.swift
        CSVParser.swift
        CSVStore.swift
        CSVStatsToolView.swift
        GroupDetailView.swift
        EmailListFormatter.swift
        LinkedInEmailListView.swift
        EmailListComparison.swift
        EmailListComparisonView.swift
      2-Settings/     设置标签页
        SettingsView.swift
    ProjectTools/     工具列表
      ToolsView.swift
  LocalizableTool/    仅放多语言相关内容
    en.lproj/Localizable.strings
    zh-Hans.lproj/Localizable.strings
MacOSToolsUITests/ 5 个 UI 流程测试
Scripts/         构建脚本
```

## 全局单例

`Root/Base/AppManager.swift` 提供全局单例：

```swift
AppManager.shared.window          // 当前 NSWindow
AppManager.shared.rootTabView     // 根 RootTabView
AppManager.shared.selectedTab     // 当前标签页
AppManager.shared.language        // 当前界面语言
AppManager.shared.localized("Key") // 全局读取多语言文案
```

## 多语言

界面文案全部放在 `LocalizableTool` 的两个 `Localizable.strings` 中：

- `en.lproj/Localizable.strings`
- `zh-Hans.lproj/Localizable.strings`

新增或修改文案时只需同时修改这两个文件，再通过 key 使用：

```swift
Text(appManager.localized("Tools.CSV.Title"))
```

带数量的文案使用占位符，例如 `"Tools.CSV.Loaded" = "已载入 {count} 条记录";`，
调用时传入替换值：

```swift
appManager.localized(
    "Tools.CSV.Loaded",
    replacements: ["{count}": count.formatted()]
)
```

界面中通过 `@EnvironmentObject private var appManager: AppManager` 观察语言变化；
非视图代码可直接使用 `AppManager.shared.localized("Key")`。

## 说明

- 统计分组键为去除首尾空格并转为小写后的 `Category` 和 `Sub-category`；组合名称显示首次出现的写法，明细保留每条记录的原始写法。
- 界面默认语言为中文，可在 `设置` 中切换为 English。
