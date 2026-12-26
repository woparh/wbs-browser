import SwiftUI
import WebKit
import QuickLook
import UniformTypeIdentifiers
struct TabPanel:View {
    @EnvironmentObject var m:BrowserModel
    @Environment(\.dismiss) var dismiss
    @State private var privateMode=false
    @State private var query=""
    var body:some View {
        VStack {
            Picker("",selection:$privateMode){Text(m.l("Обычные","Normal")).tag(false);Text(m.l("Приватные","Private")).tag(true)}.pickerStyle(.segmented).padding(.horizontal)
            ScrollView {
                LazyVGrid(columns:[GridItem(.adaptive(minimum:145),spacing:12)],spacing:14){
                    ForEach(m.state.tabs.filter{$0.isPrivate==privateMode && (query.isEmpty || ($0.title+" "+($0.url ?? "")).localizedCaseInsensitiveContains(query))}.sorted{$0.pinned && !$1.pinned}){tab in
                        VStack(alignment:.leading,spacing:6){
                            HStack{if tab.pinned{Image(systemName:"pin.fill").font(.caption)};Text(tab.title.isEmpty ? m.l("Новая вкладка","New tab"):tab.title).lineLimit(1).font(.caption);Spacer();Button{m.close(tab.id)}label:{Image(systemName:"xmark.circle.fill").imageScale(.large)}.buttonStyle(.plain).accessibilityLabel(m.l("Закрыть","Close"))}
                            Button{m.select(tab.id);dismiss()}label:{
                                ZStack{RoundedRectangle(cornerRadius:12).fill(.quaternary);if let preview=m.previews[tab.id]{Image(uiImage:preview).resizable().scaledToFill().clipped()}else{Image(systemName:tab.isPrivate ? "eye.slash":"globe").font(.largeTitle).foregroundStyle(.secondary)}}.frame(height:110).clipShape(RoundedRectangle(cornerRadius:12))
                            }.buttonStyle(.plain)
                            Text(tab.url ?? "").font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }.padding(9).background(.thinMaterial,in:RoundedRectangle(cornerRadius:17)).contextMenu{Button{if let i=m.state.tabs.firstIndex(where:{$0.id==tab.id}) {m.state.tabs[i].pinned.toggle();m.save()}}label:{Label(m.l("Закрепить / открепить","Pin / unpin"),systemImage:"pin")}}
                    }
                }.padding()
            }
            Button{m.newTab(privateMode:privateMode);dismiss()}label:{Label(m.l("Новая вкладка","New tab"),systemImage:"plus").frame(maxWidth:.infinity).padding(7)}.buttonStyle(.borderedProminent).padding()
        }.searchable(text:$query)
    }
}
struct BookmarkPanel:View {
    @EnvironmentObject var m:BrowserModel
    @Environment(\.dismiss) var dismiss
    @State private var search=""
    @State private var showComputer=false
    @State private var importing=false
    @State private var exporting=false
    @State private var info=""
    var body:some View {
        List {
            Section(m.l("Закладки телефона","Phone bookmarks")){rows("phone")}
            DisclosureGroup(isExpanded:$showComputer){rows("computer")}label:{Label(m.l("Компьютер","Computer"),systemImage:"folder")}
        }.searchable(text:$search)
            .toolbar {ToolbarItem(placement:.bottomBar) {Menu {Button(m.l("Импорт HTML","Import HTML")){importing=true};Button(m.l("Экспорт HTML","Export HTML")){exporting=true}} label:{Label(m.l("Импорт и экспорт","Import and export"),systemImage:"square.and.arrow.up.on.square")}}}
            .fileImporter(isPresented:$importing,allowedContentTypes:[.html],allowsMultipleSelection:false){result in
                do {
                    guard let u=try result.get().first else{return}
                    let started=u.startAccessingSecurityScopedResource();defer{if started{u.stopAccessingSecurityScopedResource()}}
                    guard (try u.resourceValues(forKeys:[.fileSizeKey]).fileSize ?? 0)<5_000_000 else{throw URLError(.dataLengthExceedsMaximum)}
                    let html=try String(contentsOf:u,encoding:.utf8)
                    let imported=BookmarkHTML.decode(html)
                    for b in imported where !m.state.bookmarks.contains(where:{$0.url==b.url && $0.group==b.group}){m.state.bookmarks.append(b)}
                    m.save();info=m.l("Импорт завершён","Import complete")+": \(imported.count)"
                }catch{info=m.l("Не удалось импортировать","Import failed")}
            }
            .fileExporter(isPresented:$exporting,document:BookmarkDocument(text:BookmarkHTML.encode(m.state.bookmarks)),contentType:.html,defaultFilename:"WBS-bookmarks"){result in
                if case .failure = result{info=m.l("Не удалось экспортировать","Export failed")}
            }
            .alert(m.l("Закладки","Bookmarks"),isPresented:Binding(get:{!info.isEmpty},set:{if !$0{info=""}})){Button("OK"){info=""}}message:{Text(info)}
    }
    @ViewBuilder func rows(_ group:String)->some View {
        ForEach(m.state.bookmarks.filter{$0.group==group && (search.isEmpty || ($0.title+" "+$0.url).localizedCaseInsensitiveContains(search))}){b in
            Button{m.go(b.url);dismiss()}label:{HStack{Image(systemName:"globe").foregroundStyle(.secondary);VStack(alignment:.leading){Text(b.title).lineLimit(1);Text(b.url).font(.caption).foregroundStyle(.secondary).lineLimit(1)}}}
                .swipeActions{Button(role:.destructive){m.state.bookmarks.removeAll{$0.id==b.id};m.save()}label:{Label(m.l("Удалить","Delete"),systemImage:"trash")}}
        }
    }
}
struct DownloadPanel:View {
    @EnvironmentObject var m:BrowserModel
    @State private var preview:URL?
    var body:some View {
        List {
            ForEach(m.downloads){item in
                HStack{Image(systemName:"doc");VStack(alignment:.leading){Text(item.url.lastPathComponent).lineLimit(2);Text(item.status=="Complete" ? m.l("Готово","Complete") : item.status=="Failed" ? m.l("Ошибка","Failed") : m.l("Загрузка","Downloading")).font(.caption).foregroundStyle(.secondary)};Spacer()
                    if item.status=="Complete"{ShareLink(item:item.url){Image(systemName:"ellipsis.circle")}}
                }.contentShape(Rectangle()).onTapGesture{if item.status=="Complete"{preview=item.url}}
            }
        }.quickLookPreview($preview)
        .overlay{if m.downloads.isEmpty{ContentUnavailableView(m.l("Нет загрузок","No downloads"),systemImage:"arrow.down.circle")}}
    }
}
struct FindPanel:View {
    @EnvironmentObject var m:BrowserModel
    @State private var query=""
    @State private var status=""
    var body:some View {
        Form{TextField(m.l("Текст","Text"),text:$query).onSubmit{find()};Button(m.l("Найти","Find")){find()};Text(status)}
    }
    func find(){guard !query.isEmpty else{return};let c=WKFindConfiguration();c.wraps=true;m.web?.find(query,configuration:c){r in status=r.matchFound ? m.l("Найдено","Found"):m.l("Не найдено","Not found")}}
}
struct SettingsPanel:View {
    @EnvironmentObject var m:BrowserModel
    @State private var clear=false
    var body:some View {
        Form{
            Section(m.l("Оформление","Appearance")){
                Picker(m.l("Тема","Theme"),selection:$m.state.settings.appearance){Text(m.l("Системная","System")).tag("auto");Text(m.l("Светлая","Light")).tag("light");Text(m.l("Тёмная","Dark")).tag("dark")}
                Picker(m.l("Палитра","Palette"),selection:$m.state.settings.palette){ForEach(Palette.allCases,id:\.self){Text($0.rawValue.capitalized).tag($0)}}
                Toggle(m.l("Фоновое изображение","Wallpaper"),isOn:$m.state.settings.wallpaper)
                Toggle(m.l("Часы","Clock"),isOn:$m.state.settings.clock)
                TextField(m.l("Город для погоды (необязательно)","Weather city (optional)"),text:Binding(get:{m.state.settings.weatherCity ?? ""},set:{m.state.settings.weatherCity=$0}))
                Text(m.l("Город передаётся Open-Meteo для прогноза. Геолокация не используется.","City is sent to Open-Meteo for weather. No location access.")).font(.caption).foregroundStyle(.secondary)
                Stepper(m.l("Ярлыков в ряд","Shortcuts per row")+": \(m.state.settings.columns)",value:$m.state.settings.columns,in:3...6)
                Toggle(m.l("Нижняя панель","Bottom toolbar"),isOn:$m.state.settings.bottomBar)
                Toggle(m.l("Звуки","Sounds"),isOn:$m.state.settings.sounds)
            }
            Section(m.l("Браузер","Browser")){
                Picker(m.l("Язык","Language"),selection:$m.state.settings.language){Text("Русский").tag("ru");Text("English").tag("en")}
                Picker(m.l("Поисковая система","Search engine"),selection:$m.state.settings.engine){ForEach(SearchEngine.allCases,id:\.self){Text($0.rawValue.capitalized).tag($0)}}
                Toggle("WBS Guards",isOn:$m.state.settings.guards)
                Text(m.l("Блокировка известных рекламных доменов. Не гарантирует блокировку всей рекламы.","Blocks known ad domains; not all ads are blocked.")).font(.caption).foregroundStyle(.secondary)
                Button(m.l("Очистить историю","Clear history"),role:.destructive){clear=true}
            }
            Section(m.l("О браузере","About")){
                Text("WBS Browser • iOS 0.1.0")
                Link(m.l("Исходный код и обновления","Source and updates"),destination:URL(string:"https://github.com/woparh/wbs-browser")!)
                Link(m.l("Политика конфиденциальности","Privacy policy"),destination:URL(string:"https://github.com/woparh/wbs-browser/blob/main/PRIVACY.md")!)
                Link(m.l("Лицензия","License"),destination:URL(string:"https://github.com/woparh/wbs-browser/blob/main/LICENSE")!)
            }
        }.onChange(of:m.state.settings.guards){_,_ in m.settingsChanged()}.onChange(of:m.state.settings.sounds){_,_ in m.save()}.onDisappear{m.save()}
            .confirmationDialog(m.l("Удалить историю?","Clear browsing history?"),isPresented:$clear){Button(m.l("Удалить","Clear"),role:.destructive){m.state.history=[];m.save()}}
    }
}
struct AccountPanel:View {
    @EnvironmentObject var m:BrowserModel
    @EnvironmentObject var a:Account
    @State private var confirmUpload=false
    @State private var revoke=false
    @State private var enableSync=false
    var body:some View {
        Form {
            Section{Text(m.l("Синхронизация только закладок. История, вкладки, пароли и cookies не отправляются.","Bookmarks only. History, tabs, passwords and cookies are not uploaded."))}
            if a.linked {
                Section{if !a.nickname.isEmpty{Text(a.nickname).font(.headline)}
                    Toggle(m.l("Автоматическая синхронизация","Automatic sync"),isOn:Binding(get:{a.automatic},set:{enabled in if enabled{enableSync=true}else{a.enableAutomatic(false)}}))
                    Button(m.l("Получить закладки","Import bookmarks")){Task{await a.refresh(m)}}
                    Button(m.l("Отправить закладки телефона","Upload phone bookmarks")){confirmUpload=true}
                    Button(m.l("Отключить аккаунт","Disconnect"),role:.destructive){revoke=true}
                }
            }else if let ticket=a.ticket {
                Section{Text(ticket.code).font(.system(.largeTitle,design:.monospaced)).textSelection(.enabled);Link(m.l("Подтвердить на сайте WBS","Confirm on WBS website"),destination:URL(string:ticket.confirm_url)!);Button(m.l("Проверить привязку","Check connection")){Task{await a.poll();if a.linked{await a.refresh(m)}}}}
            }else{Button(m.l("Привязать WBS аккаунт","Connect WBS account")){Task{await a.begin()}}}
            if a.busy{ProgressView()};if !a.message.isEmpty{Text(a.message).font(.caption)}
        }.task{if a.linked{await a.refresh(m)}}
            .confirmationDialog(m.l("Синхронизировать добавления и удаления закладок между устройствами?","Sync bookmark additions and removals between devices?"),isPresented:$enableSync){Button(m.l("Включить","Enable")){a.enableAutomatic(true);Task{await a.sync(m)}}}
            .confirmationDialog(m.l("Отправить безопасные ссылки закладок в аккаунт WBS?","Upload eligible bookmark links to WBS?"),isPresented:$confirmUpload){Button(m.l("Отправить","Upload")){Task{await a.upload(m)}}}
            .confirmationDialog(m.l("Отключить аккаунт?","Disconnect account?"),isPresented:$revoke){Button(m.l("Отключить","Disconnect"),role:.destructive){Task{await a.revoke()}}}
    }
}

