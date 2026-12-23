import AppKit

/// Which of the three folder looks an icon uses.
enum Look: String, CaseIterable, Codable, Identifiable { case colour, graphite, blue
  var id: String { rawValue }
  var title: String { self == .colour ? "Colour" : self == .graphite ? "Graphite" : "Blue" } }

struct Hue { let id: String, title: String; let L: Double, C: Double, h: Double }
let hues: [Hue] = [
  Hue(id:"orange",title:"Orange",L:0.70,C:0.135,h:44), Hue(id:"red",title:"Red",L:0.63,C:0.165,h:26), Hue(id:"pink",title:"Pink",L:0.68,C:0.135,h:10),
  Hue(id:"magenta",title:"Magenta",L:0.65,C:0.135,h:340), Hue(id:"purple",title:"Purple",L:0.66,C:0.12,h:292), Hue(id:"indigo",title:"Indigo",L:0.60,C:0.13,h:272),
  Hue(id:"ocean",title:"Ocean",L:0.64,C:0.12,h:250), Hue(id:"teal",title:"Teal",L:0.70,C:0.085,h:190), Hue(id:"green",title:"Green",L:0.70,C:0.105,h:138),
  Hue(id:"lime",title:"Lime",L:0.83,C:0.135,h:118), Hue(id:"yellow",title:"Yellow",L:0.80,C:0.105,h:82), Hue(id:"brown",title:"Brown",L:0.56,C:0.065,h:55),
  Hue(id:"paper",title:"Paper",L:0.91,C:0.018,h:85), Hue(id:"stone",title:"Stone",L:0.76,C:0.008,h:80), Hue(id:"slate",title:"Slate",L:0.47,C:0.010,h:265), Hue(id:"ink",title:"Ink",L:0.30,C:0.005,h:265)]
func hue(_ id: String) -> Hue { hues.first { $0.id == id } ?? hues[0] }

