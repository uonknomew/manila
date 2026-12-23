import SwiftUI
import UniformTypeIdentifiers

let ease=Animation.timingCurve(0.16,0,0,1,duration:0.35)
@MainActor final class Thumbs { static let shared=Thumbs(); private var done:[String:NSImage]=[:]
  func get(_ i: Icon) async->NSImage { if let d=done[i.id] {return d}; let r=await withCheckedContinuation { c in drawing.async { c.resume(returning:render(i,208)) } }; r.size=NSSize(width:104,height:104); done[i.id]=r; return r }
  func ready(_ i: Icon)->NSImage? { done[i.id] } }

struct Cell: View { let icon: Icon; let on: Bool; @State private var im: NSImage?; @State private var over=false; @State private var drop=false; private var store: Store { .shared }
  var title: String { icon.symbol.hasPrefix("own:") ? String(icon.symbol.dropFirst(4).dropLast(9)) : icon.symbol=="Plain" ? (icon.look == .colour ? hue(icon.hue ?? "orange").title:"Plain") : icon.symbol }
  var body: some View {
    Button { store.apply(icon) } label: { VStack(spacing:2) {
      ZStack { if let i=im ?? Thumbs.shared.ready(icon) { Image(nsImage:i).resizable().interpolation(.high) } }.frame(width:88,height:88)
      Text(title).font(.system(size:11.5)).lineLimit(1).foregroundStyle(on ? .primary:.secondary) }
      .padding(.horizontal,4).padding(.bottom,7).frame(maxWidth:.infinity)
      .background(RoundedRectangle(cornerRadius:14,style:.continuous).fill(.primary.opacity(drop ? 0.18:on ? 0.12:over ? 0.06:0)))
      .contentShape(Rectangle()) }
    .buttonStyle(.plain).onHover { h in withAnimation(.easeOut(duration:0.12)) { over=h } }
    .dropDestination(for:URL.self) { u,_ in let f=u.filter(isFolder); guard !f.isEmpty else {return false}; store.apply(icon,to:f); return true } isTargeted: { drop=$0 }
    .contextMenu { if icon.symbol.hasPrefix("own:") { Button("Remove",role:.destructive) { store.removeOwn(icon.symbol) } } }
    .accessibilityLabel("\(title), \(icon.look.title)")
    .task(id:icon.id) { im=await Thumbs.shared.get(icon) } } }

struct Header: View { @Bindable var store: Store; @State private var over=false
  func shown(_ u: URL)->NSImage { _=store.stamp; let i=NSWorkspace.shared.icon(forFile:u.path); i.size=NSSize(width:128,height:128); return i }
  var body: some View { HStack(spacing:22) {
    ZStack { if store.folders.isEmpty { Image(nsImage:NSWorkspace.shared.icon(for:.folder)).resizable().frame(width:112,height:112).opacity(over ? 0.9:0.35) }
      ForEach(Array(store.folders.prefix(3).enumerated()).reversed(),id:\.element) { n,u in Image(nsImage:shown(u)).resizable().interpolation(.high).frame(width:112,height:112).id("\(u.path)\(store.stamp)").offset(x:CGFloat(n)*15,y:CGFloat(n) * -7).opacity(n==0 ? 1:0.75) } }
      .frame(width:146,height:120).scaleEffect(over ? 1.05:1)
    VStack(alignment:.leading,spacing:5) {
      Text(store.folders.isEmpty ? "Drop a folder here":store.folders.count==1 ? store.folders[0].lastPathComponent:"\(store.folders.count) folders").font(.system(size:22,weight:.semibold)).lineLimit(1).truncationMode(.middle)
      Text(store.note ?? (store.folders.isEmpty ? "Or drag it straight onto an icon below.":store.folders.count==1 ? (store.folders[0].deletingLastPathComponent().path as NSString).abbreviatingWithTildeInPath:store.folders.map(\.lastPathComponent).joined(separator:", "))).font(.system(size:13)).foregroundStyle(store.note==nil ? AnyShapeStyle(.secondary):AnyShapeStyle(.orange)).lineLimit(1).truncationMode(.middle)
      HStack(spacing:8) { Button("Choose…") { store.choose() }
        if !store.folders.isEmpty { Button("Default icon") { withAnimation(ease) { store.reset() } } }
        if !store.undoStack.isEmpty { Button("Undo") { withAnimation(ease) { store.undo() } } } }.controlSize(.large).padding(.top,7) }
    Spacer(minLength:0) }
    .padding(.horizontal,24).padding(.top,6).padding(.bottom,16).frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
    .dropDestination(for:URL.self) { u,_ in withAnimation(ease) { store.use(u) }; return true } isTargeted: { t in withAnimation(ease) { over=t } } } }

