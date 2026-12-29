# AweLike

一个和 Awe 类似的第三方抖音客户端，从零写的 SwiftUI 工程，iOS 26+。
Peng 没有 Xcode，所以这个工程是为**云端编译**准备的：传到 GitHub，用 GitHub Actions 的云端 Mac 编出未签名的 IPA，再用自己的证书签名安装。

> 和 Awe 的关系：只参考了它的功能清单和编译办法（XcodeGen + `xcodebuild CODE_SIGNING_ALLOWED=NO`），源码、图标、资源都是新写的，没有复制 Awe 的代码。

## 功能

- **视频流**：推荐 / 关注 / 同城 / 直播四个 Tab，竖屏上下滑，自动播放 / 离开暂停，进度条。
- **倍速**：0.5x / 1x / 1.5x / 2x 菜单，长按 2 倍速加速，松手恢复。
- **双击点赞**：双击出大红心；右侧点赞、评论、收藏、分享栏。
- **弹幕**：滚动弹幕层，可以自己发弹幕（只在本地显示，不发服务器）。
- **画中画**：视频页的 PiP 按钮，`AVPictureInPictureController`。
- **听抖音**：把视频流当歌单，只播声音，后台播放、锁屏切上下条、定时停止（15 / 30 / 60 分钟）。
- **搜索**：搜索框 + 结果列表。
- **评论**：评论弹窗，列表、回复结构、点赞、发评论（未登录仅本地显示）。
- **登录**：占位页，讲清楚登录方式和封号风险，暂不做真登录。

## 液态玻璃（Liquid Glass，iOS 26+）

对标 Awe 的玻璃效果，做法在 `AweLike/Views/Shared/Glass.swift`：

- **用的 API**：iOS 26 的 SwiftUI 原生 `.glassEffect(.regular.tint(.white.opacity(0.12)).interactive(), in: 形状)`。这是真正的液态玻璃材质，不是普通的半透明：玻璃会折射、放大背后的视频内容，边缘有清晰的高光，按下去有玻璃的缩放反馈。
- **回退**：iOS 26 以下用 `.ultraThinMaterial`，就是普通毛玻璃，没有折射和高光。判断在 `glassCapsule() / glassCircle() / glassRounded()` 里，用 `#available(iOS 26, *)` 分支。
- **用在哪些地方**：
  - 视频页顶部切换栏（推荐 / 关注 / 同城 / 直播）→ 玻璃胶囊，`FeedView.swift`
  - 右侧操作栏（点赞 / 评论 / 收藏 / 分享、倍速、画中画、听抖音）→ 玻璃圆形按钮，`VideoCell.swift`
  - 底部作者信息区 + 弹幕输入框 → 玻璃圆角矩形，`VideoCell.swift`
  - 评论弹窗的输入框和关闭按钮 → 玻璃圆角 / 圆形，`CommentsSheet.swift`
  - 搜索框 → 玻璃圆角矩形，`SearchView.swift`
  - 听抖音的播放控制条 → 玻璃胶囊，`ListenView.swift`
  - 直播列表的“进入”按钮 → 玻璃胶囊，`LiveView.swift`

## 视频源：真实还是示例

- 先尝试抖音网页端接口，接口清单和参数见 `AweLike/Services/DouyinWebAPI.swift`（推荐流 `aweme/v1/web/tab/feed/`、搜索 `search/item/`、评论 `comment/list/`、用户作品 `aweme/post/`）。这些接口要 cookie / msToken，未登录基本拿不到数据，抖音一改版也可能失效。
- 请求失败自动回落到内置示例视频（Google 公开示例视频桶的 Big Buck Bunny 等），保证不登录也能跑起来、能试倍速 / 弹幕 / 画中画。示例视频不是抖音的真实内容。
- 真实推荐流的解析在 `FeedService.fetchRealFeed()` 里留了 TODO，字段是 `aweme_list` 下的 `aweme_id / desc / author.nickname / video.play_addr.url_list / statistics`，这是以后加功能的第一步。

## 怎么编出 IPA（没有 Xcode 也能编）

### 云端编（推荐）
1. 把这个文件夹传到 GitHub（新建仓库，把文件都传上去）。
2. 打开仓库的 Actions，找到 `build`，点 Run workflow（或 push 到 main 就会自动跑）。
3. 跑完在 Actions 页面下载 Artifact `AweLike`，里面就是未签名的 `AweLike.ipa`。
4. 用 LCSign / SideStore / AltStore，拿自己的证书签名安装。需要 iOS 26 以上。

### 本地编（有 Mac + Xcode 27 才能用）
```sh
brew install xcodegen
scripts/build-ipa.sh   # 产物是 build/AweLike.ipa（未签名）
```

## 怎么加功能

- 加一个新页面：在 `AweLike/Views/` 下新建一个 Swift 文件，在 `ContentView.swift` 的 Tab 里挂上去。
- 接真实推荐流：改 `FeedService.fetchRealFeed()`，按上面说的字段解析 `aweme_list`。
- 真登录：在 `LoginView.swift` 里加 WKWebView 打开 `https://www.douyin.com/login`，登录成功后把 cookie 存进钥匙串，`FeedService` 请求时带上。
- 改版本号：`project.yml` 里的 `MARKETING_VERSION`，打标签 `v0.2.0` 时要和它一致（workflow 会校验）。

## 风险

- 第三方客户端有封号风险，抖音改版可能导致功能失效。建议用小号，不要在第三方客户端里做营销、频繁操作。
- 不要把自己的 cookie / token 写进代码或发给别人。

## 许可

GPL-3.0，见 LICENSE。与抖音、字节跳动无关，仅供学习研究。