struct BookmarkDocument:FileDocument {
    static var readableContentTypes:[UTType]{[.html]}
    var text:String
    init(text:String){self.text=text}
    init(configuration:ReadConfiguration)throws{text=String(decoding:configuration.file.regularFileContents ?? Data(),as:UTF8.self)}
    func fileWrapper(configuration:WriteConfiguration)throws->FileWrapper{FileWrapper(regularFileWithContents:Data(text.utf8))}
}
struct WeatherCard:View {
    @EnvironmentObject var m:BrowserModel
    let city:String
    @State private var temperature:String?
    @State private var place=""
    @State private var unavailable=false
    struct Location:Decodable{let name:String;let latitude:Double;let longitude:Double}
    struct Locations:Decodable{let results:[Location]?}
    struct Report:Decodable{struct Current:Decodable{let temperature_2m:Double;let weather_code:Int};let current:Current}
    var body:some View {
        HStack(spacing:12){Image(systemName:"cloud.sun").font(.title2).foregroundStyle(.white);VStack(alignment:.leading,spacing:4){Text(place.isEmpty ? city:place).lineLimit(1).font(.subheadline.weight(.semibold));Text(unavailable ? m.l("Нет данных","Unavailable"):m.l("Погода","Weather")).font(.caption).foregroundStyle(.secondary)};Spacer();if let temperature{Text(temperature).font(.title2.monospacedDigit())}else if !unavailable{ProgressView()}}
            .padding(14).foregroundStyle(.white).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:20))
            .task(id:city){await fetch()}
    }
    func fetch() async {
        temperature=nil;unavailable=false;place=""
        do {
            try await Task.sleep(for:.milliseconds(350))
            var u=URLComponents(string:"https://geocoding-api.open-meteo.com/v1/search")!;u.queryItems=[URLQueryItem(name:"name",value:String(city.prefix(100))),URLQueryItem(name:"count",value:"1"),URLQueryItem(name:"language",value:m.state.settings.language)]
            let config=URLSessionConfiguration.ephemeral;config.httpShouldSetCookies=false;config.timeoutIntervalForRequest=10
            let session=URLSession(configuration:config,delegate:NoRedirect(),delegateQueue:nil);defer{session.finishTasksAndInvalidate()}
            let (d,r)=try await session.data(from:u.url!);guard (r as? HTTPURLResponse)?.statusCode==200,let loc=try JSONDecoder().decode(Locations.self,from:d).results?.first else{throw URLError(.badServerResponse)}
            var weather=URLComponents(string:"https://api.open-meteo.com/v1/forecast")!;weather.queryItems=[URLQueryItem(name:"latitude",value:String(loc.latitude)),URLQueryItem(name:"longitude",value:String(loc.longitude)),URLQueryItem(name:"current",value:"temperature_2m,weather_code")]
            let (wd,wr)=try await session.data(from:weather.url!);guard (wr as? HTTPURLResponse)?.statusCode==200 else{throw URLError(.badServerResponse)}
            let result=try JSONDecoder().decode(Report.self,from:wd)
            if !Task.isCancelled{temperature=String(format:"%.0f°",result.current.temperature_2m);place=loc.name}
        }catch{if !Task.isCancelled{unavailable=true}}
    }
}