struct Swatches: View { @Bindable var store: Store
  func c(_ h: Hue)->Color { Color(cgColor:col(h.L,h.C,h.h)) }
  var body: some View { HStack(spacing:7) {
    Button { store.tint=nil } label: { Text("Auto").font(.system(size:12,weight:.medium)).padding(.horizontal,9).frame(height:22).background(Capsule().fill(.primary.opacity(store.tint==nil ? 0.16:0.05))) }.buttonStyle(.plain)
    ForEach(hues,id:\.id) { h in Button { store.tint=store.tint==h.id ? nil:h.id } label: { Circle().fill(c(h)).frame(width:17,height:17).overlay(Circle().strokeBorder(.white.opacity(0.18),lineWidth:0.5)).padding(3).overlay(Circle().strokeBorder(.primary.opacity(store.tint==h.id ? 0.9:0),lineWidth:1.5)).contentShape(Circle()) }.buttonStyle(.plain).accessibilityLabel(h.title) } } } }

struct Main: View { @Bindable var store: Store; var scroll=true
  let cols=[GridItem(.adaptive(minimum:98,maximum:130),spacing:6)]
  var grid: some View { let cur=store.current; return LazyVStack(alignment:.leading,spacing:20) { ForEach(Look.allCases.filter{store.filter==nil || store.filter==$0}) { l in let list=store.icons(l); if !list.isEmpty { VStack(alignment:.leading,spacing:8) {
      if store.filter==nil { Text(l.title).font(.system(size:15,weight:.semibold)).padding(.leading,8) }
      LazyVGrid(columns:cols,spacing:8) { ForEach(list) { Cell(icon:$0,on:cur==$0.id) } } } } }
      if Look.allCases.allSatisfy({ store.icons($0).isEmpty }) { Text("Nothing called “\(store.search)”.").foregroundStyle(.secondary).frame(maxWidth:.infinity).padding(.top,60) } }
      .padding(.horizontal,16).padding(.vertical,16) }
  var body: some View { VStack(spacing:0) { Header(store:store)
      VStack(spacing:12) { HStack(spacing:12) {
        Picker("",selection:$store.filter) { Text("All").tag(Look?.none); ForEach(Look.allCases) { Text($0.title).tag(Look?.some($0)) } }.pickerStyle(.segmented).labelsHidden().fixedSize()
        Spacer(); Button { store.addOwn() } label: { Label("Your picture",systemImage:"plus") }
        TextField("Search",text:$store.search).textFieldStyle(.roundedBorder).frame(width:170) }
        HStack { Swatches(store:store).disabled(store.filter == .blue).opacity(store.filter == .blue ? 0.3:1); Spacer(minLength:0) } }.controlSize(.large).padding(.horizontal,24).padding(.bottom,14)
      Divider()
      if scroll { ScrollView { grid } } else { grid; Spacer(minLength:0) } }
    .frame(minWidth:700,minHeight:480) } }

