ref=read.csv("data/reference.csv")
d=read.csv("data/cases_scored.csv")
g=read.csv("data/geometry.csv")
a=read.csv("data/paired_baselines.csv")
b=read.csv("data/posthoc_grid.csv")
ink="#152F48";blue="#335F97";teal="#007163";orange="#B0441F";grey="#475F70";grid="#DFE6EA"
device=function(id,h,f){
 for(ext in c('png','pdf')){
 path=paste0("figures/",id,".",ext)
 if(ext=="png") png(path,width=8.1,height=h,units='in',res=320,type='cairo',pointsize=11) else pdf(path,width=8.1,height=h,pointsize=11,useDingbats=FALSE)
 par(mfrow=c(1,2),oma=c(0,0,.1,.1),mar=c(3.4,3.9,2.1,.6),mgp=c(2.1,.52,0),las=1,tcl=-.25,col.axis=grey,col.lab=ink,fg=ink,cex=.94,cex.axis=.94)
 f();dev.off()
 }
}
panel=function(x,y,xt,yt,xl,yl,title){
 plot(0,type='n',xlim=x,ylim=y,xaxs='i',yaxs='i',axes=F,xlab='',ylab='')
 abline(h=yt,col=grid);axis(1,xt);axis(2,yt)
 mtext(xl,1,line=2.08,cex=.91);mtext(yl,2,las=0,line=2.65,cex=.91);mtext(title,3,adj=0,line=.63,font=2,cex=1,col=ink)
}
device("Fig1",3.65,function(){
 for(i in 1:2){
 x=subset(d,substr(tag,2,3)==paste0('L',i))
 panel(c(1.85,5.36),c(1.85,5.36),2:5,2:5,'Reference COP','Reported COP',if(i==1)'a   Fixed cycle conditions' else 'b   Operating changes')
 abline(a=0,b=1,col=grey,lty=3)
 for(j in c('B','C','D')){
 r=x[substr(x$tag,1,1)==j,]
 points(r$ref_cop,r$cop,pch=c(B=17,C=1,D=16)[j],col=c(B=orange,C=blue,D=teal)[j],cex=c(B=.94,C=1.45,D=.62)[j],lwd=1.25)}
 if(i==1) legend('topleft',c('Direct answer','Solver via MCP','Generated code'),pch=c(17,1,16),col=c(orange,blue,teal),pt.cex=c(.94,1.45,.62),cex=.84,bty='n')
 }
})
device("Fig2",3.5,function(){
 for(j in 1:2){
 x=subset(a,substr(id,1,2)=='L3' & ((as.numeric(substr(id,4,5))<=5)==(j==1)))
 panel(c(-20,24),c(-.51,.48),c(-18,-9,0,6,14,22),(-2:2)*.2,'Change in tube length (%)','Change in COP',if(j==1)'a   Condenser length' else 'b   Evaporator length')
 abline(h=0,col=grey,lty=3)
 for(k in c('A1_cop','A2_cop')){
 z=x[[k]][x$case==2]-x[[k]][x$case==1]
 lines(c(-18,-9,0,6,14,22),append(z,0,after=2),type='o',pch=if(k=='A1_cop')16 else 0,lty=if(k=='A1_cop')1 else 2,col=if(k=='A1_cop')teal else blue,lwd=1.65)
 }
 if(j==2) legend('topleft',c('Geometry model','Simplified model'),pch=c(16,0),lty=1:2,col=c(teal,blue),lwd=1.5,cex=.85,bty='n')
 }
})
device("Fig3",3.98,function(){
 par(mar=c(3.4,3.5,2.15,1))
 plot(0,type='n',axes=F,xlab='',ylab='',xlim=c(.5,5.5),ylim=c(.5,10.5),xaxs='i',yaxs='i')
 mtext('a   Total tube length error (m)',3,line=.63,adj=0,col=ink,cex=1,font=2)
 for(i in 1:nrow(g)){
 x=g$candidate[i];y=11-as.integer(substr(g$id[i],4,5));v=g$deviation_m[i]
 rect(x-.485,y-.474,x+.485,y+.474,col=if(v==0)'#ECF1F3' else if(v<0)ink else orange,border=NA)
 text(x,y,if(v==0)'0' else sprintf('%+d',v),cex=.83,col=if(v==0)grey else 'white')
 }
 axis(1,1:5,tick=F);axis(2,1:10,sprintf('%02d',10:1),tick=F,cex.axis=.82)
 mtext('Candidate number',1,line=2.08,cex=.91);mtext('Allocation task',2,line=2.15,las=0,cex=.91)
 par(mar=c(3.4,3.6,2.15,.65))
 z=subset(g,id=='L4_08')
 panel(c(25.5,52.5),c(3.84,5.99),z$target_Lc_m,seq(4,5.5,.5),'Condenser tube length (m)','Cooling COP','b   Task 08 at 34 °C')
 lines(z$target_Lc_m,z$ref_cop,type='o',pch=16,lwd=1.8,col=teal)
 lines(z$target_Lc_m,z$actual_cop,type='o',pch=17,lwd=1.8,lty=2,col=orange)
 text(45,5.335,'5.335',pos=3,cex=.85,col=teal);text(39,5.08,'5.140',pos=1,cex=.85,col=orange)
 legend('topleft',c('Specified lengths','Submitted lengths'),col=c(teal,orange),pch=c(16,17),bty='n',lty=1:2,lwd=1.6,cex=.82)
})
device('Fig4',3.6,function(){
 for(total in c(66,78)){
 z=subset(b,air_C==34 & budget_m==total)
 panel(range(z$Lc_m)+c(-1,1),c(3.87,5.65),unique(z$Lc_m[z$original==1]),seq(4,5.6,.2),'Condenser tube length (m)','Cooling COP',if(total==66)'a   66 m of tubing' else 'b   78 m of tubing')
 for(k in c('A1','A2')){
 x=z[z$base==k,];cl=if(k=='A1') teal else blue
 lines(x$Lc_m,x$cop,col=cl,lty=if(k=='A1')1 else 2,lwd=1.65)
 points(x$Lc_m[x$original==1],x$cop[x$original==1],col=cl,pch=if(k=='A1')16 else 0)
 }
 if(total==66)legend('topleft',c('Geometry model','Simplified model'),pch=c(16,0),lty=1:2,col=c(teal,blue),lwd=1.5,cex=.85,bty='n')
 }
})
