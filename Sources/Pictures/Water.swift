@testable import Core
import CoreGraphics
import Foundation
import Metal
// The pond's water, worked out by the graphics chip for each point.
private let code = """
#include <metal_stdlib>
using namespace metal;
struct U { float2 R; float T, skyA, cau, seed; float4 deep, mid, skyc, shine, lampc, lamp[4], rip[8]; };
static float h(float2 p){p=fract(p*float2(234.34,435.345));p+=dot(p,p+34.23);return fract(p.x*p.y);}
static float n(float2 p){float2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+float2(1,0)),f.x),mix(h(i+float2(0,1)),h(i+float2(1,1)),f.x),f.y);}
static float fb(float2 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*n(p);p=p*2.03+17.;a*=.5;}return s;}
static float2 md(float2 x,float y){return x-y*floor(x/y);}
static float cs(float2 uv,float t){float2 p=md(uv*6.28318,6.28318)-250.;float2 i=p;float c=1.;for(int k=0;k<5;k++){float q=t*(1.-(3.5/float(k+1)));i=p+float2(cos(q-i.x)+sin(q+i.y),sin(q-i.y)+cos(q+i.x));c+=1./length(float2(p.x/(sin(i.x+q)/.005),p.y/(cos(i.y+q)/.005)));}c/=5.;c=1.17-pow(c,1.4);return clamp(pow(abs(c),8.),0.,1.6);}
struct V { float4 at [[position]]; };
vertex V vs(uint i [[vertex_id]]){float2 a[3]={float2(-1,-1),float2(3,-1),float2(-1,3)};V o;o.at=float4(a[i],0,1);return o;}
fragment float4 fs(V v0 [[stage_in]], constant U& u [[buffer(0)]]){
float2 xy=v0.at.xy,R=u.R;float2 p=xy/R.y;float t=u.T,seed=u.seed;float3 deep=u.deep.rgb,mid=u.mid.rgb,skyc=u.skyc.rgb,shine=u.shine.rgb,lampc=u.lampc.rgb;float2 off=float2(0.);float hl=0.;
for(int i=0;i<8;i++){float4 r=u.rip[i];if(r.w<=0.)continue;float2 d=p-r.xy;float l=length(d)+1e-4;float fr=r.z*.34;float w=sin((l-fr)*78.)*exp(-abs(l-fr)*15.)*exp(-r.z*1.35)*r.w;off+=d/l*w*.016;hl+=w;}
float2 wob=float2(fb(p*2.6+float2(t*.07,seed)),fb(p*2.6+float2(4.+seed,-t*.06)))-.5;float2 q=p+off+wob*.09;
float m1=fb(q*1.5+float2(seed*3.,t*.012));float3 col=mix(deep,mid,smoothstep(.28,.72,m1));
float cl=fb(q*float2(1.15,1.45)+float2(seed*7.+t*.02,2.));float m=smoothstep(.46,.56,cl);col=mix(col,skyc,m*u.skyA*(.72+.28*fb(q*5.+t*.05)));
float ca=cs(q*.62+float2(t*.008,0.),t*.42+seed);float cb=cs(q*.41-float2(0.,t*.006)+.37,t*.3+9.);float vein=pow(1.-abs(fb(q*3.4+wob*1.6+float2(t*.05,-t*.04))*2.-1.),7.);col+=shine*(ca*.9+cb*.8+vein*.34)*u.cau*(.42+.58*m);
for(int i=0;i<4;i++){float4 L=u.lamp[i];if(L.z<=0.)continue;float2 d=q-L.xy;float l=length(d);float f=exp(-l*l/(L.w*L.w));float s=cs(q*.55+wob*.42+float(i)*.3,t*.34+float(i)*5.);float s2=pow(1.-abs(fb(q*4.6+wob*2.6+float2(t*.09,-t*.07)+float(i)*4.)*2.-1.),5.);
col+=lampc*L.z*(f*(.16+s*1.25+.95*s2)+exp(-l*l/(L.w*L.w*.09))*.5);}
col+=hl*shine*.5;float v=1.-smoothstep(.35,1.25,length((xy/R-.5)*float2(1.25,1.5)));col*=mix(.72,1.,v);float mx=max(col.r,max(col.g,col.b));if(mx>.72)col*=(.72+(1.-exp(-(mx-.72)*1.9))*.26)/mx;return float4(col,1.);}
"""
private struct Uniforms { var R = SIMD2<Float>(), T: Float = 0, skyA: Float = 0, cau: Float = 0, seed: Float = 1.7, pad = SIMD2<Float>(), deep = SIMD4<Float>(), mid = SIMD4<Float>(), skyc = SIMD4<Float>(), shine = SIMD4<Float>(), lampc = SIMD4<Float>(), lamp = (SIMD4<Float>(), SIMD4<Float>(), SIMD4<Float>(), SIMD4<Float>()), rip = (SIMD4<Float>(), SIMD4<Float>(), SIMD4<Float>(), SIMD4<Float>(), SIMD4<Float>(), SIMD4<Float>(), SIMD4<Float>(), SIMD4<Float>()) }
private final class Chip { let dev: MTLDevice, q: MTLCommandQueue, pipe: MTLRenderPipelineState
  static let one = Chip()
  init?() { guard let d = MTLCreateSystemDefaultDevice(), let q = d.makeCommandQueue(), let lib = try? d.makeLibrary(source: code, options: nil) else { return nil }; let p = MTLRenderPipelineDescriptor(); p.vertexFunction = lib.makeFunction(name: "vs"); p.fragmentFunction = lib.makeFunction(name: "fs"); p.colorAttachments[0].pixelFormat = .bgra8Unorm; guard let s = try? d.makeRenderPipelineState(descriptor: p) else { return nil }; dev = d; self.q = q; pipe = s } }
