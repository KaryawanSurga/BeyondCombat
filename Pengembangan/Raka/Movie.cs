using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using V=System.Numerics.Vector3;
class See {
 const int W=1280,H=720;
 static byte[] d;
 static int[] pic=new int[W*H];
 static float[] depth=new float[W*H];
 static int nv=0,nt=0;
 static float[] geom;
 static int[] tri,mat;
 static string[] palette={"","AA5D2D","E81E32","1C1921","FFF3DE","E8D4AA"};
 static V[] pos=new V[nv],uv=new V[nv],normal=new V[nv];
 static V key=V.Normalize(new V(-.45f,.86f,.73f));
 class Texture{
  int w,h; int[] values;
  public Texture(int off,int count){
   using(var ms=new MemoryStream(d,2128+off,count))
   using(var b=new Bitmap(ms)){
    w=b.Width;h=b.Height; Console.WriteLine(w+" x "+h);
    var info=b.LockBits(new Rectangle(0,0,w,h),ImageLockMode.ReadOnly,PixelFormat.Format32bppArgb);
    values=new int[w*h];Marshal.Copy(info.Scan0,values,0,w*h);b.UnlockBits(info);
   }
  }
  public V at(V u){int c=values[(int)(Math.Abs(u.X%1)*w)+w*(int)(Math.Abs(u.Y%1)*h)];return new V((c>>16)&255,(c>>8)&255,c&255);}
 }
 static Texture color,norm,orm;
 static int clamp(float a){return Math.Max(0,Math.Min(255,(int)a));}
 static int pix(V x){return (255<<24)|(clamp(x.X)<<16)|(clamp(x.Y)<<8)|clamp(x.Z);}
 static float f(int off){return BitConverter.ToSingle(d,2128+off);}
 static void render(int col,double angle){
  V look=new V((float)Math.Cos(angle),0,(float)Math.Sin(angle));
  V right=V.Cross(V.UnitY,look);
  for(int i=0;i<nv;i++){
   int p=i*8;
   V a=new V(geom[p],geom[p+1],geom[p+2]);
   V b=new V(geom[p+3],geom[p+4],geom[p+5]);
   pos[i]=new V(anchor+V.Dot(a,right)*scale, floor-a.Y*scale,V.Dot(a,look));
   normal[i]=new V(V.Dot(b,right),b.Y,V.Dot(b,look));
   uv[i]=new V(geom[p+6],geom[p+7],0);
  }
  for(int t=0;t<nt*3;t+=3){
   int i=tri[t],j=tri[t+1],k=tri[t+2],material=mat[i];
   V a=pos[i],b=pos[j],c=pos[k],ab=b-a,ac=c-a;
   float det=ab.X*ac.Y-ab.Y*ac.X;
   if(Math.Abs(det)<.0001f)continue;
   int x0=(int)Math.Min(a.X,Math.Min(b.X,c.X)),x1=(int)Math.Max(a.X,Math.Max(b.X,c.X)),y0=(int)Math.Min(a.Y,Math.Min(b.Y,c.Y)),y1=(int)Math.Max(a.Y,Math.Max(b.Y,c.Y));
   x0=Math.Max(0,x0);y0=Math.Max(0,y0);x1=Math.Min(W-1,x1);y1=Math.Min(H-1,y1);
   V du=uv[j]-uv[i],dv=uv[k]-uv[i];
   float m=du.X*dv.Y-du.Y*dv.X;
   V e=new V(ab.X,-ab.Y,ab.Z*scale),g=new V(ac.X,-ac.Y,ac.Z*scale);
   V tan=V.Normalize((e*dv.Y-g*du.Y)*Math.Sign(m)),bit=V.Normalize((g*du.X-e*dv.X)*Math.Sign(m));
   for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
    float dx=x+.5f-a.X,dy=y+.5f-a.Y,u=(dx*ac.Y-dy*ac.X)/det,v=(dy*ab.X-dx*ab.Y)/det,w=1-u-v;
    if(w<0||v<0||u<0)continue;
    int idx=y*W+x;float z=a.Z+ab.Z*u+ac.Z*v;
    if(z<depth[idx])continue;
    depth[idx]=z;
    V tex=uv[i]*w+uv[j]*u+uv[k]*v,baseCol=color.at(tex);
    V n=V.Normalize(normal[i]*w+normal[j]*u+normal[k]*v);
    if(material>0){baseCol=kit[material];}
    if(Math.Abs(m)>1e-9){
     V q=norm.at(tex)/127.5f-V.One;
     n=V.Normalize(n*q.Z+.36f*(tan*q.X+bit*q.Y));
    }
    V r=material==0?orm.at(tex)/255f:new V(1,.73f,0);
    float diffuse=.68f+.44f*Math.Max(0,V.Dot(n,key))+.12f*Math.Max(0,n.X);
    float spec=(float)Math.Pow(Math.Max(0,V.Dot(n,V.Normalize(key+V.UnitZ))),26)*(1-r.Y)*80;
    float rim=(float)Math.Pow(1-Math.Abs(n.Z),3)*Math.Max(0,n.X+.3f);
    pic[idx]=pix(baseCol*diffuse*(.8f+.2f*r.X)+V.One*spec+new V(36,49,68)*rim);
   }
  }
 }
 static float anchor,floor,scale;
 static V[] kit=new V[6];
 static int[] bg=new int[W*H];
 static void label(Graphics g,string font,string msg,int size,float x,float y,string rgb,bool italic=false){
  using(var f=new Font(font,size,italic?FontStyle.Italic:FontStyle.Regular,GraphicsUnit.Pixel))
  using(var brush=new SolidBrush(ColorTranslator.FromHtml("#"+rgb)))
   g.DrawString(msg,f,brush,x,y,StringFormat.GenericTypographic);
 }
 static void overlay(Graphics g,int f){
  g.TextRenderingHint=System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
  var accent=Color.FromArgb(255,242,49,72);
  using(var red=new SolidBrush(accent))using(var mute=new SolidBrush(Color.FromArgb(54,61,75))){
   g.FillRectangle(red,62,56,8,25);
   label(g,"Segoe UI Black","BEYOND COMBAT",23,83,51,"FAFAFD",true);
   label(g,"Segoe UI","J A K A R T A     /     I D N",14,63,216,"B5BDCC");
   label(g,"Segoe UI Black","RAKA",88,54,230,"FFFFFF",true);
   label(g,"Segoe UI Black","PRATAMA",83,53,317,"F2344B",true);
   g.FillRectangle(mute,63,448,344,1);
   string[] stages={"HOME","ENTRANCE","JAB","CROSS","HIGH KICK","REAKSI HIT"};
   int id=f<40?0:f<84?1:f<108?2:f<130?3:f<169?4:5;
   label(g,"Segoe UI Black","0"+(id+1),20,63,475,"F6344B");
   label(g,"Segoe UI Black",stages[id],20,110,475,"ECEFF9");
   label(g,"Segoe UI","PRATINJAU RIG    /    RENDER LOKAL",15,63,622,"A4AEBD");
   g.FillRectangle(mute,63,670,1154,3);
   g.FillRectangle(red,63,670,1154*(f+1)/192,3);
  }
 }
 static void Main(string[] args){
  d=File.ReadAllBytes(args[0]);color=new Texture(180728,2275540);orm=new Texture(2456268,1581589);norm=new Texture(4037860,4021379);
  for(int i=1;i<6;i++){var c=ColorTranslator.FromHtml("#"+palette[i]);kit[i]=new V(c.R,c.G,c.B);}
  for(int i=0;i<pic.Length;i++){
   float u=(i%W)/(float)W,v=(i/W)/(float)H;
   float x=u-.69f,y=v-.41f;
   float fade=(float)Math.Exp(-10*x*x-3*y*y);
   float rim=(float)Math.Exp(-20*(u-.93)*(u-.93)-8*(v-.35)*(v-.35));
   float ground=(float)Math.Exp(-5*x*x-80*(v-.91)*(v-.91));
   float band=u+.25f*v;
   var ink=new V(12,14,20)+new V(43,52,64)*fade+new V(46,3,8)*rim+new V(14,16,19)*ground;
   if(band>1.07f && band<1.15f)ink+=new V(12,1,3);
   if(band>1.162f && band<1.164f)ink+=new V(25,3,4);
   bg[i]=pix(ink);
  }
  using(var f=new BinaryReader(File.OpenRead("geom.dat"))){
    nv=f.ReadInt32(); nt=f.ReadInt32(); pos=new V[nv];uv=new V[nv];normal=new V[nv];
    geom=new float[nv*8];tri=new int[nt*3];mat=new int[nv];
    f.BaseStream.Position+=nv*8*4;
    for(int i=0;i<nt*3;i++)tri[i]=f.ReadInt32();
    for(int i=0;i<nv;i++)mat[i]=f.ReadByte();
  }
  var h=GCHandle.Alloc(pic,GCHandleType.Pinned);
  using(var img=new Bitmap(W,H,W*4,PixelFormat.Format32bppArgb,h.AddrOfPinnedObject()))
  using(var f=new BinaryReader(File.OpenRead("motion/sequence.bin"))){
   var raw=new byte[geom.Length*4];
   for(int frame=0;frame<192;frame++){
    if(f.Read(raw,0,raw.Length)!=raw.Length)throw new Exception();
    Buffer.BlockCopy(raw,0,geom,0,raw.Length);
    if(args.Length>1 && frame!=23 && frame!=53 && frame!=98 && frame!=150) continue;
    Array.Copy(bg,pic,pic.Length);
    for(int i=0;i<depth.Length;i++)depth[i]=-15;
    bool home=frame<40,walk=frame>=40 && frame<84;
    scale=home?218-frame*.68f:walk?99+(frame-39)*.26f:105;
    anchor=home?859:walk?828:674;
    floor=home?scale*5.17f+68:633;
    double angle=home?.54-frame*.011:walk?.29+(frame-40)*.013:1.23+.13*Math.Sin(frame*.07);
    if(!home){
     for(int j=0;j<nv;j+=7){
      if(mat[j]!=1 || geom[j*8+1]>.115)continue;
      float x0=anchor+(geom[j*8]*(float)Math.Sin(angle)-geom[j*8+2]*(float)Math.Cos(angle))*scale;
      for(int py=616;py<=650;py++)for(int px=Math.Max(0,(int)x0-80);px<Math.Min(W,(int)x0+80);px++){
       float y=(py-633)/9f,x=(px-x0)/46f;
       float darkness=(float)Math.Exp(-y*y-x*x)*.017f;
       int k=py*W+px,c=pic[k];
       pic[k]=pix(new V((c>>16)&255,(c>>8)&255,c&255)*(1-darkness)+V.One*.5f);
      }
     }
    }
    render(0,angle);
    using(var g=Graphics.FromImage(img))overlay(g,frame);
    img.Save(string.Format("motion/f{0:D3}.png",frame),ImageFormat.Png);
   }
  }
  h.Free();
 }
}