import SwiftUI

struct HomeView: View {
    @Binding var selection: Tab
    @State private var showOnboarding = false
    @State private var selectedFeed: String = "推荐"
    private let feedTabs = ["推荐", "最新", "同城"]
    private let posts = [
        HomePost(
            title: "🇮🇹 答应我！去意大利五渔村一定要这样玩（附避雷建议）",
            tags: ["海岸", "攻略"],
            author: "Wanderer_KeYi",
            likes: "♡ 3.2w",
            imageURL: "https://images.unsplash.com/photo-1516483638261-f4dbaf036963?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 230,
            detail: PostDetailData(
                title: "🇮🇹 答应我！去意大利五渔村一定要这样玩（附避雷建议）",
                subtitle: "环球旅行中",
                authorName: "Wanderer_KeYi",
                authorAvatarURL: "https://i.pravatar.cc/150?u=ke_yi",
                publishedText: "昨天 18:20",
                paragraphs: [
                    "五渔村真的不是随便拍拍都好看！如果你没找对角度，只会看到人挤人的火车站... 整理了这篇三天两夜深度游攻略，建议收藏。✨",
                    "🚂 关于通票：买 Levanto 到 La Spezia 的火车通票最划算。\n📸 最佳机位：Manarola 的日落是无敌的，建议下午 4 点就去观景台占位。"
                ],
                tags: ["#意大利旅游", "#五渔村攻略", "#治愈系风景"],
                images: [
                    "https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1491557345352-5929e343eb89?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1516483638261-f4dbaf036963?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "文中提到的路线",
                routeSubtitle: "已自动识别 4 个打卡点",
                routePoints: [
                    CGPoint(x: 0.12, y: 0.72),
                    CGPoint(x: 0.42, y: 0.32),
                    CGPoint(x: 0.66, y: 0.62),
                    CGPoint(x: 0.9, y: 0.38)
                ],
                routeWaypoints: [
                    RouteSeed(name: "Riomaggiore", latitude: 23.6568, longitude: 116.6225),
                    RouteSeed(name: "Manarola 日落点", latitude: 23.6579, longitude: 116.6282),
                    RouteSeed(name: "Corniglia 观景台", latitude: 23.6621, longitude: 116.6326),
                    RouteSeed(name: "Vernazza 海风广场", latitude: 23.6665, longitude: 116.6384)
                ],
                likeCount: "3.2w",
                bookmarkCount: "1.5w",
                commentCount: "128",
                commentPreviewAuthor: "探险家Momo",
                commentPreviewText: "楼主写的太详细了！刚好下周要去，地图功能太实用了吧！"
            )
        ),
        HomePost(
            title: "潮州古城慢慢走：早茶、古巷与一场细雨",
            tags: ["人文", "2日"],
            author: "临街日记",
            likes: "♡ 234",
            imageURL: "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 210,
            detail: PostDetailData(
                title: "潮州古城慢慢走：早茶、古巷与一场细雨",
                subtitle: "细雨慢行",
                authorName: "临街日记",
                authorAvatarURL: "https://i.pravatar.cc/150?u=chaozhou",
                publishedText: "今天 09:12",
                paragraphs: [
                    "这趟路线更适合慢下来。早餐从牌坊街的粿条开始，午后在古巷里听檐角滴水。",
                    "傍晚的广济桥灯光非常柔，别忘了沿江步道散步 20 分钟。"
                ],
                tags: ["#潮州旅行", "#古城慢游", "#人文气息"],
                images: [
                    "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1516483638261-f4dbaf036963?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "雨中漫步路线",
                routeSubtitle: "已自动识别 3 个打卡点",
                routePoints: [
                    CGPoint(x: 0.15, y: 0.6),
                    CGPoint(x: 0.48, y: 0.35),
                    CGPoint(x: 0.82, y: 0.55)
                ],
                routeWaypoints: [
                    RouteSeed(name: "牌坊街早茶铺", latitude: 23.6624, longitude: 116.6332),
                    RouteSeed(name: "古巷雨声", latitude: 23.6601, longitude: 116.6298),
                    RouteSeed(name: "广济桥夜灯", latitude: 23.6574, longitude: 116.6254)
                ],
                likeCount: "234",
                bookmarkCount: "86",
                commentCount: "32",
                commentPreviewAuthor: "桥下听雨",
                commentPreviewText: "广济桥那段太美了，准备周末照着走一遍！"
            )
        ),
        HomePost(
            title: "汕头一日轻食路线：粿条、沙茶面与海边咖啡",
            tags: ["美食", "轻量"],
            author: "潮汐慢行",
            likes: "♡ 89",
            imageURL: "https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 170,
            detail: PostDetailData(
                title: "汕头一日轻食路线：粿条、沙茶面与海边咖啡",
                subtitle: "胃口轻盈",
                authorName: "潮汐慢行",
                authorAvatarURL: "https://i.pravatar.cc/150?u=shantou",
                publishedText: "昨天 14:05",
                paragraphs: [
                    "如果你只有一天，建议把食物与海风放在同一条线上。",
                    "上午来一碗沙茶面，午后换成海边的手冲咖啡，傍晚再回市区吃粿条。"
                ],
                tags: ["#汕头美食", "#轻食路线", "#海边咖啡"],
                images: [
                    "https://images.unsplash.com/photo-1516483638261-f4dbaf036963?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "轻食补给线",
                routeSubtitle: "已自动识别 3 个打卡点",
                routePoints: [
                    CGPoint(x: 0.1, y: 0.7),
                    CGPoint(x: 0.5, y: 0.5),
                    CGPoint(x: 0.88, y: 0.3)
                ],
                routeWaypoints: [
                    RouteSeed(name: "老牌沙茶面", latitude: 23.3558, longitude: 116.6804),
                    RouteSeed(name: "海边咖啡店", latitude: 23.3476, longitude: 116.6962),
                    RouteSeed(name: "傍晚粿条摊", latitude: 23.3602, longitude: 116.6938)
                ],
                likeCount: "89",
                bookmarkCount: "41",
                commentCount: "11",
                commentPreviewAuthor: "海风不散",
                commentPreviewText: "这一条线路太适合周末了，感谢分享！"
            )
        ),
        HomePost(
            title: "南澳岛日落 3 处绝佳机位，避开人潮的节奏",
            tags: ["海岛", "日落"],
            author: "海风",
            likes: "♡ 512",
            imageURL: "https://images.unsplash.com/photo-1491557345352-5929e343eb89?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 190,
            detail: PostDetailData(
                title: "南澳岛日落 3 处绝佳机位，避开人潮的节奏",
                subtitle: "岛屿落日",
                authorName: "海风",
                authorAvatarURL: "https://i.pravatar.cc/150?u=nanao",
                publishedText: "前天 18:40",
                paragraphs: [
                    "别再只扎堆在桥头，沿海公路还有更安静的观景点。",
                    "建议提前 40 分钟到达，带上一杯柠檬苏打，等海面慢慢变金。"
                ],
                tags: ["#南澳岛", "#日落机位", "#海岛慢游"],
                images: [
                    "https://images.unsplash.com/photo-1491557345352-5929e343eb89?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "日落机位路线",
                routeSubtitle: "已自动识别 3 个打卡点",
                routePoints: [
                    CGPoint(x: 0.12, y: 0.62),
                    CGPoint(x: 0.55, y: 0.28),
                    CGPoint(x: 0.88, y: 0.58)
                ],
                routeWaypoints: [
                    RouteSeed(name: "南澳大桥", latitude: 23.4192, longitude: 117.0104),
                    RouteSeed(name: "海岸公路机位", latitude: 23.4258, longitude: 117.0432),
                    RouteSeed(name: "日落观景坡", latitude: 23.4339, longitude: 117.0661)
                ],
                likeCount: "512",
                bookmarkCount: "173",
                commentCount: "49",
                commentPreviewAuthor: "橘子海",
                commentPreviewText: "机位太好用了，拍到了最柔的霞光。"
            )
        ),
        HomePost(
            title: "夜色里的汕头：小公园与海滨长廊轻步行",
            tags: ["夜景", "1.5小时"],
            author: "微光漫步",
            likes: "♡ 1.2k",
            imageURL: "https://images.unsplash.com/photo-1516483638261-f4dbaf036963?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 230,
            detail: PostDetailData(
                title: "夜色里的汕头：小公园与海滨长廊轻步行",
                subtitle: "夜行记",
                authorName: "微光漫步",
                authorAvatarURL: "https://i.pravatar.cc/150?u=nightwalk",
                publishedText: "昨晚 21:30",
                paragraphs: [
                    "晚风出来后，汕头的老街就像开了柔焦。",
                    "先在小公园听街头乐队，再沿海滨长廊走一段，回程买一杯热豆花。"
                ],
                tags: ["#汕头夜景", "#城市漫步", "#微光路线"],
                images: [
                    "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "夜行轻步路线",
                routeSubtitle: "已自动识别 2 个打卡点",
                routePoints: [
                    CGPoint(x: 0.18, y: 0.6),
                    CGPoint(x: 0.82, y: 0.42)
                ],
                routeWaypoints: [
                    RouteSeed(name: "小公园舞台", latitude: 23.3531, longitude: 116.7084),
                    RouteSeed(name: "海滨长廊", latitude: 23.3459, longitude: 116.7156)
                ],
                likeCount: "1.2k",
                bookmarkCount: "538",
                commentCount: "93",
                commentPreviewAuthor: "夜行灯火",
                commentPreviewText: "这条路线很舒服，海边的风太治愈。"
            )
        ),
        HomePost(
            title: "带娃也轻松：揭阳半日亲子路线与舒缓节奏",
            tags: ["亲子", "半日"],
            author: "纸鸢",
            likes: "♡ 326",
            imageURL: "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 200,
            detail: PostDetailData(
                title: "带娃也轻松：揭阳半日亲子路线与舒缓节奏",
                subtitle: "亲子同游",
                authorName: "纸鸢",
                authorAvatarURL: "https://i.pravatar.cc/150?u=family",
                publishedText: "今天 11:20",
                paragraphs: [
                    "带娃的节奏一定要留白，别把行程塞满。",
                    "上午逛儿童友好展馆，中午找一家有儿童餐的咖啡店，下午留一段自由时间。"
                ],
                tags: ["#亲子出游", "#半日路线", "#轻松节奏"],
                images: [
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "亲子舒缓路线",
                routeSubtitle: "已自动识别 2 个打卡点",
                routePoints: [
                    CGPoint(x: 0.2, y: 0.7),
                    CGPoint(x: 0.78, y: 0.42)
                ],
                routeWaypoints: [
                    RouteSeed(name: "亲子友好展馆", latitude: 23.5392, longitude: 116.3648),
                    RouteSeed(name: "午后亲子咖啡", latitude: 23.5341, longitude: 116.3722)
                ],
                likeCount: "326",
                bookmarkCount: "120",
                commentCount: "27",
                commentPreviewAuthor: "暖阳妈妈",
                commentPreviewText: "太需要这种不赶的路线了，感谢分享。"
            )
        ),
        HomePost(
            title: "一条老街的温度：茶馆、灯火与慢调的夜",
            tags: ["古巷", "文化"],
            author: "旧时光",
            likes: "♡ 203",
            imageURL: "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 180,
            detail: PostDetailData(
                title: "一条老街的温度：茶馆、灯火与慢调的夜",
                subtitle: "慢调文化",
                authorName: "旧时光",
                authorAvatarURL: "https://i.pravatar.cc/150?u=oldstreet",
                publishedText: "前天 20:10",
                paragraphs: [
                    "老街最迷人的时刻是傍晚六点，灯火刚亮。",
                    "找一家老茶馆坐半小时，再沿着青石板慢慢走，心会慢下来。"
                ],
                tags: ["#老街夜色", "#茶馆时光", "#文化慢调"],
                images: [
                    "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1516483638261-f4dbaf036963?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "老街慢调路线",
                routeSubtitle: "已自动识别 2 个打卡点",
                routePoints: [
                    CGPoint(x: 0.15, y: 0.65),
                    CGPoint(x: 0.85, y: 0.35)
                ],
                routeWaypoints: [
                    RouteSeed(name: "老街茶馆", latitude: 23.6613, longitude: 116.6266),
                    RouteSeed(name: "青石板小巷", latitude: 23.6588, longitude: 116.6221)
                ],
                likeCount: "203",
                bookmarkCount: "74",
                commentCount: "19",
                commentPreviewAuthor: "茶香路过",
                commentPreviewText: "光是文字就能闻到茶香了。"
            )
        ),
        HomePost(
            title: "潮汕早起路线：寺庙祈福与一碗粥的温度",
            tags: ["慢游", "清晨"],
            author: "早风",
            likes: "♡ 148",
            imageURL: "https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 210,
            detail: PostDetailData(
                title: "潮汕早起路线：寺庙祈福与一碗粥的温度",
                subtitle: "晨间光影",
                authorName: "早风",
                authorAvatarURL: "https://i.pravatar.cc/150?u=morning",
                publishedText: "今天 06:50",
                paragraphs: [
                    "清晨的寺庙很安静，适合慢慢走一圈。",
                    "出来后找一家粥铺坐下，把早风和热气一起收好。"
                ],
                tags: ["#清晨路线", "#寺庙祈福", "#慢游节奏"],
                images: [
                    "https://images.unsplash.com/photo-1516483638261-f4dbaf036963?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "清晨祈福路线",
                routeSubtitle: "已自动识别 2 个打卡点",
                routePoints: [
                    CGPoint(x: 0.12, y: 0.7),
                    CGPoint(x: 0.82, y: 0.45)
                ],
                routeWaypoints: [
                    RouteSeed(name: "清晨寺庙", latitude: 23.6632, longitude: 116.6314),
                    RouteSeed(name: "热粥小铺", latitude: 23.6596, longitude: 116.6273)
                ],
                likeCount: "148",
                bookmarkCount: "62",
                commentCount: "14",
                commentPreviewAuthor: "早起的人",
                commentPreviewText: "这条路线太安静了，适合清晨出发。"
            )
        ),
        HomePost(
            title: "旧城漫步：书店、展馆与傍晚微风",
            tags: ["文艺", "步行"],
            author: "浅白",
            likes: "♡ 96",
            imageURL: "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop",
            imageHeight: 170,
            detail: PostDetailData(
                title: "旧城漫步：书店、展馆与傍晚微风",
                subtitle: "文艺缓行",
                authorName: "浅白",
                authorAvatarURL: "https://i.pravatar.cc/150?u=oldtown",
                publishedText: "昨天 16:30",
                paragraphs: [
                    "一条书店 + 展馆 + 河边微风的路线，适合没有计划的下午。",
                    "别忘了带本小书，找一处台阶坐一会儿。"
                ],
                tags: ["#旧城漫步", "#书店路线", "#傍晚微风"],
                images: [
                    "https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=1200&auto=format&fit=crop",
                    "https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?q=80&w=1200&auto=format&fit=crop"
                ],
                routeTitle: "文艺散步路线",
                routeSubtitle: "已自动识别 3 个打卡点",
                routePoints: [
                    CGPoint(x: 0.14, y: 0.66),
                    CGPoint(x: 0.52, y: 0.38),
                    CGPoint(x: 0.86, y: 0.52)
                ],
                routeWaypoints: [
                    RouteSeed(name: "旧城书店", latitude: 23.6619, longitude: 116.6291),
                    RouteSeed(name: "小型展馆", latitude: 23.6589, longitude: 116.6328),
                    RouteSeed(name: "傍晚河边", latitude: 23.6561, longitude: 116.6362)
                ],
                likeCount: "96",
                bookmarkCount: "35",
                commentCount: "8",
                commentPreviewAuthor: "风里的人",
                commentPreviewText: "这条路线很温柔，周末就去。"
            )
        )
    ]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(greetingTitle)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        Text("告诉我此刻的心情与期待，我们将为你挑一段合适的路。")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Circle()
                        .fill(Color("GlassFill"))
                        .frame(width: 44, height: 44)
                        .overlay(
                            Circle()
                                .stroke(Color("GlassStroke"), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 6)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("为你生成一段柔和的旅程")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("AI")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color("BrandPrimary"))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color("BrandPrimary").opacity(0.18))
                            )
                    }
                    Text("根据你的画像、节奏与预算，生成 3 条可直接应用到地图的路线建议。")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    NavigationLink {
                        TripPlanScenarioView()
                    } label: {
                        Text("现在开始旅程")
                    }
                        .buttonStyle(.plain)
                        .simultaneousGesture(
                            TapGesture().onEnded {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            }
                        )
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .padding(.vertical, 10)
                        .frame(minHeight: 44)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color("GlassFill"))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color("GlassStroke"), lineWidth: 1)
                        )
                        .accessibilityLabel("现在开始旅程")
                }
                .padding()
                .background(glassBackground(cornerRadius: 22))
                .padding(.horizontal)

                Text("画像可在个人页修改")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                
                HStack(spacing: 16) {
                    ForEach(feedTabs, id: \.self) { tab in
                        Button {
                            selectedFeed = tab
                        } label: {
                            VStack(spacing: 6) {
                                Text(tab)
                                    .font(.subheadline)
                                    .fontWeight(selectedFeed == tab ? .semibold : .regular)
                                    .foregroundStyle(selectedFeed == tab ? .primary : .secondary)
                                Rectangle()
                                    .fill(selectedFeed == tab ? Color("BrandPrimary") : Color.clear)
                                    .frame(height: 2)
                                    .cornerRadius(1)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 44)
                        .accessibilityLabel("切换到\(tab)")
                    }
                }
                .padding(.horizontal)
                
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(posts) { post in
                        NavigationLink {
                            PostDetailView(post: post)
                        } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                ZStack(alignment: .bottomLeading) {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.liquidBlue.opacity(0.45), Color.liquidPurple.opacity(0.35)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    AsyncImage(url: URL(string: post.imageURL)) { phase in
                                        if let image = phase.image {
                                            image
                                                .resizable()
                                                .scaledToFill()
                                        } else {
                                            Color.clear
                                        }
                                    }
                                    .accessibilityHidden(true)
                                    HStack(spacing: 6) {
                                        ForEach(post.tags, id: \.self) { tag in
                                            Text(tag)
                                                .font(.caption2)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 4)
                                                .background(
                                                    Capsule()
                                                        .fill(Color.black.opacity(0.35))
                                                )
                                        }
                                    }
                                    .padding(8)
                                }
                                .frame(height: post.imageHeight)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                Text(post.title)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                HStack {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(Color.white.opacity(0.5))
                                            .frame(width: 18, height: 18)
                                        Text(post.author)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(post.likes)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(12)
                            .background(glassBackground(cornerRadius: 16))
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("\(post.title)，作者\(post.author)，\(post.likes)")
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 4)
                
                Text("小贴士：路线只是起点，随时在地图页增删途经点，留些空白给偶遇与风。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }
            .padding(.top, 40)
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingView {
                showOnboarding = false
            }
        }
        .navigationTitle("首页")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var greetingTitle: String {
        if let profile = UserRepository.shared.load() {
            return "你好，\(profile.name)"
        }
        return "Good Morning,\nTraveler"
    }
    
    private func glassBackground(cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color("GlassFill"))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color("GlassStroke"), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 8)
    }
    
}