/// What the water needs to know about the hour.
protocol Waters { var deep: String { get }; var mid: String { get }; var sky: String { get }; var skyA: Double { get }; var shine: String { get }; var cau: Double { get } }
final class Water { let k: Pic; private var tex: MTLTexture?
  init(_ w: Double, _ h: Double, _ scale: Double) { k = Pic(rnd(w * scale), rnd(h * scale), opaque: true); if let c = Chip.one { let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: k.width, height: k.height, mipmapped: false); d.usage = .renderTarget; d.storageMode = .shared; tex = c.dev.makeTexture(descriptor: d) } }
  private var last: (t: Double, good: Bool, lamps: [Double])?
  /// The water drifts slowly, so unless something has just touched it, it's worked out for every other frame.
  func fresh(_ P: Waters, _ t: Double, _ lamps: [Double], _ rip: [Double]) -> Bool { let busy = stride(from: 3, to: rip.count, by: 4).contains { rip[$0] > 0 }; if let l = last, l.good, t >= l.t, t - l.t < (busy ? 0.001 : 0.05), t > l.t || lamps == l.lamps { return true }; let good = draw(P, t, lamps, rip); last = (t, good, lamps); return good }
  /// Each lamp and ripple is four numbers in a row.
  func draw(_ P: Waters, _ t: Double, _ lamps: [Double], _ rip: [Double]) -> Bool {
    guard let c = Chip.one, let tex, let b = c.q.makeCommandBuffer() else { return false }
    func v(_ s: String) -> SIMD4<Float> { let c = Col(s); return SIMD4(Float(c.r / 255), Float(c.g / 255), Float(c.b / 255), 1) }
    func f(_ l: [Double], _ i: Int) -> SIMD4<Float> { l.count > i * 4 + 3 ? SIMD4(Float(l[i * 4]), Float(l[i * 4 + 1]), Float(l[i * 4 + 2]), Float(l[i * 4 + 3])) : SIMD4() }
    var u = Uniforms(); u.R = SIMD2(Float(k.width), Float(k.height)); u.T = Float(t); u.skyA = Float(P.skyA); u.cau = Float(P.cau); u.deep = v(P.deep); u.mid = v(P.mid); u.skyc = v(P.sky); u.shine = v(P.shine); u.lampc = v("#ff9d3c"); u.lamp = (f(lamps, 0), f(lamps, 1), f(lamps, 2), f(lamps, 3)); u.rip = (f(rip, 0), f(rip, 1), f(rip, 2), f(rip, 3), f(rip, 4), f(rip, 5), f(rip, 6), f(rip, 7))
    let d = MTLRenderPassDescriptor(); d.colorAttachments[0].texture = tex; d.colorAttachments[0].loadAction = .dontCare; d.colorAttachments[0].storeAction = .store; guard let e = b.makeRenderCommandEncoder(descriptor: d) else { return false }
    e.setRenderPipelineState(c.pipe); e.setFragmentBytes(&u, length: MemoryLayout<Uniforms>.stride, index: 0); e.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3); e.endEncoding(); b.commit(); b.waitUntilCompleted(); guard b.status == .completed, let p = k.bits.data else { return false }
    tex.getBytes(p, bytesPerRow: k.bits.bytesPerRow, from: MTLRegionMake2D(0, 0, k.width, k.height), mipmapLevel: 0); k.done(); return true }
  func dispose() { tex = nil }
}
