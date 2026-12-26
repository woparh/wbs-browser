import SwiftUI
import WebKit
import QuickLook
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
    var body:some View {
        List {
            Section(m.l("Закладки телефона","Phone bookmarks")){rows("phone")}
            DisclosureGroup(isExpanded:$showComputer){rows("computer")}label:{Label(m.l("Компьютер","Computer"),systemImage:"folder")}
        }.searchable(text:$search)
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
    var body:some View {
        Form {
            Section{Text(m.l("Синхронизация только закладок. История, вкладки, пароли и cookies не отправляются.","Bookmarks only. History, tabs, passwords and cookies are not uploaded."))}
            if a.linked {
                Section{if !a.nickname.isEmpty{Text(a.nickname).font(.headline)}
                    Button(m.l("Получить закладки","Import bookmarks")){Task{await a.refresh(m)}}
                    Button(m.l("Отправить закладки телефона","Upload phone bookmarks")){confirmUpload=true}
                    Button(m.l("Отключить аккаунт","Disconnect"),role:.destructive){revoke=true}
                }
            }else if let ticket=a.ticket {
                Section{Text(ticket.code).font(.system(.largeTitle,design:.monospaced)).textSelection(.enabled);Link(m.l("Подтвердить на сайте WBS","Confirm on WBS website"),destination:URL(string:ticket.confirm_url)!);Button(m.l("Проверить привязку","Check connection")){Task{await a.poll();if a.linked{await a.refresh(m)}}}}
            }else{Button(m.l("Привязать WBS аккаунт","Connect WBS account")){Task{await a.begin()}}}
            if a.busy{ProgressView()};if !a.message.isEmpty{Text(a.message).font(.caption)}
        }.task{if a.linked{await a.refresh(m)}}
            .confirmationDialog(m.l("Отправить безопасные ссылки закладок в аккаунт WBS?","Upload eligible bookmark links to WBS?"),isPresented:$confirmUpload){Button(m.l("Отправить","Upload")){Task{await a.upload(m)}}}
            .confirmationDialog(m.l("Отключить аккаунт?","Disconnect account?"),isPresented:$revoke){Button(m.l("Отключить","Disconnect"),role:.destructive){Task{await a.revoke()}}}
    }
}