private struct StatItem: Identifiable {
    let id = UUID()
    let title: String
    let value: String
}

private struct PostDetailView: View {
    let post: HomePost
    @Environment(\.dismiss) private var dismiss
    @State private var isFollowing = false
    
    var body: some View {
        GeometryReader { proxy in
            let heroHeight = min(520, proxy.size.height * 0.62)
            ZStack(alignment: .top) {
                Color(.systemBackground)
                    .ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ImageCarousel(images: post.detail.images, heroHeight: heroHeight)
                            .frame(height: heroHeight)
                            .clipped()
                        ContentBody(detail: post.detail, isFollowing: $isFollowing)
                            .padding(.top, -28)
                    }
                    .padding(.bottom, 24)
                }
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.black.opacity(0.4))
                            .clipShape(Circle())
                    }
                    Spacer()
                    HStack(spacing: 10) {
                        Button {} label: {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 36, height: 36)
                                .background(Color.black.opacity(0.4))
                                .clipShape(Circle())
                        }
                        Button {} label: {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 36, height: 36)
                                .background(Color.black.opacity(0.4))
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, proxy.safeAreaInsets.top + 8)
            }
            .safeAreaInset(edge: .bottom) {
                PostActionBar(detail: post.detail)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct ImageCarousel: View {
    let images: [String]
    let heroHeight: CGFloat
    @State private var selection = 0
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView(selection: $selection) {
                ForEach(images.indices, id: \.self) { index in
                    AsyncImage(url: URL(string: images[index])) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            LinearGradient(
                                colors: [Color.black.opacity(0.2), Color.black.opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: heroHeight)
            .overlay(
                LinearGradient(
                    colors: [Color.black.opacity(0.0), Color.black.opacity(0.45)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            )
            Text("\(selection + 1) / \(max(images.count, 1))")
                .font(.caption2)
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.45))
                .clipShape(Capsule())
                .padding(.trailing, 14)
                .padding(.bottom, 16)
        }
    }
}

private struct ContentBody: View {
    let detail: PostDetailData
    @Binding var isFollowing: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 12) {
                AsyncImage(url: URL(string: detail.authorAvatarURL)) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        Color.gray.opacity(0.2)
                    }
                }
                .frame(width: 44, height: 44)
                .clipShape(Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(detail.authorName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("\(detail.subtitle) · \(detail.publishedText)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isFollowing.toggle()
                    }
                } label: {
                    Text(isFollowing ? "已关注" : "关注")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(isFollowing ? .secondary : Color("BrandPrimary"))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .stroke(isFollowing ? Color.gray.opacity(0.3) : Color("BrandPrimary"), lineWidth: 1)
                        )
                }
            }
            Text(detail.title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
            VStack(alignment: .leading, spacing: 12) {
                ForEach(detail.paragraphs, id: \.self) { paragraph in
                    Text(paragraph)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
            }
            FlowTags(tags: detail.tags)
            SmartMapWidget(detail: detail)
            CommentPreview(author: detail.commentPreviewAuthor, text: detail.commentPreviewText)
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 32)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color(.systemBackground))
        )
        .shadow(color: .black.opacity(0.08), radius: 18, x: 0, y: 10)
    }
}

