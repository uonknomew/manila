import AppKit
// Draws the real macOS folder (Apple's own back flap + front flap layers) in any colour, with a mark pressed into it.
struct Lab { var L: Double, a: Double, b: Double }
func lin(_ c: Double)->Double { c <= 0.04045 ? c/12.92 : pow((c+0.055)/1.055,2.4) }
func gam(_ c: Double)->Double { let x=max(0,min(1,c)); return x <= 0.0031308 ? x*12.92 : 1.055*pow(x,1/2.4)-0.055 }
func toLab(_ r: Double,_ g: Double,_ b: Double)->Lab { let R=lin(r),G=lin(g),B=lin(b)
 let l=cbrt(0.4122214708*R+0.5363325363*G+0.0514459929*B), m=cbrt(0.2119034982*R+0.6806995451*G+0.1073969566*B), s=cbrt(0.0883024619*R+0.2817188376*G+0.6299787005*B)
 return Lab(L:0.2104542553*l+0.7936177850*m-0.0040720468*s,a:1.9779984951*l-2.4285922050*m+0.4505937099*s,b:0.0259040371*l+0.7827717662*m-0.8086757660*s) }
func toRGB(_ c: Lab)->(Double,Double,Double){ let l=pow(c.L+0.3963377774*c.a+0.2158037573*c.b,3),m=pow(c.L-0.1055613458*c.a-0.0638541728*c.b,3),s=pow(c.L-0.0894841775*c.a-1.2914855480*c.b,3)
 return (gam(4.0767416621*l-3.3077115913*m+0.2309699292*s),gam(-1.2684380046*l+2.6097574011*m-0.3413193965*s),gam(-0.0041960863*l-0.7034186147*m+1.7076147010*s)) }
struct Tint { let name: String; let L: Double, C: Double, h: Double; var glyphLight=false; var keep=false }   // OKLCH of the front flap's middle
func bitmap(_ px: Int)->NSBitmapImageRep { let r=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:px,pixelsHigh:px,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:px*4,bitsPerPixel:32)!; return r }
func draw(_ r: NSBitmapImageRep,_ f:()->Void){ NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:r); NSGraphicsContext.current!.imageInterpolation = .high; f(); NSGraphicsContext.restoreGraphicsState() }
let base = Lab(L:0.755,a:-0.075,b:-0.085)
func recolour(_ r: NSBitmapImageRep,_ t: Tint){ if t.keep {return}
 let p=r.bitmapData!, n=r.pixelsWide*r.pixelsHigh; let ca=cos(t.h * .pi/180), sa=sin(t.h * .pi/180)
 for i in 0..<n { let q=p+i*4; let A=Double(q[3])/255; if A==0 {continue}
  let c=toLab(Double(q[0])/255/A,Double(q[1])/255/A,Double(q[2])/255/A); let C0=0.105
  let d=c.L-0.755; let L=max(0,min(1,t.L+d*(t.L<0.5 ? 0.85:1.0))); let k=hypot(c.a,c.b)/C0; let C=t.C*min(1.35,max(0.5,k))
  let o=toRGB(Lab(L:L,a:C*ca,b:C*sa)); q[0]=UInt8(o.0*A*255+0.5); q[1]=UInt8(o.1*A*255+0.5); q[2]=UInt8(o.2*A*255+0.5) } }
enum Mark { case none, sym(String), mask(NSImage), photo(CGImage) }
let front = NSRect(x:0.054,y:0.147,width:0.892,height:0.588)   // unit square, from Apple's front flap
func markMask(_ m: Mark,_ px: Int,_ scale: Double)->NSBitmapImageRep? {
 let P=Double(px); let c=NSPoint(x:(front.midX)*P,y:(front.midY)*P); let box=NSSize(width:0.50*P*scale,height:0.40*P*scale); let r=bitmap(px)
 func put(_ im: NSImage){ let k=min(box.width/im.size.width,box.height/im.size.height); let w=im.size.width*k,h=im.size.height*k; draw(r){ im.draw(in:NSRect(x:c.x-w/2,y:c.y-h/2,width:w,height:h)) } }
 switch m { case .none, .photo: return nil
 case .mask(let i): put(i)
 case .sym(let n): guard let i=NSImage(systemSymbolName:n,accessibilityDescription:nil)?.withSymbolConfiguration(.init(pointSize:300,weight:.medium)) else { FileHandle.standardError.write("missing symbol \(n)\n".data(using:.utf8)!); return nil }; put(i) }
 return r }
