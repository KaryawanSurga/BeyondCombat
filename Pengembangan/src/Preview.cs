using System;
using System.Collections.Generic;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.Numerics;
using V=System.Numerics.Vector3;
class Preview{
 const int W=1672,H=941;
 static int[] px=new int[W*H];
 static float[] z=new float[W*H];
 static GCHandle pin=GCHandle.Alloc(px,GCHandleType.Pinned);
 static Bitmap image=new Bitmap(W,H,4*W,PixelFormat.Format32bppArgb,pin.AddrOfPinnedObject());
 static V[] camera=new V[4];
 static float parse(string s){return float.Parse(s,System.Globalization.CultureInfo.InvariantCulture);}
 static V v(string[] data,int n){return new V(parse(data[n]),parse(data[n+1]),parse(data[n+2]));}
 static int hex(string s){return int.Parse(s,System.Globalization.NumberStyles.HexNumber);}
 static V proj(V p){
  p-=camera[0];
  float d=-V.Dot(p,camera[3]);
  return new V(836+1329*V.Dot(p,camera[1])/d,470-1329*V.Dot(p,camera[2])/d,1/d);
 }
 class Mesh{
  public List<V> pts=new List<V>();
  public List<int> tri=new List<int>();
  public void add(int i,int j,int k){tri.Add(i);tri.Add(j);tri.Add(k);}
 }
 static Dictionary<string,Mesh> shapes=new Dictionary<string,Mesh>();
 static void init(){
  Mesh ball=new Mesh(),box=new Mesh();
  shapes.Add("sphere",ball);shapes.Add("box",box);
  int u=16;
  for(int j=0;j<=10;j++)for(int i=0;i<u;i++){
   double a=i*2*Math.PI/u,b=(j-5)*Math.PI/10;
   ball.pts.Add(new V((float)(Math.Cos(a)*Math.Cos(b)),(float)Math.Sin(b),(float)(Math.Sin(a)*Math.Cos(b)))*.5f);
   if(j==0)continue;
   int t=(j-1)*u+i,r=(j-1)*u+(i+1)%u;
   ball.add(t,t+u,r);ball.add(r,t+u,r+u);
  }
  for(int i=0;i<8;i++)box.pts.Add(new V(i%2-.5f,(i/2)%2-.5f,i/4-.5f));
  foreach(int a in new[]{1,2,4}){int b=a*2%7,c=b*2%7;
   foreach(int j in new[]{0,a}){box.add(j,j+b,j+c);box.add(j+b,j+b+c,j+c);}}
 }
 static int lit(int rgb,float lum){
  int a=(int)Math.Min(255,(rgb>>16&255)*lum);
  int b=(int)Math.Min(255,(rgb>>8&255)*lum);
  int c=(int)Math.Min(255,(rgb&255)*lum);
  return unchecked((int)0xff000000)|(a<<16)|(b<<8)|c;
 }
 static void face(V a,V b,V c,int tone){
  if(a.Z<0||b.Z<0||c.Z<0)return;
  int l=Math.Max(0,(int)Math.Min(Math.Min(a.X,b.X),c.X)),r=Math.Min(W-1,(int)Math.Max(Math.Max(a.X,b.X),c.X)+1);
  int top=Math.Max(0,(int)Math.Min(Math.Min(a.Y,b.Y),c.Y)),bot=Math.Min(H-1,(int)Math.Max(Math.Max(a.Y,b.Y),c.Y)+1);
  b-=a;c-=a;
  float area=b.X*c.Y-c.X*b.Y;
  if(Math.Abs(area)<.00001)return;
  for(int j=top;j<=bot;j++)for(int i=l;i<=r;i++){
   float s=((i-a.X)*c.Y-(j-a.Y)*c.X)/area;
   if(s<0||s>1)continue;
   float t=((j-a.Y)*b.X-(i-a.X)*b.Y)/area;
   if(t<0||s+t>1)continue;
   float d=a.Z+s*b.Z+t*c.Z;
   int k=j*W+i;if(z[k]<d){z[k]=d;px[k]=tone;}
  }
 }
 static void obj(string[] d){
  string name=d[1];
  V size=v(d,3),p=v(d,6),x=v(d,9),y=v(d,12),w=v(d,15);
  int col=hex(d[2]);Mesh m=shapes[d[18]];
  V[] points=new V[m.pts.Count],screen=new V[m.pts.Count];
  for(int i=0;i<points.Length;i++){
   V q=m.pts[i]*size;
   points[i]=p+q.X*x+q.Y*y+q.Z*w;
   screen[i]=proj(points[i]);
  }
  for(int i=0;i<m.tri.Count;i+=3){
   int a=m.tri[i],b=m.tri[i+1],c=m.tri[i+2];
   var n=V.Cross(points[b]-points[a],points[c]-points[a]);
   if(n.LengthSquared()<1e-18)continue;
   n=V.Normalize(n);
   if(V.Dot(n,camera[0]-points[a])<0)n=-n;
   float lum=.58f+.57f*Math.Max(0,n.Y*.74f+n.Z*.62f-n.X*.25f)+.16f*Math.Max(0,n.X);
   if(p.Z<-12)lum*=.69f;
   if(name=="Spot"||name=="Edge"||name=="Strip")lum=1.7f;
   if(name=="Spot"||name=="Downlight"||name=="Strip"||name=="Edge")lum=1.4f;
   if(name=="shadow"||name.StartsWith("shade"))lum=1;
   face(screen[a],screen[b],screen[c],lit(col,lum));
  }
 }
 static void ui(Graphics g,string[] d){
  float x=parse(d[1]),y=parse(d[2]),w=parse(d[3]),h=parse(d[4]);
  if(w<.01||h<.01)return;
  var prev=g.Save();
  g.TranslateTransform(x+w/2,y+h/2);g.RotateTransform(parse(d[8]));
  g.TranslateTransform(-w/2,-h/2);
  if(d[5]!="none")using(var b=new SolidBrush(ColorTranslator.FromHtml("#"+d[5]))){
   if(d[11]=="1"){
    using(var grad=new LinearGradientBrush(new RectangleF(0,0,w,h),b.Color,Color.Transparent,0f))g.FillRectangle(grad,0,0,w,h);
   }else if(d[7]=="1"){
    float a=Math.Min(w,h)*.37f;
    var path=new GraphicsPath();path.AddArc(0,0,a,a,180,90);path.AddArc(w-a,0,a,a,270,90);path.AddArc(w-a,h-a,a,a,0,90);path.AddArc(0,h-a,a,a,90,90);path.CloseFigure();g.FillPath(b,path);path.Dispose();
   }else g.FillRectangle(b,0,0,w+.4f,h+.5f);
  }
  string text=string.Join(" ",d,12,d.Length-12);
  var style=text.Contains("<i>")?FontStyle.Bold|FontStyle.Italic:FontStyle.Bold;
  text=text.Replace("<i>","").Replace("</i>","");
  if(text.Length>0){
   float pt=Math.Min(parse(d[10]),h);
   using(var f=new Font("Arial",pt,style,GraphicsUnit.Pixel)){
    var m=g.MeasureString(text,f);
    
    pt*=Math.Min(1,w/m.Width);
   }
   using(var f=new Font("Arial",pt,style,GraphicsUnit.Pixel))
   using(var b=new SolidBrush(ColorTranslator.FromHtml("#"+d[6]))){
    var m=g.MeasureString(text,f);
    g.DrawString(text,f,b,d[9].Contains("Left")?0:d[9].Contains("Right")?w-m.Width:(w-m.Width)/2,(h-m.Height)/2);
   }
  }
  g.Restore(prev);
 }
 static void sign(Graphics g,string[] d){
  V p=v(d,4);
  if(p.Y>8)return;
  V q=proj(p);
  string text=string.Join(" ",d,17,d.Length-17).Replace("<i>","").Replace("</i>","");
  float wide=parse(d[1])*1329*q.Z,height=parse(d[2])*1329*q.Z;
  if(p.Y<.1f)height=74;
  if(q.Z<0)return;
  var prev=g.Save();
  g.TranslateTransform(q.X,q.Y);
  using(var font=new Font("Arial",40,FontStyle.Bold|FontStyle.Italic,GraphicsUnit.Pixel)){
   var m=g.MeasureString(text,font);
   g.ScaleTransform(wide/m.Width,height/m.Height);
   using(var brush=new SolidBrush(ColorTranslator.FromHtml("#"+d[16])))g.DrawString(text,font,brush,-m.Width/2,-m.Height/2);
  }
  g.Restore(prev);
 }
 static void Main(string[] args){
  init();
  for(int i=0;i<px.Length;i++)px[i]=lit(0x0C101C,1);
  var lines=new List<string[]>();
  var labels=new List<string[]>();
  Mesh m=null;
  foreach(var file in new[]{"shot.txt","decor.txt"})foreach(var line in File.ReadLines(file)){
   string[] d=line.Split(' ');
   switch(d[0]){
    case "cam":for(int i=0;i<4;i++)camera[i]=v(d,1+3*i);break;
    case "shape":m=new Mesh();shapes[d[1]]=m;break;
    case "v":m.pts.Add(v(d,1));break;
    case "i":m.add(int.Parse(d[1])-1,int.Parse(d[2])-1,int.Parse(d[3])-1);break;
    case "obj":lines.Add(d);break;
    case "ui":labels.Add(d);break;
    case "sign":labels.Add(d);break;
   }
  }
  foreach(var d in lines)if(d[18]=="box" || d[1]=="CornerPad" || d[1]=="Head" || d[1]=="Body" || d[1]=="Hair")obj(d);
  using(var g=Graphics.FromImage(image)){
   foreach(var d in labels)if(d[0]=="sign")sign(g,d);
   foreach(var d in lines)if(parse(d[19])>0){
    var p=proj(v(d,6));float w=1329*p.Z*parse(d[3]);
    using(var pen=new SolidBrush(Color.FromArgb((int)((1-parse(d[19]))*255),21,23,34)))g.FillEllipse(pen,p.X-w*.5f,p.Y-w*.073f,w,.146f*w);
   }
  }
  foreach(var d in lines)if(d[18]!="box"&&parse(d[19])==0)obj(d);
  using(var g=Graphics.FromImage(image)){
   g.SmoothingMode=SmoothingMode.AntiAlias;
   g.TextRenderingHint=System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
   
   foreach(var d in labels)if(d[0]=="ui")ui(g,d);
  }
  image.Save(args.Length>0 ? args[0]+".png" : "Check.png",ImageFormat.Png);
 }
}