private struct FlowTags: View {
    let tags: [String]
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(.footnote)
                    .foregroundColor(Color.blue)
            }
        }
    }
}

private struct SmartMapWidget: View {
    let detail: PostDetailData
    @EnvironmentObject private var routeStore: RoutePlanStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(detail.routeTitle)
                        .font(.headline)
                        .fontWeight(.semibold)
                    Text(detail.routeSubtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "map.fill")
                    .foregroundColor(Color.blue)
                    .font(.system(size: 20, weight: .semibold))
            }
            MapRoutePreview(points: detail.routePoints)
                .frame(height: 130)
            RouteStopList(waypoints: detail.routeWaypoints)
            Button {
                applyRouteToMap()
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "tray.and.arrow.down.fill")
                    Text("一键导入我的旅行地图")
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.blue)
                        .shadow(color: Color.blue.opacity(0.35), radius: 10, x: 0, y: 6)
                )
            }
            .buttonStyle(PressScaleButtonStyle())
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.gray.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.gray.opacity(0.12), lineWidth: 1)
        )
    }
    
    private func applyRouteToMap() {
        let seeds = detail.routeWaypoints
        guard seeds.count >= 2 else { return }
        let waypoints = seeds.enumerated().map { index, seed in
            Waypoint(
                name: seed.name,
                latitude: seed.latitude,
                longitude: seed.longitude,
                eta: index == 0 ? "现在" : "待定",
                stayDurationMinutes: 60,
                kind: index == 0 ? .start : (index == seeds.count - 1 ? .end : .stop),
                coordinateSystem: .gcj02,
                isAutoCoordinateSystem: false
            )
        }
        routeStore.replaceWaypoints(waypoints)
        routeStore.mapTabJumpToken += 1
    }
}