let space=CGColorSpace(name:CGColorSpace.sRGB)!
func ctx(_ px: Int)->CGContext { let c=CGContext(data:nil,width:px,height:px,bitsPerComponent:8,bytesPerRow:px*4,space:space,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!; c.interpolationQuality = .high; return c }
private var cache:[String:CGImage]=[:]
/// Apple's own folder pieces, read from macOS while running (nothing of Apple's ships with this app).
private let apple: [String:CGImage] = { var r=[String:CGImage](); for n in ["BackFlap","FrontFlap"] { if let c=copyAppleFolderLayer(n) { r[n]=c.takeRetainedValue() } }; return r }()
var folderPiecesFound: Bool { apple.count==2 }
func layer(_ n: String,_ px: Int,_ t: Tint)->CGImage { let key="\(n)\(px)\(t.L)\(t.C)\(t.h)\(t.keep)"; if let c=cache[key] {return c}
 let r=bitmap(px); if let a=apple[n] { NSGraphicsContext.saveGraphicsState(); let g=NSGraphicsContext(bitmapImageRep:r)!; g.cgContext.interpolationQuality = .high; g.cgContext.draw(a,in:CGRect(x:0,y:0,width:px,height:px)); NSGraphicsContext.restoreGraphicsState() }
 recolour(r,t); cache[key]=r.cgImage!; return r.cgImage! }
func col(_ L: Double,_ C: Double,_ h: Double,_ a: Double=1)->CGColor { let o=toRGB(Lab(L:L,a:C*cos(h * .pi/180),b:C*sin(h * .pi/180))); return CGColor(srgbRed:o.0,green:o.1,blue:o.2,alpha:a) }
func fill(_ m: CGImage,_ c: CGColor,_ px: Int,blur: CGFloat=0)->CGImage { let k=ctx(px), R=CGRect(x:0,y:0,width:px,height:px)
 if blur>0 { k.setShadow(offset:CGSize(width:CGFloat(px)*2,height:0),blur:blur,color:c); k.draw(m,in:R.offsetBy(dx:-CGFloat(px)*2,dy:0)); return k.makeImage()! }
 k.draw(m,in:R); k.setBlendMode(.sourceIn); k.setFillColor(c); k.fill(R); return k.makeImage()! }
func folder(_ t: Tint,_ m: Mark,_ px: Int=1024,scale: Double=1,glyph: Tint?=nil,strength: Double=1)->NSImage {
 let R=CGRect(x:0,y:0,width:px,height:px), P=CGFloat(px); let back=layer("BackFlap",px,t), frontI=layer("FrontFlap",px,t); let o=ctx(px)
 o.saveGState(); o.setShadow(offset:CGSize(width:0,height:-P*0.009),blur:P*0.024,color:CGColor(gray:0,alpha:0.32)); o.draw(back,in:R); o.restoreGState()
 // the front flap's own soft shadow, only on the back flap
 let sh=ctx(px); sh.draw(fill(frontI,CGColor(gray:0,alpha:0.20),px,blur:P*0.014),in:R); sh.setBlendMode(.destinationIn); sh.draw(back,in:R); o.draw(sh.makeImage()!,in:R)
 o.draw(frontI,in:R)
 if case .photo(let ph)=m { // fill the front flap, keep its corners, light edge and shading
  let b=CGRect(x:0.03*P,y:0.13*P,width:0.94*P,height:0.62*P), w=CGFloat(ph.width),h=CGFloat(ph.height),q=max(b.width/w,b.height/h); let c=ctx(px); c.draw(frontI,in:R); c.setBlendMode(.sourceIn); c.draw(ph,in:CGRect(x:b.midX-w*q/2,y:b.midY-h*q/2,width:w*q,height:h*q)); o.draw(c.makeImage()!,in:R)
  let e=ctx(px); e.setFillColor(gray:0,alpha:1); e.fill(R); e.setBlendMode(.destinationOut); e.draw(frontI,in:R); let l=ctx(px); l.draw(fill(e.makeImage()!,CGColor(gray:1,alpha:0.75),px,blur:P*0.006),in:R.offsetBy(dx:0,dy:-P*0.002)); l.setBlendMode(.destinationIn); l.draw(frontI,in:R); o.draw(l.makeImage()!,in:R) }
 if let mr=markMask(m,px,scale) { let mk=mr.cgImage!
  let g=glyph ?? t, H=t.keep ? 229:t.h
  if t.glyphLight {
   o.draw(fill(mk,CGColor(gray:1,alpha:0.16),px,blur:P*0.004),in:R.offsetBy(dx:0,dy:-P*0.004))
   o.draw(fill(mk,g.keep ? col(0.80,0.10,229):col(g.L,g.C,g.h),px),in:R)
  } else {
   o.draw(fill(mk,CGColor(gray:1,alpha:0.36),px,blur:P*0.0055),in:R.offsetBy(dx:0,dy:-P*0.0045))
   o.draw(fill(mk,frontPatch(frontI,px),px,R),in:R)
   o.draw(fill(mk,col(0.22,t.keep ? 0.06:min(0.06,t.C*0.6),H,(t.keep ? 0.24:t.L<0.5 ? 0.5:0.29)*strength),px),in:R) }
  // inner shade along the upper edges
  let iv=ctx(px); iv.setFillColor(gray:0,alpha:1); iv.fill(R); iv.setBlendMode(.destinationOut); iv.draw(mk,in:R); let hole=iv.makeImage()!
  let sd=ctx(px); sd.draw(fill(hole,CGColor(gray:0,alpha:1),px,blur:P*0.006),in:R.offsetBy(dx:0,dy:-P*0.003)); sd.setBlendMode(.destinationIn); sd.draw(mk,in:R)
  o.saveGState(); o.setAlpha(t.glyphLight ? 0.18:0.16); o.draw(sd.makeImage()!,in:R); o.restoreGState() }
 let r=NSBitmapImageRep(cgImage:o.makeImage()!); let i=NSImage(size:NSSize(width:px,height:px)); i.addRepresentation(r); return i }
// the flap's own surface showing through the mark, so the glow never brightens the inside
func frontPatch(_ f: CGImage,_ px: Int)->CGImage { f }
func fill(_ m: CGImage,_ f: CGImage,_ px: Int,_ R: CGRect)->CGImage { let k=ctx(px); k.draw(m,in:R); k.setBlendMode(.sourceIn); k.draw(f,in:R); return k.makeImage()! }

private var marks:[String:NSImage]=[:]
func mark(_ sy: Symbol)->Mark { if sy.sf.isEmpty {return .none}; guard sy.sf.hasPrefix("mark:") else {return .sym(sy.sf)}
 let n="mark-"+sy.sf.dropFirst(5); if let i=marks[n] {return .mask(i)}; guard let u=Bundle.main.url(forResource:n,withExtension:"png"),let i=NSImage(contentsOf:u) else {return .none}; marks[n]=i; return .mask(i) }
private let graphite=Tint(name:"Graphite",L:0.385,C:0.006,h:265,glyphLight:true), blue=Tint(name:"Blue",L:0,C:0,h:0,keep:true)
let drawing=DispatchQueue(label:"manila.draw",qos:.userInitiated)   // the caches above belong to this queue
private var owns:[String:Mark]=[:]
private func ownMark(_ n: String)->Mark { if let m=owns[n] {return m}; let u=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Manila/Own/"+n.dropFirst(4))
 guard let i=NSImage(contentsOf:u), let c=i.cgImage(forProposedRect:nil,context:nil,hints:nil) else {return .none}
 let t=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:64,pixelsHigh:64,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:256,bitsPerPixel:32)!; draw(t){ i.draw(in:NSRect(x:0,y:0,width:64,height:64)) }
 var clear=0; for k in 0..<4096 where t.bitmapData![k*4+3]<128 { clear+=1 }
 let m: Mark = clear>200 ? .mask(i):.photo(c); owns[n]=m; return m }
