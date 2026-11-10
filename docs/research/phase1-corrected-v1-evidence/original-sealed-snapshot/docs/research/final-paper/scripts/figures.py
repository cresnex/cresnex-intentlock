"""Offline scientific charts using bundled ReportLab graphics; SVG is editable."""
import csv
from pathlib import Path
from reportlab.graphics.shapes import Drawing,String,Rect,Line,Polygon
from reportlab.graphics.charts.barcharts import VerticalBarChart
from reportlab.graphics import renderSVG
from reportlab.lib.colors import HexColor,black
P=Path(__file__).resolve().parents[1]
blue=HexColor('#405d78');green=HexColor('#27856b');red=HexColor('#a84c45')
def label(d,x,y,text,size=10,anchor='start',color=black):d.add(String(x,y,text,fontName='Helvetica',fontSize=size,textAnchor=anchor,fillColor=color))
def save(d,name):renderSVG.drawToFile(d,str(P/'figures'/f'{name}.svg'))
r=list(csv.DictReader((P/'data/paired-results.csv').open()));e=[x for x in r if x['study']=='exploratory'];v=[x for x in r if x['study']=='validation']
d=Drawing(760,310)
for x,width,rs,cats,title in [(55,385,e[:2],['2 constraints / early','8 constraints / late'],'Legitimate Swap'),(520,190,e[2:],['Missing input'],'Structural rejection')]:
 c=VerticalBarChart();c.x=x;c.y=65;c.width=width;c.height=190;c.data=[[int(z['V2_receipt_gas']) for z in rs],[int(z['V11_receipt_gas']) for z in rs]];c.categoryAxis.categoryNames=cats;c.categoryAxis.labels.fontSize=10;c.valueAxis.valueMin=0;c.valueAxis.valueMax=330000 if len(rs)>1 else 90000;c.valueAxis.valueStep=100000 if len(rs)>1 else 30000;c.valueAxis.labels.fontSize=9;c.bars[0].fillColor=blue;c.bars[1].fillColor=green;c.bars.strokeColor=None;c.barSpacing=2;c.groupSpacing=15;d.add(c);label(d,x+width/2,270,title,12,'middle')
label(d,380,294,'Exploratory study: one observed pair per context',13,'middle');label(d,18,245,'Gas',10);d.add(Rect(200,20,10,10,fillColor=blue,strokeColor=None));label(d,215,20,'Original V2');d.add(Rect(330,20,10,10,fillColor=green,strokeColor=None));label(d,345,20,'SCOPE V1.1');save(d,'receipt-gas')
d=Drawing(760,280);left,right,bottom,top=65,730,65,225;lo,hi=-60,130
Y=lambda y:bottom+(y-lo)/(hi-lo)*(top-bottom)
for y in [-50,0,50,100]:d.add(Line(left,Y(y),right,Y(y),strokeColor=HexColor('#d8dee4')));label(d,left-8,Y(y)-3,str(y),9,'end')
labels=['B1 reject AB','B1 k2 AB','B1 k8 BA','B11 k2 BA','B11 k8 AB','B11 reject BA']
for i,row in enumerate(v):
 x=left+28+i*110;value=float(row['V11_minus_V2_total_ms']);y=Y(value);d.add(Rect(x,min(y,Y(0)),50,abs(y-Y(0)),fillColor=red if value>0 else green,strokeColor=None));label(d,x+25,42,labels[i],8,'middle');label(d,x+25,y+(5 if value>0 else -12),f'{value:+.1f}',9,'middle')
label(d,380,260,'All validation pairs: positive values are slower for SCOPE',13,'middle');label(d,380,17,'SCOPE minus V2 total processing latency (ms)',11,'middle');save(d,'latency-differences')
d=Drawing(760,270)
for i,lines in enumerate([['Signed intent','and policy'],['SIVA','Authentication'],['OBER','Isolated execution','and outcome checks'],['EBAQ','Evidence, strikes','and quarantine'],['Success or','classified failure']]):
 x=10+i*151;d.add(Rect(x,130,135,75,rx=5,fillColor=HexColor('#edf2f5'),strokeColor=blue));
 for j,s in enumerate(lines):label(d,x+67.5,179-j*15,s,10,'middle')
 if i<4:d.add(Line(x+136,167,x+149,167,strokeColor=blue));d.add(Polygon([x+148,170,x+151,167,x+148,164],fillColor=blue,strokeColor=None))
label(d,380,240,'Shared account pipeline; isolated validator implementations',14,'middle')
for y,s in [(90,'Only the pure Swap shape-membership helper changes:'),(72,'V2: two searches.  V1.1: bounded calldata scan and two-bit mask.'),(54,'All mandatory structural checks and financial postconditions remain.')]:label(d,380,y,s,11,'middle',green)
d.add(Line(228,101,228,127,strokeColor=green));save(d,'architecture')
print('Three source-bound SVG figures written')