// The window is made by hand: SwiftUI skips its own when the app is started by a dropped folder or by Finder's right-click item.
@MainActor final class Delegate: NSObject, NSApplicationDelegate {
  private var window: NSWindow?
  func show() { if window==nil { let w=NSWindow(contentRect:NSRect(x:0,y:0,width:880,height:720),styleMask:[.titled,.closable,.miniaturizable,.resizable,.fullSizeContentView],backing:.buffered,defer:false)
      w.title="Manila"; w.titleVisibility = .hidden; w.titlebarAppearsTransparent=true; w.isReleasedWhenClosed=false; w.contentMinSize=NSSize(width:700,height:480)
      let glass=NSVisualEffectView(); glass.material = .underWindowBackground; glass.blendingMode = .behindWindow; let host=NSHostingView(rootView:Main(store:.shared)); host.sizingOptions=[]; host.autoresizingMask=[.width,.height]; glass.addSubview(host); w.contentView=glass; host.frame=glass.bounds
      w.center(); w.setFrameAutosaveName("Manila"); window=w }
    window?.makeKeyAndOrderFront(nil) }
  func applicationDidFinishLaunching(_ n: Notification) { NSApp.servicesProvider=self; NSUpdateDynamicServices(); show() }
  func application(_ a: NSApplication,open u:[URL]) { Store.shared.use(u); show(); a.activate() }
  func applicationShouldHandleReopen(_ a: NSApplication,hasVisibleWindows v: Bool)->Bool { show(); return false }
  func applicationShouldTerminateAfterLastWindowClosed(_ a: NSApplication)->Bool { true }
  @objc func changeIcon(_ p: NSPasteboard,userData: String,error: AutoreleasingUnsafeMutablePointer<NSString>) { if let u=p.readObjects(forClasses:[NSURL.self],options:[.urlReadingFileURLsOnly:true]) as? [URL] { Store.shared.use(u); show(); NSApp.activate() } } }

struct ManilaApp: App { @NSApplicationDelegateAdaptor(Delegate.self) var d
  var body: some Scene { Settings { EmptyView() }
    .commands { CommandGroup(replacing:.appSettings) {}
      CommandGroup(replacing:.undoRedo) { Button("Undo") { withAnimation(ease) { Store.shared.undo() } }.keyboardShortcut("z").disabled(Store.shared.undoStack.isEmpty) }
      CommandGroup(replacing:.newItem) { Button("Choose Folder…") { Store.shared.choose() }.keyboardShortcut("o") } } } }

struct Job: Codable { let path: String; let look: Look; let symbol: String; var hue: String? }
@main enum Entry { @MainActor static func main() { let a=CommandLine.arguments
  if a.count==3, a[1]=="--apply" { var ok=0; for j in try! JSONDecoder().decode([Job].self,from:Data(contentsOf:URL(fileURLWithPath:a[2]))) { let u=URL(fileURLWithPath:j.path); guard isFolder(u), symbol(j.symbol) != nil else { print("skip",j.path); continue }; let i=Icon(look:j.look,symbol:j.symbol,hue:j.hue); if write(finderIcon(i),i.id,u) { ok+=1 } else { print("FAILED",j.path) } }; print("done",ok); return }
  if a.count==4, a[1]=="--sheet", let l=Look(rawValue:a[2]) { let g=gallery(l), n=12, c=168; let H=((g.count+n-1)/n)*c, r=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:n*c,pixelsHigh:H,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    draw(r){ NSColor(white:0.115,alpha:1).setFill(); NSRect(x:0,y:0,width:n*c,height:H).fill(); for (k,i) in g.enumerated() { let x=(k%n)*c,y=H-(k/n+1)*c; render(i,512).draw(in:NSRect(x:x+16,y:y+24,width:136,height:136)); let t=NSAttributedString(string:i.symbol=="Plain" ? (i.hue ?? "plain"):i.symbol,attributes:[.font:NSFont.systemFont(ofSize:14),.foregroundColor:NSColor(white:0.85,alpha:1)]); t.draw(at:NSPoint(x:Double(x)+Double(c)/2-t.size().width/2,y:Double(y)+12)) } }
    try! r.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:a[3])); print(g.count); return }
  if a.count==4, a[1]=="--png" { let p=a[2].split(separator:"/").map(String.init); let i=Icon(look:Look(rawValue:p[0])!,symbol:p[1],hue:p.count>2 && p[2] != "-" ? p[2]:nil); try! (render(i,1024).representations[0] as! NSBitmapImageRep).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:a[3])); return }
  ManilaApp.main() } }