private struct MapRoutePreview: View {
    let points: [CGPoint]
    
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let scaled = points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
            ZStack {
                MapDotGrid()
                Path { path in
                    guard scaled.count > 1 else { return }
                    path.move(to: scaled[0])
                    for idx in 1..<scaled.count {
                        let prev = scaled[idx - 1]
                        let current = scaled[idx]
                        let mid = CGPoint(x: (prev.x + current.x) * 0.5, y: (prev.y + current.y) * 0.5 - 18)
                        path.addQuadCurve(to: current, control: mid)
                    }
                }
                .stroke(
                    Color.blue,
                    style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round, dash: [6, 6])
                )
                ForEach(Array(scaled.enumerated()), id: \.offset) { _, point in
                    Circle()
                        .fill(Color("BrandPrimary"))
                        .frame(width: 8, height: 8)
                        .position(point)
                }
                VStack {
                    Spacer()
                    HStack {
                        Text("Route Preview")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.8))
                            .clipShape(Capsule())
                        Spacer()
                    }
                }
                .padding(8)
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.blue.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.blue.opacity(0.2), lineWidth: 1)
            )
        }
    }
}

private struct MapDotGrid: View {
    var body: some View {
        GeometryReader { proxy in
            Canvas { context, size in
                let spacing: CGFloat = 18
                let dot = Path(ellipseIn: CGRect(x: 0, y: 0, width: 2, height: 2))
                for x in stride(from: 0, through: size.width, by: spacing) {
                    for y in stride(from: 0, through: size.height, by: spacing) {
                        context.fill(dot.offsetBy(dx: x, dy: y), with: .color(Color.blue.opacity(0.25)))
                    }
                }
            }
        }
        .opacity(0.6)
    }
}