struct Symbol: Identifiable { let id: String, sf: String, hue: String, words: String; var scale = 1.0 }
private func s(_ id: String,_ sf: String,_ hue: String,_ words: String = "",_ scale: Double = 1) -> Symbol { Symbol(id:id,sf:sf,hue:hue,words:words,scale:scale) }
/// "mark:" loads a picture from Resources, "" is a plain folder, everything else is an SF Symbol.
let symbols: [Symbol] = [
  s("Plain","","orange","empty blank default"),
  s("Film","film.fill","orange","video movie"), s("Clapper","movieclapper.fill","orange","video scene take"), s("Camcorder","video.fill","orange","video recording"),
  s("Player","play.rectangle.fill","orange","youtube video"), s("Record","record.circle","orange","capture obs"), s("TV","tv.fill","orange","screen show"),
  s("Cut","scissors","orange","edit editing"), s("Captions","captions.bubble.fill","orange","subtitles"), s("Effects","wand.and.stars","orange","vfx after effects motion"),
  s("Reel","rectangle.portrait.on.rectangle.portrait.fill","orange","shorts vertical instagram tiktok"), s("Replay","gobackward","orange","loop"),
  s("Music","music.note","pink","song audio"), s("Playlist","music.note.list","pink","songs"), s("Album","opticaldisc.fill","pink","record cd cover"),
  s("Headphones","headphones","pink","listening"), s("Microphone","music.microphone","pink","voice vocal recording"), s("Waveform","waveform","pink","sound audio"),
  s("Speaker","speaker.wave.2.fill","pink","sound effects sfx"), s("Mixer","slider.vertical.3","pink","mix levels"), s("Guitars","guitars.fill","pink","band"), s("Piano","pianokeys","pink","keys midi"),
  s("Photo","photo.fill","yellow","picture image"), s("Photos","photo.stack.fill","yellow","pictures images"), s("Camera","camera.fill","yellow","photography"),
  s("Palette","paintpalette.fill","yellow","art design colour"), s("Brush","paintbrush.pointed.fill","yellow","art draw photoshop"), s("Pencil","pencil.and.ruler.fill","yellow","design draft layout"),
  s("Layers","square.3.layers.3d","yellow","psd photoshop"), s("Type","textformat","yellow","font typography"), s("Cube","cube.fill","yellow","3d blender model"), s("Screenshot","camera.viewfinder","yellow","capture"),
  s("Matcha","leaf.fill","green","leaf minecraft tea plant"), s("Controller","gamecontroller.fill","green","game steam"), s("Arcade","arcade.stick.console.fill","green","game retro"),
  s("Trophy","trophy.fill","green","award win"), s("Flag","flag.checkered","green","race finish"), s("Dice","dice.fill","green","game board"), s("Mod","puzzlepiece.extension.fill","green","plugin addon puzzle"),
  s("Shield","shield.fill","green","defence guard"), s("Target","scope","green","aim shooter"), s("Map","map.fill","green","world explore"), s("Mountain","mountain.2.fill","green","climb getting over it"), s("Tree","tree.fill","green","nature forest"),
  s("Shop","cart.fill","teal","store ecommerce buy"), s("Storefront","storefront.fill","teal","shop client"), s("Bag","bag.fill","teal","shop order"), s("Briefcase","briefcase.fill","teal","work client job"),
  s("Drop","drop.fill","teal","extract oil supplement inca"), s("Megaphone","megaphone.fill","teal","banner ad marketing"), s("Radio","radio.fill","teal","hitradio broadcast"), s("Gift","gift.fill","teal","christmas present"), s("People","person.2.fill","teal","people team clients"),
  s("Sparkles","sparkles","purple","ai claude codex"), s("Brain","brain.fill","purple","ai model"), s("Chat","bubble.left.and.bubble.right.fill","purple","messages chatgpt conversation"), s("Quote","quote.bubble.fill","purple","reply speech"), s("Idea","lightbulb.fill","purple","concept research"), s("Atom","atom","purple","science experiment"), s("Drama","theatermasks.fill","purple","masks acting drama"),
  s("Hammer","hammer.fill","slate","build tool make"), s("Code","chevron.left.forwardslash.chevron.right","slate","dev script web"), s("Terminal","terminal.fill","slate","shell command"), s("Gear","gearshape.fill","slate","settings config"),
  s("Wrench","wrench.and.screwdriver.fill","slate","tools repair fix"), s("Chip","cpu.fill","slate","hardware native"), s("Keyboard","keyboard.fill","slate","typing"), s("Mouse","computermouse.fill","slate","logitech yenkee"),
  s("Display","display","slate","screen monitor mac"), s("Phone","iphone","slate","ios mobile"), s("Globe","globe","slate","web site internet safari"), s("Link","link","slate","url connection"), s("Bolt","bolt.fill","slate","fast power"), s("Server","server.rack","slate","mcp nas network"), s("Bug","ladybug.fill","slate","debug diagnostics crash"),
  s("Download","arrow.down.circle.fill","ocean","downloads"), s("Document","doc.text.fill","ocean","file paper text"), s("Notes","note.text","ocean","writing plan"), s("Book","book.fill","ocean","read reference research"), s("Calendar","calendar","ocean","date plan"),
  s("Signature","signature","ocean","sign contract"), s("ID","person.text.rectangle.fill","ocean","identity card dokumenty"), s("School","graduationcap.fill","ocean","study learn"), s("Home","house.fill","ocean","personal"), s("Person","person.fill","ocean","me profile"),
  s("Card","creditcard.fill","ocean","payment bank"), s("Money","banknote.fill","green","income invoice"), s("Chart","chart.bar.fill","ocean","stats estimate"),
  s("Medical","cross.case.fill","red","health doctor"), s("Heart","heart.fill","red","love favourite"), s("Flame","flame.fill","red","hot deep fried"), s("Food","fork.knife","red","eat recipe"), s("Star","star.fill","yellow","favourite best"), s("Sun","sun.max.fill","yellow","day summer"),
  s("Moon","moon.fill","indigo","night"), s("Bird","bird.fill","indigo","penguin animal"), s("Cat","cat.fill","indigo","animal pet"), s("Plane","airplane","indigo","travel trip"), s("Car","car.fill","indigo","drive carry"), s("Balloon","balloon.2.fill","magenta","childhood party birthday"), s("Smile","face.smiling.inverse","magenta","meme funny joke"),
  s("Archive","archivebox.fill","stone","old box storage"), s("Tray","tray.full.fill","stone","inbox assets"), s("Backup","externaldrive.fill","stone","disk drive save"), s("History","clock.arrow.circlepath","stone","old versions time"), s("Lock","lock.fill","stone","private secure sensitive"), s("Trash","trash.fill","stone","delete cleanup"), s("Shipping","shippingbox.fill","brown","release package"), s("Coffee","cup.and.saucer.fill","brown","break cafe")] + extras()
/// A private build can add its own marks: Personal/marks.json lists [name, picture, hue, search words, size], with the pictures next to it as mark-<picture>.png.
private func extras() -> [Symbol] { guard let u=Bundle.main.url(forResource:"marks",withExtension:"json"), let d=try? Data(contentsOf:u), let l=try? JSONDecoder().decode([[String]].self,from:d) else {return []}
  return l.filter{$0.count==5}.map{ s($0[0],"mark:"+$0[1],$0[2],$0[3],Double($0[4]) ?? 1) } }
func symbol(_ id: String) -> Symbol? { symbols.first { $0.id == id } }

struct Icon: Hashable, Identifiable { var look: Look; var symbol: String; var hue: String? = nil
  var id: String { "\(look.rawValue)/\(symbol)/\(hue ?? "-")" } }
/// Every ready-made icon in the grid.
func gallery(_ look: Look) -> [Icon] {
  let marks = symbols.dropFirst().filter(available).map { Icon(look:look,symbol:$0.id) }
  switch look {
  case .colour: return hues.map { Icon(look:look,symbol:"Plain",hue:$0.id) } + marks
  default: return [Icon(look:look,symbol:"Plain")] + marks } }
