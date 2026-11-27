# Everforest for Emacs

> 把 [Sainnhe Park 的 Everforest](https://github.com/sainnhe/everforest) 配色，按照 Emacs 的
> face 体系、Custom theme 机制和显示栈重新实现。

![Everforest 六种变体的设计预览](preview.png)

*上图是用真实调色板与 face 映射生成的设计预览，不是 Emacs 截图；实际渲染会受字体、
终端和 `:extend` 影响。*

Everforest 是一个以绿色为底、暖调、刻意低对比度的配色。这个移植保留上游的六套
调色板（`dark` / `light` × `hard` / `medium` / `soft`），不"修正"上游颜色，也
不把 Vim 的 highlight group 生搬硬套过来，而是把它们翻译成 Emacs 的 face 继承
关系。

## 目录

- [特性](#特性)
- [安装](#安装)
- [使用](#使用)
- [配置项](#配置项)
- [设计说明](#设计说明)
- [对比度](#对比度)
- [支持的包](#支持的包)
- [公开 API](#公开-api)
- [开发与测试](#开发与测试)
- [已知取舍](#已知取舍)
- [License](#license)

## 特性

- **六种变体**：`everforest-{dark,light}-{hard,medium,soft}`，全部是独立的
  Custom theme，可以单独加载或切换。
- **调色板与上游逐字节一致**：测试里硬编码了 `palette.md` 的数值，改错一个
  十六进制颜色测试就会失败。
- **单一数据源**：颜色只在 `everforest-themes.el` 定义一次；六个变体文件只是
  `deftheme` + 一行调用。
- **遵循 Emacs 的 face 设计**：优先设置基础 face，让上层 face 通过 `:inherit`
  继承。例如 Org 标题继承 `outline-N`，`compilation-error` 继承 `error`，
  `term-color-red` 继承 `ansi-color-red`，`diff-hl-insert` 继承 `diff-added`。
- **针对 Emacs 显示特性处理**：`:extend`、`:distant-foreground`、TTY 的 256 色
  近似、透明背景、斜体开关、`theme-choose-variant` 家族切换。
- **可编程**：`everforest-theme-palette` / `everforest-theme-color` 让其他包
  直接复用同一套颜色。
- **可验证**：16 个 ERT 测试覆盖调色板、对比度、face 颜色来源、六个变体的加载、
  配置项和重载行为。

## 安装

要求 **Emacs 29.1+**（开发和测试使用 Emacs 31.1）。主题本身只依赖内置库。

### 手动安装

把本目录放到任意位置，然后二选一：

```elisp
;; 方式 A：直接加入 custom-theme-load-path，之后 M-x load-theme 即可
(add-to-list 'custom-theme-load-path
             (expand-file-name "~/.emacs.d/site-lisp/everforest-theme"))
(load-theme 'everforest-dark-medium t)
```

```elisp
;; 方式 B：先加载入口文件；它会自动把所在目录注册到 custom-theme-load-path
(add-to-list 'load-path (expand-file-name "~/.emacs.d/site-lisp/everforest-theme"))
(require 'everforest)
(everforest-theme-load 'medium 'dark t)
```

### 作为 package 安装

如果通过 `package.el`、`package-vc`、straight 或 MELPA 安装，包的 autoloads
会把主题目录加入 `custom-theme-load-path`，因此可以直接：

```elisp
(load-theme 'everforest-dark-medium t)
```

### use-package 示例

```elisp
(use-package everforest
  :load-path "~/.emacs.d/site-lisp/everforest-theme"
  :init
  ;; 配置项必须在主题被定义之前设置。
  (setq everforest-theme-italic-comments t
        everforest-theme-italic-keywords nil)
  :config
  (load-theme 'everforest-dark-medium t))
```

## 使用

### 选择变体

| family | contrast | 说明 |
| --- | --- | --- |
| `dark` | `hard` | 最深的背景，对比度最高 |
| `dark` | `medium` | 上游默认，推荐起点 |
| `dark` | `soft` | 更浅、更柔和的背景 |
| `light` | `hard` | 最亮的背景 |
| `light` | `medium` | 上游浅色默认 |
| `light` | `soft` | 最柔和的浅色背景 |

```elisp
(load-theme 'everforest-dark-medium t)   ; 标准加载方式
```

交互式选择：

```text
M-x everforest-theme-load RET
```

也可以利用 `deftheme` 的 `:family` 属性，让 Emacs 自带的变体切换命令在六种
Everforest 之间循环：

```text
M-x theme-choose-variant RET
```

`everforest-theme-load` 会先禁用其他 Everforest 变体，避免两个变体叠加；它不会
动其他主题。

### 修改配置后重载

主题在**加载/定义时**读取配置项和调色板。修改 `everforest-theme-*` 后，执行：

```text
M-x everforest-theme-reload RET
```

它会重新生成 face 规格并重新启用当前变体，不需要重启 Emacs。

## 配置项

| 变量 | 默认值 | 作用 |
| --- | --- | --- |
| `everforest-theme-italic-comments` | `t` | 注释和文档字符串使用斜体 |
| `everforest-theme-italic-keywords` | `nil` | 关键字和预处理指令使用斜体 |
| `everforest-theme-italic-strings` | `nil` | 字符串使用斜体 |
| `everforest-theme-transparent-background` | `nil` | 不绘制 `default` / `fringe` / `line-number` 的背景 |
| `everforest-theme-override-colors` | `nil` | 覆盖任意调色板颜色 |

### 示例

```elisp
(setq everforest-theme-italic-keywords t
      everforest-theme-italic-strings t)

;; 略微加深背景，或换成自己喜欢的绿色
(setq everforest-theme-override-colors
      '((bg0 . "#2b2f31")
        (green . "#9fbf73")))

(load-theme 'everforest-dark-soft t)
```

覆盖只接受调色板里已有的 key（`bg0`、`fg`、`green`、`grey1`……），这样
`everforest-theme-color`、face 生成和测试仍然能保持一致。

### 透明背景

```elisp
(setq everforest-theme-transparent-background t)
(load-theme 'everforest-dark-medium t)

;; GUI 下再配合 frame 透明度
(set-frame-parameter nil 'alpha-background 90)
```

主题会让 `default`、`fringe`、`line-number` 不绘制背景；mode line、tab bar 等
UI 仍然保留背景，对应上游 `g:everforest_transparent_background = 1`。在终端里，
透明效果由终端模拟器自身的透明度提供。

## 设计说明

### 1. 调色板是数据，face 是渲染

`everforest-themes.el` 里有两张表：

- `everforest-theme--background-palettes`：按 family × contrast 索引的 13 个
  背景色（`bg-dim`、`bg0`–`bg5`、`bg-visual`、`bg-red`/`green`/`yellow`/
  `blue`/`purple`）。
- `everforest-theme--foreground-palettes`：按 family 索引的 14 个前景色
  （`fg`、七个 accent、`grey0`–`grey2`、`statusline1`–`3`）。

face 规格里从不写十六进制字符串，只写 palette key。测试会遍历所有变体的
`theme-settings`，确保每个 `:foreground`、`:background`、`:underline` 颜色、
`:box` 颜色都来自当前变体的调色板。这样既防止手误，也保证用户覆盖颜色后不会
出现"一半新色、一半旧色"。

### 2. 语义映射

映射遵循上游 `palette.md` 的 "Highlighting Semantics"，再翻译成 Emacs 的
font-lock 体系：

| 语义 | 颜色 | 主要 Emacs face |
| --- | --- | --- |
| 注释、文档 | `grey1` + 斜体 | `font-lock-comment-face`、`font-lock-doc-face` |
| 关键字、条件、异常 | `red` | `font-lock-keyword-face` |
| 函数、字符串、内建函数 | `green` | `font-lock-function-name-face`、`font-lock-string-face`、`font-lock-builtin-face` |
| 类型、转义、特殊字符 | `yellow` | `font-lock-type-face`、`font-lock-escape-face` |
| 常量、宏 | `aqua` | `font-lock-constant-face` |
| 变量、属性、标识符 | `blue` | `font-lock-variable-name-face`、`font-lock-property-name-face` |
| 数字、布尔、预处理 | `purple` | `font-lock-number-face`、`font-lock-preprocessor-face` |
| 运算符、标签、文档标记 | `orange` | `font-lock-operator-face`、`font-lock-doc-markup-face` |
| 错误 / 警告 / 提示 | `red` / `yellow` / `blue` | `flymake-*`、`flycheck-*`、`eglot-*`（波浪下划线） |
| 选中 / 搜索 | `bg-visual` / `green` | `region`、`isearch`、`lazy-highlight` |

Emacs 31 新增的 `font-lock-number-face`、`font-lock-operator-face` 等会得到
更细的着色；在 Emacs 29/30 上，这些语义由 `font-lock-constant-face` /
`font-lock-keyword-face` 等承担。

### 3. 继承而不是复制

Emacs 的 face 有继承链。主题只改基础 face，派生 face 自动跟随：

- `org-level-1` … `org-level-8` 默认 `:inherit outline-1` … `outline-8`，所以
  只需定义 `outline-N`，Org 标题就全部生效，而且保留 Org 自己的高度/字体设置。
- `compilation-error` 继承 `error`，`compilation-warning` 继承 `warning`，
  `compilation-info` 继承 `success`。
- `term-color-*` 继承 `ansi-color-*`，因此只需设置 ANSI 调色板。
- `diff-hl-insert` / `diff-hl-delete` 继承 `diff-added` / `diff-removed`。
- `completions-annotations` 继承 `(italic shadow)`，Marginalia 等包自动得到
  注释色。

因此主题里显式设置的 Magit/Corfu 等 face 是"补丁"，不是全部。

### 4. Emacs 特有的渲染处理

- **`:extend t`**：用于 `region`、`hl-line`、`diff-*`、`smerge-*`、`org-block`、
  `magit-section-highlight`、`vertico-current`、`corfu-current` 等横跨整行的
  face，避免背景在最后一个字符处截断。
- **`:distant-foreground`**：`region` 使用 `bg-visual` 背景；当某个语法颜色的
  foreground 与选区背景过于接近时，Emacs 会改用 `:distant-foreground`（这里
  设为 `fg`），保证选区里的文字仍然可读。
- **`:inverse-video`**：整个主题不使用。终端上的反显在不同终端里表现不一致，
  而且会把 Everforest 的暖色关系打乱。`which-key-special-key-face`
  也改为红色加粗，不再使用 Emacs 默认的反显。
- **256 色 / 16 色终端**：face 使用 `(t ...)` 显示类，不硬编码 256 色表。
  Emacs 的 `tty-color-approximate` 会根据用户终端实际支持的调色板做最近色匹配，
  比固定映射更稳。支持 truecolor 的终端/Emacs 会直接使用 24 位色；tmux、
  screen 用户若发现偏色，需要确认它们的 truecolor 配置。
- **斜体**：默认只给注释/文档字符串加斜体（上游默认行为）。如果终端不支持斜体，
  设置了 `everforest-theme-italic-comments` 为 `nil` 即可。字体是否真的有
  cursive italic 由用户决定。
- **字体族与字号**：主题不改变字体；除保留 Emacs 默认的 `tab-line` 0.9 和
  Info 标题的 1.2 之外，不额外设置 `:height`，避免和用户的字体配置打架。
- **flat UI**：mode line、tab bar 不使用 3D `:box`；唯一的 `:box` 是
  `help-key-binding` 的细边框，用来模拟 Emacs 默认的按键提示。
- **背景模式**：不强制设置 `frame-background-mode`，让它保持 `nil`（自动），
  Emacs 会根据 `default` face 的实际背景推导 dark/light。

### 5. 与 Vim 版的差异

少数地方为了 Emacs 的 face 体系做了合并，README 明确列出，避免"看起来像
Everforest 但又不是"的误会：

- **字符串统一为绿色**。上游经典语法用绿色字符串，Treesitter 用 aqua；Emacs
  只有一个 `font-lock-string-face`，这里选择经典语义的绿色，aqua 留给常量/宏。
- **变量/属性使用蓝色**。上游 Treesitter 的 `@variable` 用默认前景色，Emacs
  font-lock 的 `font-lock-variable-name-face` 是独立的 face；用蓝色更符合
  Emacs 用户对"标识符"的预期，也与上游经典 `Identifier` 的蓝色一致。
- **Org 标题使用 accent 阶梯**（orange → yellow → green → aqua → blue →
  purple → red → grey2）。上游 Vim 没有 Org，这是本移植的设计选择；如果只想要
  单一橙色标题，覆盖 `outline-1`…`outline-8` 即可。
- **Tab bar / Corfu / Company 的当前项使用绿色背景**。这是上游 `TabLineSel` /
  `PmenuSel` 的语义。若觉得太醒目，覆盖对应 face 即可。
- **浅色主题是刻意的低对比度**。这不是 bug，见下一节。

## 对比度

按照 WCAG 2.x 相对亮度公式计算（sRGB）。"正文"是 `fg` 对 `bg0`，"注释"是
`grey1` 对 `bg0`，"行号"是 `grey0` 对 `bg0`，"最弱 accent" 是七个 accent 中
对 `bg0` 对比度最低的一个。

| 变体 | `bg0` | 正文 | 注释 | 行号 | 最弱 accent |
| --- | --- | ---: | ---: | ---: | ---: |
| `dark-hard` | `#272E33` | 8.15 | 4.24 | 3.54 | 5.02 |
| `dark-medium` | `#2D353B` | 7.38 | 3.84 | 3.21 | 4.55 |
| `dark-soft` | `#333C43` | 6.65 | 3.46 | 2.89 | 4.10 |
| `light-hard` | `#FFFBEF` | 5.40 | 2.67 | 2.17 | 2.21 |
| `light-medium` | `#FDF6E3` | 5.18 | 2.56 | 2.08 | 2.12 |
| `light-soft` | `#F3EAD3` | 4.66 | 2.30 | 1.88 | 1.91 |

结论很直接：

- **dark-medium** 是舒适度和可读性最平衡的推荐起点（正文 7.38:1，注释 3.84:1）。
- **light** 家族的 accent 和注释大多低于 WCAG AA 的 4.5:1；最弱的
  `light-soft` accent 只有 1.91:1，正文本身仍在 4.66–5.40 之间。这是上游
  "protect developers' eyes" 的设计取向，不是移植误差。
- 如果可读性优先，选 `dark-hard`，或用 `everforest-theme-override-colors` 把
  `grey1` / `grey0` 调深/调亮。测试只固定"不要低于文档中的包络"，不强迫主题
  达到 AA。

## 支持的包

以下 face 已经显式定义；未列出的包如果遵循 Emacs 的继承约定，通常也会自动
适配。

**Emacs 内置**

`font-lock` / Treesitter、`org` + `outline` + `org-agenda`、`dired`、`eshell`、
`info`、`help`、`compilation`、`diff` / `smerge` / `ediff`、`flymake`、
`eglot`、`flyspell`、`hl-line`、`display-line-numbers`、`show-paren`、`isearch`、
`tab-bar`、`tab-line`、`header-line`、`mode-line`、`minibuffer`、`completions`、
`customize` / `widget`、`term` / `ansi-color`、`whitespace`。

**第三方**

`magit`、`diff-hl`、`git-gutter`、`flycheck`、`vertico`、`corfu`、`company`、
`consult`、`which-key`、`markdown-mode`、`treemacs`、`vundo`、`dashboard`、
`doom-modeline`、`elfeed`、`vterm`、`rainbow-delimiters`、
`highlight-indent-guides`、`helpful`。

Marginalia、Embark 等主要复用 `completions-annotations`、`success`、
`highlight`、`match` 等基础 face，因此不需要单独定义。

## 公开 API

```elisp
;; 当前 frame 对应 family、medium 对比度的完整调色板
(everforest-theme-palette)
;; => ((bg-dim . "#232A2E") (bg0 . "#2D353B") ...)

;; 指定 family / contrast
(everforest-theme-palette 'light 'soft)

;; 取单个颜色
(everforest-theme-color 'green 'dark 'medium)
;; => "#A7C080"

;; 六个主题符号
(everforest-theme-list)

;; 带变体校验和兄弟主题清理的加载
(everforest-theme-load 'medium 'dark t)

;; 配置改变后重新生成 face
(everforest-theme-reload)
```

`everforest-theme-palette` 会应用 `everforest-theme-override-colors`；如果需要
"未经覆盖的上游值"，在调用时把它动态绑定为 `nil`：

```elisp
(let ((everforest-theme-override-colors nil))
  (everforest-theme-color 'bg0 'dark 'hard))
```

## 开发与测试

```sh
make compile   # 字节编译（应为零警告）
make test      # 16 个 ERT 测试
make all       # compile + test
```

测试内容：

1. 六套 background palette 的每个值都与上游 `palette.md` 相等；
2. 正文、注释、accent 的对比度落在文档包络内；
3. 六个变体的 `theme-settings` 里所有 hex 颜色都来自当前调色板；
4. 六个变体都能加载、默认 face 使用正确的 `bg0`/`fg`、face 不重复；
5. `:family` / `:kind` 属性、变体发现与 `theme-choose-variant`、
   `everforest-theme-load` 的兄弟主题清理；
6. 斜体、透明背景、颜色覆盖、公开 API、`everforest-theme-reload`。

预览图（可选，需要 Pillow）：

```sh
make preview PYTHON=/path/to/python-with-pillow
```

`make preview` 先用 Emacs 导出真实调色板，再由 `tools/render-preview.py` 绘制
六格设计预览。脚本默认使用 macOS 的 Menlo 字体，其他平台修改文件顶部的
`FONT_MENLO` 即可。该图不是 Emacs 截图，只用于并排检查颜色关系。

## 已知取舍

- **浅色家族的低对比度**是上游设计，已在前文量化。若需要无障碍合规，请使用
  dark family 或覆盖颜色。
- **绿色选中条**（Corfu、Company、Tab bar）比较抢眼，但这是 Everforest 的
  `PmenuSel` / `TabLineSel` 语义；不习惯可以只覆盖对应 face。
- **Treesitter 字符串**在 Emacs 里和经典字符串共用 face，所以统一为绿色，未
  复刻上游 Treesitter 的 aqua。常量/宏保留 aqua。
- **没有实现 Vim 的 `dim_inactive_windows`**。Emacs 没有按窗口变暗的 face 机制；
  类似效果需要 `dimmer` 之类的外部包，不属于主题职责。
- **没有实现 Vim 的 pmenu/float 风格开关**。Emacs 的补全面板由各包自己的 face
  控制，主题已经给出默认值，用户可按包覆盖。

## License

MIT。代码与 Emacs 适配 © Everforest Emacs contributors；Everforest 配色与原始
设计 © [Sainnhe Park](https://github.com/sainnhe/everforest)，同样以 MIT 发布。
详见 [LICENSE](LICENSE)。