private struct CommentPreview: View {
    let author: String
    let text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("评论")
                .font(.headline)
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 30, height: 30)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(author)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Image(systemName: "heart")
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.6))
                    }
                    Text(text)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                }
            }
        }
        .padding(.top, 4)
    }
}

private struct RouteStopList: View {
    let waypoints: [RouteSeed]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(waypoints.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 10) {
                    Text("\(index + 1)")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Color("BrandPrimary")))
                    Text(item.name)
                        .font(.footnote)
                        .foregroundStyle(.primary)
                    Spacer()
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.gray.opacity(0.08))
                )
            }
        }
    }
}

private struct PostActionBar: View {
    let detail: PostDetailData
    
    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "bubble.left")
                    .foregroundColor(.secondary)
                Text("说点什么...")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(height: 40)
            .background(Color.gray.opacity(0.12))
            .clipShape(Capsule())
            HStack(spacing: 16) {
                ActionCount(icon: "heart", count: detail.likeCount)
                ActionCount(icon: "star", count: detail.bookmarkCount)
                ActionCount(icon: "bubble.right", count: detail.commentCount)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(Color(.systemBackground))
        .overlay(
            Rectangle()
                .fill(Color.gray.opacity(0.12))
                .frame(height: 1),
            alignment: .top
        )
    }
}

private struct ActionCount: View {
    let icon: String
    let count: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16))
            Text(count)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .foregroundStyle(.primary)
    }
}

private struct PressScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

private struct HomePost: Identifiable {
    let id = UUID()
    let title: String
    let tags: [String]
    let author: String
    let likes: String
    let imageURL: String
    let imageHeight: CGFloat
    let detail: PostDetailData
}

private struct PostDetailData {
    let title: String
    let subtitle: String
    let authorName: String
    let authorAvatarURL: String
    let publishedText: String
    let paragraphs: [String]
    let tags: [String]
    let images: [String]
    let routeTitle: String
    let routeSubtitle: String
    let routePoints: [CGPoint]
    let routeWaypoints: [RouteSeed]
    let likeCount: String
    let bookmarkCount: String
    let commentCount: String
    let commentPreviewAuthor: String
    let commentPreviewText: String
}

private struct RouteSeed: Identifiable {
    let id = UUID()
    let name: String
    let latitude: Double
    let longitude: Double
}