func render(_ i: Icon,_ px: Int)->NSImage { let isOwn=i.symbol.hasPrefix("own:"); let sy=symbol(i.symbol) ?? symbols[0]; let h=hue(i.hue ?? (isOwn ? "ink":sy.hue)); let mk=isOwn ? ownMark(i.symbol):mark(sy); let small=px<=36
 let g=Tint(name:"",L:h.id=="ink" ? 0.95:max(0.80,h.L+0.06),C:h.C,h:h.h); let scale=sy.scale*(small ? 1.16:1), st=small ? 1.35:1.0
 switch i.look { case .graphite: return folder(graphite,mk,px,scale:scale,glyph:g)
 case .blue: return folder(blue,mk,px,scale:scale,strength:st)
 case .colour: return folder(Tint(name:h.id,L:h.L,C:h.C,h:h.h,glyphLight:h.id=="ink"),mk,px,scale:scale,glyph:g,strength:st) } }
/// All the sizes Finder asks for, each drawn at its own size.
func finderIcon(_ i: Icon)->NSImage { let o=NSImage(size:NSSize(width:512,height:512))
 for (pt,k) in [(16,1),(16,2),(32,1),(32,2),(128,1),(128,2),(256,1),(256,2),(512,1),(512,2)] { let r=render(i,pt*k).representations[0]; r.size=NSSize(width:pt,height:pt); o.addRepresentation(r) }
 return o }

func available(_ sy: Symbol)->Bool { !sy.sf.hasPrefix("mark:") || Bundle.main.url(forResource:"mark-"+sy.sf.dropFirst(5),withExtension:"png") != nil }
