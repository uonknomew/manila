import AppKit
import UniformTypeIdentifiers

let tagName="com.uonknomew.manila"
let nativeName="com.apple.icon.folder#S"   // what Finder's own "Customize Folder…" writes; it wins over a custom icon
func readX(_ u: URL,_ a: String)->Data? { let n=getxattr(u.path,a,nil,0,0,0); guard n>0 else {return nil}; var d=Data(count:n); let k=d.withUnsafeMutableBytes{ getxattr(u.path,a,$0.baseAddress,n,0,0) }; return k>0 ? d:nil }
func writeX(_ u: URL,_ a: String,_ d: Data?) { if let d { _=d.withUnsafeBytes{ setxattr(u.path,a,$0.baseAddress,d.count,0,0) } } else { removexattr(u.path,a,0) } }
func folderTag(_ u: URL)->String? { readX(u,tagName).flatMap{ String(data:$0,encoding:.utf8) } }
func isFolder(_ u: URL)->Bool { var d: ObjCBool=false; guard FileManager.default.fileExists(atPath:u.path,isDirectory:&d),d.boolValue else {return false}; return !NSWorkspace.shared.isFilePackage(atPath:u.path) }
func hasOwnIcon(_ u: URL)->Bool { FileManager.default.fileExists(atPath:u.appendingPathComponent("Icon\r").path) }
@discardableResult func write(_ i: NSImage?,_ tag: String?,_ u: URL,native: Data?=nil)->Bool { writeX(u,nativeName,native); let ok=NSWorkspace.shared.setIcon(i,forFile:u.path,options:[]); if ok { writeX(u,tagName,tag.map{Data($0.utf8)}) }; return ok }

struct Before { let url: URL, image: NSImage?, tag: String?, native: Data? }

@MainActor @Observable final class Store {
  static let shared=Store()
  var folders:[URL]=[]; var filter: Look?=nil; var tint: String?=nil; var search=""; var note: String?=nil; var stamp=0; var own:[String]=[]; var busy=false
  private(set) var undoStack:[[Before]]=[]
  private var waiting: Icon?=nil

  static let ownDir=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Manila/Own")
  init() { loadOwn() }
  func loadOwn() { own=((try? FileManager.default.contentsOfDirectory(at:Self.ownDir,includingPropertiesForKeys:[.creationDateKey])) ?? []).filter{$0.pathExtension=="png"}.sorted{ ((try? $0.resourceValues(forKeys:[.creationDateKey]))?.creationDate ?? .distantPast) > ((try? $1.resourceValues(forKeys:[.creationDateKey]))?.creationDate ?? .distantPast) }.map{"own:"+$0.lastPathComponent} }

  func use(_ u:[URL]) { let f=u.filter(isFolder); guard !f.isEmpty else { note="Only folders can get a folder icon."; return }; folders=f; note=nil; stamp+=1 }
  var current: String? { let t=Set(folders.map{folderTag($0) ?? ""}); return t.count==1 ? t.first:nil }
  func choose(then i: Icon?=nil) { let p=NSOpenPanel(); p.canChooseFiles=false; p.canChooseDirectories=true; p.allowsMultipleSelection=true; p.prompt="Choose"; p.message=i==nil ? "Pick the folders to change":"Pick the folders that get this icon"
    p.begin { r in guard r == .OK else {return}; MainActor.assumeIsolated { self.use(p.urls); if let i { self.apply(i) } } } }
  func tinted(_ i: Icon)->Icon { var j=i; if let t=tint, i.look != .blue, !(i.look == .colour && i.symbol=="Plain") { j.hue=t }; return j }

  func apply(_ i: Icon,to t:[URL]?=nil) { let to=(t ?? folders).filter(isFolder); if to.isEmpty { choose(then:i); return }
    if t != nil { folders=to }; busy=true
    drawing.async { let im=finderIcon(i); DispatchQueue.main.async { self.finish(to,im,i.id) } } }
  func reset() { finish(folders,nil,nil) }
  private func finish(_ to:[URL],_ im: NSImage?,_ tag: String?) { busy=false; var b:[Before]=[], bad:[String]=[]
    for u in to { let old=Before(url:u,image:hasOwnIcon(u) ? NSWorkspace.shared.icon(forFile:u.path):nil,tag:folderTag(u),native:readX(u,nativeName)); if write(im,tag,u) { b.append(old) } else { writeX(u,nativeName,old.native); bad.append(u.lastPathComponent) } }
    if !b.isEmpty { undoStack.append(b); if undoStack.count>40 { undoStack.removeFirst() } }
    note=bad.isEmpty ? nil:"macOS wouldn’t let me change \(bad.joined(separator:", "))."; stamp+=1 }
  func undo() { guard let b=undoStack.popLast() else {return}; for x in b { write(x.image,x.tag,x.url,native:x.native) }; folders=b.map(\.url); stamp+=1 }

  func addOwn() { let p=NSOpenPanel(); p.allowedContentTypes=[.png,.jpeg,.heic,.tiff,.svg,.webP]; p.allowsMultipleSelection=true; p.message="A cut-out picture gets pressed into the folder. A normal photo gets printed on the front."
    p.begin { r in guard r == .OK else {return}; MainActor.assumeIsolated { self.importOwn(p.urls) } } }
  func importOwn(_ u:[URL]) { try? FileManager.default.createDirectory(at:Self.ownDir,withIntermediateDirectories:true)
    for f in u { guard let i=NSImage(contentsOf:f), i.size.width>0 else { note="I couldn’t read \(f.lastPathComponent)."; continue }
      let k=1024/max(i.size.width,i.size.height); let w=max(1,Int(i.size.width*k)),h=max(1,Int(i.size.height*k)); guard let r=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:w,pixelsHigh:h,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0) else {continue}
      draw(r){ i.draw(in:NSRect(x:0,y:0,width:w,height:h)) }
      try? r.representation(using:.png,properties:[:])?.write(to:Self.ownDir.appendingPathComponent(f.deletingPathExtension().lastPathComponent.replacingOccurrences(of:":",with:"-")+"-"+UUID().uuidString.prefix(4)+".png")) }
    loadOwn() }
  func removeOwn(_ s: String) { try? FileManager.default.trashItem(at:Self.ownDir.appendingPathComponent(String(s.dropFirst(4))),resultingItemURL:nil); loadOwn() }

  func icons(_ l: Look)->[Icon] { let q=search.trimmingCharacters(in:.whitespaces).lowercased(); let mine=own.map{Icon(look:l,symbol:$0)}
    return (mine+gallery(l)).filter { i in q.isEmpty || i.symbol.lowercased().contains(q) || (symbol(i.symbol)?.words ?? "").contains(q) || (i.symbol=="Plain" && (i.hue ?? "").contains(q)) }.map(tinted) }
}
