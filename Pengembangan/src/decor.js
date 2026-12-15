const fs=require("fs")
const lines=[]
function visit(o){
 if(o.ClassName==="Part"){
 const p=o.Properties,[a,b,c,d,e,f,g,h,i,j,k,l]=p.CFrame;
 const hex=p.Color.map(x=>Math.round(255*x).toString(16).padStart(2,"0")).join("")
 lines.push(["obj",o.Name,hex,...p.Size,a,b,c,d,g,j,e,h,k,f,i,l,["Head","Hair","Body"].includes(o.Name)?"sphere":"box",0].join(" "))
 }
 if(o.Children)o.Children.forEach(visit)
}
visit(JSON.parse(fs.readFileSync("Arena.model.json")))
fs.writeFileSync("decor.txt",lines.join("\n"))