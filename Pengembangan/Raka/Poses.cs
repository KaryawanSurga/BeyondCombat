using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using V=System.Numerics.Vector3;
class See {
 const int W=3600,H=1160;
 static byte[] d;
 static int[] pic=new int[W*H];
 static float[] depth=new float[W*H];
 static int nv=0,nt=0;
 static float[] geom;
 static int[] tri,mat;
 static string[] palette={"","AA5D2D","BA1027","1C1921","F0DFC8","F7E3A4"};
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
   pos[i]=new V((col+.5f)*(W/4)+V.Dot(a,right)*945, H/2-a.Y*945,V.Dot(a,look));
   normal[i]=new V(V.Dot(b,right),b.Y,V.Dot(b,look));
   uv[i]=new V(geom[p+6],geom[p+7],0);
  }
  for(int t=0;t<nt*3;t+=3){
   int i=tri[t],j=tri[t+1],k=tri[t+2],material=mat[i];
   V a=pos[i],b=pos[j],c=pos[k],ab=b-a,ac=c-a;
   float det=ab.X*ac.Y-ab.Y*ac.X;
   if(Math.Abs(det)<.0001f)continue;
   int x0=(int)Math.Min(a.X,Math.Min(b.X,c.X)),x1=(int)Math.Max(a.X,Math.Max(b.X,c.X)),y0=(int)Math.Min(a.Y,Math.Min(b.Y,c.Y)),y1=(int)Math.Max(a.Y,Math.Max(b.Y,c.Y));
   V du=uv[j]-uv[i],dv=uv[k]-uv[i];
   float m=du.X*dv.Y-du.Y*dv.X;
   V e=new V(ab.X,-ab.Y,ab.Z*945),g=new V(ac.X,-ac.Y,ac.Z*945);
   V tan=V.Normalize((e*dv.Y-g*du.Y)*Math.Sign(m)),bit=V.Normalize((g*du.X-e*dv.X)*Math.Sign(m));
   for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
    float dx=x+.5f-a.X,dy=y+.5f-a.Y,u=(dx*ac.Y-dy*ac.X)/det,v=(dy*ab.X-dx*ab.Y)/det,w=1-u-v;
    if(w<0||v<0||u<0)continue;
    int idx=y*W+x;float z=a.Z+ab.Z*u+ac.Z*v;
    if(z<depth[idx])continue;
    depth[idx]=z;
    V tex=uv[i]*w+uv[j]*u+uv[k]*v,baseCol=color.at(tex);
    V n=V.Normalize(normal[i]*w+normal[j]*u+normal[k]*v);
    if(material>0){var co=ColorTranslator.FromHtml("#"+palette[material]);baseCol=new V(co.R,co.G,co.B);}
    if(Math.Abs(m)>1e-9){
     V q=norm.at(tex)/127.5f-V.One;
     n=V.Normalize(n*q.Z+.72f*(tan*q.X+bit*q.Y));
    }
    V r=material==0?orm.at(tex)/255f:new V(1,.73f,0);
    float diffuse=.68f+.44f*Math.Max(0,V.Dot(n,key))+.12f*Math.Max(0,n.X);
    float spec=(float)Math.Pow(Math.Max(0,V.Dot(n,V.Normalize(key+V.UnitZ))),26)*(1-r.Y)*80;
    float rim=(float)Math.Pow(1-Math.Abs(n.Z),3)*Math.Max(0,n.X+.3f);
    pic[idx]=pix(baseCol*diffuse*(.8f+.2f*r.X)+V.One*spec+new V(36,49,68)*rim);
   }
  }
 }
 static void Main(string[] args){
  d=File.ReadAllBytes(args[0]);color=new Texture(180728,2275540);orm=new Texture(2456268,1581589);norm=new Texture(4037860,4021379);
  for(int i=0;i<pic.Length;i++){
   float x=(float)(i%900)/900-.5f,y=(float)(i/W)/H;
   float f=(float)Math.Exp(-4*x*x-3*(y-.42)*(y-.42));
   float shadow=(float)Math.Exp(-15*x*x-1900*(y-.94)*(y-.94));
   depth[i]=-10;pic[i]=pix((new V(16,19,25)+new V(30,32,38)*f)*(1-.55f*shadow));
  }
  for(int j=0;j<4;j++){
  using(var f=new BinaryReader(File.OpenRead(args[2+j]+".dat"))){
    nv=f.ReadInt32(); nt=f.ReadInt32(); pos=new V[nv];uv=new V[nv];normal=new V[nv];
    geom=new float[nv*8];tri=new int[nt*3];mat=new int[nv];
    for(int i=0;i<nv*8;i++)geom[i]=f.ReadSingle();
    for(int i=0;i<nt*3;i++)tri[i]=f.ReadInt32();
    for(int i=0;i<nv;i++)mat[i]=f.ReadByte();
  }
  render(j,Convert.ToDouble(args[6+j],System.Globalization.CultureInfo.InvariantCulture));}
  var h=GCHandle.Alloc(pic,GCHandleType.Pinned);
  using(var img=new Bitmap(W,H,W*4,PixelFormat.Format32bppArgb,h.AddrOfPinnedObject()))
  using(var sm=new Bitmap(img,W/2,H/2))sm.Save(args[1]+".png",ImageFormat.Png);
  h.Free();
 }
}