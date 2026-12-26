import SwiftUI
import WebKit
import Translation
import QuickLook

@main struct WBSBrowserApp: App {
    @StateObject private var model=BrowserModel()
    @StateObject private var account=Account()
    @Environment(\.scenePhase) private var phase
    var body: some Scene {
        WindowGroup {
            BrowserScreen()
                .environmentObject(model).environmentObject(account)
                .preferredColorScheme(model.state.settings.appearance=="dark" ? .dark : model.state.settings.appearance=="light" ? .light : nil)
                .onOpenURL { url in if Address.web(url.absoluteString) != nil { model.newTab(url:url) } }
                .onChange(of:phase) { _,value in if value != .active {model.save()} }
                .task(id:phase) {
                    guard phase == .active else{return}
                    while !Task.isCancelled {
                        await account.sync(model)
                        try? await Task.sleep(for:.seconds(60))
                    }
                }
        }
    }
}
enum Panel:String,Identifiable {case tabs,bookmarks,history,downloads,settings,account,menu,find;var id:String{rawValue}}
struct WebHost:UIViewRepresentable {
    let web:WKWebView
    func makeUIView(context:Context)->WKWebView {web}
    func updateUIView(_ uiView:WKWebView,context:Context){}
}
struct BrowserScreen:View {
    @EnvironmentObject var m:BrowserModel
    @EnvironmentObject var account:Account
    @State private var panel:Panel?
    @State private var hidden=false
    @State private var editShortcut=false
    @State private var shortcutTitle=""
    @State private var shortcutURL=""
    @FocusState private var addressFocus:Bool
    private var accent:Color {
        switch m.state.settings.palette {
        case .coral:return Color(red:1,green:0.49,blue:0.49)
        case .aurora:return .mint
        case .velvet:return .pink
        case .ocean:return .cyan
        case .violet:return .purple
        case .graphite:return .gray
        }
    }
    var body:some View {
        ZStack {
            background
            VStack(spacing:0) {
                if !m.state.settings.bottomBar && !hidden {controls}
                Group {
                    if let tab=m.active,tab.url != nil {
                        if let web=m.views[tab.id] {WebHost(web:web).id(tab.id)}
                        else {Color.clear.onAppear{_=m.prepare(tab.id)}}
                    } else {home}
                }.frame(maxWidth:.infinity,maxHeight:.infinity)
                if m.state.settings.bottomBar && !hidden {controls}
                if hidden {Button{withAnimation(.easeInOut(duration:0.2)){hidden=false}}label:{Image(systemName:"chevron.up").padding(8)}.buttonStyle(.bordered).padding(5)}
            }
            if let notice=m.notice {
                VStack { Text(notice).font(.footnote.weight(.medium)).padding(.horizontal,16).padding(.vertical,10).background(.regularMaterial,in:Capsule()).onTapGesture{m.notice=nil};Spacer() }.padding(.top,12).allowsHitTesting(true)
            }
        }
        .tint(accent)
        .sheet(item:$panel){p in NavigationStack { sheet(p).navigationTitle(title(p)).navigationBarTitleDisplayMode(.inline).toolbar {ToolbarItem(placement:.confirmationAction){Button(m.l("Готово","Done")){panel=nil}}} }.presentationDragIndicator(.visible)}
        .fullScreenCover(isPresented:Binding(get:{!m.state.settings.accepted},set:{_ in})){onboarding}
        .translationPresentation(isPresented:$m.translation,text:m.selectedText)
        .quickLookPreview($m.savedPage)
        .alert(m.l("Быстрый доступ","Quick access"),isPresented:$editShortcut) {
            TextField(m.l("Название","Name"),text:$shortcutTitle);TextField("https://",text:$shortcutURL)
            Button(m.l("Добавить","Add")) {if let url=Address.web(shortcutURL){m.state.shortcuts.append(Bookmark(url:url.absoluteString,title:shortcutTitle.isEmpty ? url.host ?? "" : shortcutTitle));m.save()}}
            Button(m.l("Отмена","Cancel"),role:.cancel){}
        }
        .task(id:m.notice) { if let notice=m.notice,notice.contains("заклад") || notice.contains("Bookmark") { try? await Task.sleep(for:.milliseconds(850));if !Task.isCancelled,m.notice==notice {m.notice=nil} }}
    }
    var background:some View {
        ZStack {
            Color(red:0.08,green:0.08,blue:0.12)
            if m.state.settings.wallpaper, let ui=resource(m.state.settings.palette == .aurora ? "wbs_wall_aurora" : m.state.settings.palette == .velvet ? "wbs_wall_velvet" : "wbs_wall_portal","webp") {
                Image(uiImage:ui).resizable().scaledToFill().ignoresSafeArea().overlay(.black.opacity(0.1))
            } else {LinearGradient(colors:[accent.opacity(0.30),.black],startPoint:.topTrailing,endPoint:.bottomLeading).ignoresSafeArea()}
        }.ignoresSafeArea()
    }
    func resource(_ name:String,_ ext:String)->UIImage? {Bundle.main.url(forResource:name,withExtension:ext).flatMap{UIImage(contentsOfFile:$0.path)}}
    var wordmark:some View { (Text("WB").foregroundColor(.white)+Text("S").foregroundColor(Color(red:0.69,green:0.55,blue:1))).font(.custom("ANS-Regular",size:55,relativeTo:.largeTitle)).fontWeight(.semibold) }
    var home:some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing:22) {
                    HStack {Spacer();Button{panel = .account}label:{
                        HStack(spacing:8){if let avatar=account.avatar{Image(uiImage:avatar).resizable().scaledToFill().frame(width:28,height:28).clipShape(Circle())}else{Image(systemName:"person.crop.circle").font(.title2)}
                            if !account.nickname.isEmpty{Text(account.nickname).lineLimit(1)}
                        }.padding(9).background(.ultraThinMaterial,in:Capsule()).foregroundStyle(.white)
                    }}
                    Spacer(minLength:12)
                    if m.state.settings.clock {TimelineView(.periodic(from:.now,by:1)){ctx in VStack(spacing:4){Text(ctx.date,style:.time).font(.system(size:44,weight:.light,design:.rounded)).monospacedDigit();Text(ctx.date,format:.dateTime.weekday(.wide).day().month(.wide)).font(.subheadline)}.foregroundStyle(.white)}}
                    wordmark
                    if let city=m.state.settings.weatherCity,!city.isEmpty {WeatherCard(city:city)}
                    HStack(spacing:10){Image(systemName:"magnifyingglass").foregroundStyle(.secondary);TextField(m.l("Поиск или адрес","Search or address"),text:$m.address).textInputAutocapitalization(.never).autocorrectionDisabled().focused($addressFocus).submitLabel(.go).onSubmit{submit()};Button{submit()}label:{Image(systemName:"arrow.right.circle.fill").font(.title2).foregroundStyle(accent)}}
                        .padding(14).background(.regularMaterial,in:RoundedRectangle(cornerRadius:23))
                    LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:12),count:max(3,min(6,m.state.settings.columns))),spacing:16) {
                        ForEach(m.state.shortcuts){s in
                            Button{m.go(s.url)}label:{VStack(spacing:7){shortcutIcon(s).frame(width:49,height:49).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:16));Text(s.title).font(.caption).lineLimit(1)}.frame(maxWidth:.infinity).foregroundStyle(.white)}
                                .contextMenu {Button(role:.destructive){m.state.shortcuts.removeAll{$0.id==s.id};m.save()}label:{Label(m.l("Удалить","Remove"),systemImage:"trash")}}
                        }
                        Button{shortcutTitle="";shortcutURL="";editShortcut=true}label:{VStack(spacing:7){Image(systemName:"plus").font(.title3).frame(width:49,height:49).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:16));Text(m.l("Добавить","Add")).font(.caption)}.foregroundStyle(.white)}
                    }
                    Spacer(minLength:8)
                    Link(destination:URL(string:"https://github.com/woparh/wbs-browser")!){HStack(spacing:12){Image(systemName:"star.circle.fill").font(.title2).foregroundStyle(.yellow);VStack(alignment:.leading,spacing:4){Text("WBS Browser").font(.subheadline.weight(.semibold));Text(m.l("Поддержать проект на GitHub","Support the project on GitHub")).font(.caption).foregroundStyle(.secondary)};Spacer();Image(systemName:"arrow.up.right").font(.caption)}}.padding(14).background(.regularMaterial,in:RoundedRectangle(cornerRadius:19))
                }.padding(24).frame(minHeight:geo.size.height)
            }.scrollIndicators(.hidden)
        }
    }
    @ViewBuilder func shortcutIcon(_ s:Bookmark)->some View {
        let map=["WBS":"wbs_site_mark","YouTube":"site_youtube","Twitch":"site_twitch","Telegram":"site_telegram","Discord":"site_discord"]
        if let n=map[s.title],let i=resource(n,n=="wbs_site_mark" ? "webp" : "png") {Image(uiImage:i).resizable().scaledToFit().padding(10)}
        else {Text(String(s.title.prefix(1)).uppercased()).font(.title2.weight(.semibold))}
    }
    func submit(){addressFocus=false;m.go(m.address)}
    var controls:some View {
        VStack(spacing:8){
            if m.loading{ProgressView(value:m.progress).tint(accent)}
            HStack(spacing:10){
                Image(systemName:m.active?.isPrivate==true ? "eye.slash" : "magnifyingglass").foregroundStyle(.secondary)
                TextField(m.l("Поиск или адрес","Search or address"),text:$m.address).textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.webSearch).submitLabel(.go).focused($addressFocus).onSubmit{submit()}
                Button{if m.loading {m.web?.stopLoading();m.loading=false}else{m.web?.reload()}}label:{Image(systemName:m.loading ? "xmark":"arrow.clockwise")}.buttonStyle(.plain)
                Button{m.toggleBookmark()}label:{Image(systemName:m.state.bookmarks.contains(where:{$0.url==m.active?.url}) ? "star.fill":"star").foregroundStyle(.yellow)}.buttonStyle(.plain)
            }.padding(11).background(.regularMaterial,in:Capsule())
            HStack {
                tile("chevron.left",m.l("Назад","Back")){ if m.web?.canGoBack==true {m.web?.goBack()}else{m.home()} }
                tile("chevron.right",m.l("Вперёд","Forward")){m.web?.goForward()}
                tile("house",m.l("Главная","Home")){m.home()}
                Button{m.capture();panel = .tabs}label:{Text("\(m.state.tabs.count)").font(.system(size:13,weight:.semibold,design:.rounded)).frame(width:25,height:25).overlay(RoundedRectangle(cornerRadius:7).stroke(lineWidth:1.5)).frame(maxWidth:.infinity,minHeight:44)}.accessibilityLabel(m.l("Вкладки","Tabs"))
                tile("ellipsis",m.l("Меню","Menu")){panel = .menu}
            }.foregroundStyle(.primary)
        }.padding(.horizontal,12).padding(.vertical,8).background(.ultraThinMaterial)
    }
    func tile(_ icon:String,_ label:String,action:@escaping()->Void)->some View {Button(action:action){Image(systemName:icon).font(.system(size:19,weight:.medium)).frame(maxWidth:.infinity,minHeight:44)}.accessibilityLabel(label)}
    func title(_ p:Panel)->String {switch p {case .tabs:return m.l("Вкладки","Tabs");case .bookmarks:return m.l("Закладки","Bookmarks");case .history:return m.l("История","History");case .downloads:return m.l("Загрузки","Downloads");case .settings:return m.l("Настройки","Settings");case .account:return m.l("Аккаунт WBS","WBS Account");case .menu:return m.l("Меню","Menu");case .find:return m.l("Поиск на странице","Find in page")}}
    @ViewBuilder func sheet(_ p:Panel)->some View {
        switch p {
        case .tabs:TabPanel()
        case .bookmarks:BookmarkPanel()
        case .history:List(m.state.history){v in Button{panel=nil;m.go(v.url)}label:{VStack(alignment:.leading){Text(v.title);Text(v.url).font(.caption).foregroundStyle(.secondary).lineLimit(1)}}}
        case .downloads:DownloadPanel()
        case .settings:SettingsPanel()
        case .account:AccountPanel()
        case .find:FindPanel()
        case .menu:List {
            ForEach([Panel.bookmarks,.history,.downloads,.settings,.account],id:\.self){target in Button{panel=target}label:{Label(title(target),systemImage:target == .bookmarks ? "bookmark" : target == .history ? "clock" : target == .downloads ? "arrow.down.circle" : target == .settings ? "gearshape" : "person.crop.circle")}}
            Button{panel=nil;m.newTab(privateMode:true)}label:{Label(m.l("Приватная вкладка","Private tab"),systemImage:"eye.slash")}
            Button{panel = .find}label:{Label(m.l("Найти на странице","Find in page"),systemImage:"magnifyingglass")}
            Button{panel=nil;m.selection(false)}label:{Label(m.l("Найти выделенный текст","Search selected text"),systemImage:"text.magnifyingglass")}
            Button{panel=nil;m.selection(true)}label:{Label(m.l("Перевести выделенное","Translate selection"),systemImage:"translate")}
            if let raw=m.active?.url,let u=Address.web(raw){ShareLink(item:u){Label(m.l("Поделиться","Share"),systemImage:"square.and.arrow.up")}}
            if m.active?.isPrivate == false,m.active?.url != nil {Button{panel=nil;m.saveOfflinePDF()}label:{Label(m.l("Сохранить страницу офлайн (PDF)","Save page offline (PDF)"),systemImage:"doc.badge.plus")}}
            Button{panel=nil;hidden=true}label:{Label(m.l("Скрыть панель","Hide controls"),systemImage:"rectangle.expand.vertical")}
        }
        }
    }
    var onboarding:some View {
        ZStack{background;VStack(spacing:22){Spacer();wordmark;Text("Browser").font(.title2).foregroundStyle(.white)
            Picker(m.l("Язык","Language"),selection:$m.state.settings.language){Text("Русский").tag("ru");Text("English").tag("en")}.pickerStyle(.segmented)
            Text(m.l("Выберите язык. Перед началом ознакомьтесь с политикой конфиденциальности и лицензией.","Choose a language. Read the privacy policy and license before using the browser.")).foregroundStyle(.white).multilineTextAlignment(.center)
            Link(m.l("Конфиденциальность","Privacy"),destination:URL(string:"https://github.com/woparh/wbs-browser/blob/main/PRIVACY.md")!)
            Link(m.l("Лицензия","License"),destination:URL(string:"https://github.com/woparh/wbs-browser/blob/main/LICENSE")!)
            Button{m.state.settings.accepted=true;m.save();m.sound("start")}label:{Text(m.l("Принять и продолжить","Accept and continue")).frame(maxWidth:.infinity).padding(10)}.buttonStyle(.borderedProminent)
            Spacer()
        }.padding(28)}
    }
}
