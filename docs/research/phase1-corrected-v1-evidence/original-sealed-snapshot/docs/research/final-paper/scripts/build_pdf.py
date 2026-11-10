"""Review PDF from the complete editable Markdown; no research execution."""
import re,textwrap
from html import escape
from pathlib import Path
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle,getSampleStyleSheet
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,Table,TableStyle,Image,Preformatted,KeepTogether
from PIL import Image as PILImage
P=Path(__file__).resolve().parents[1]
for name,path in [('Paper','/usr/share/fonts/liberation-serif-fonts/LiberationSerif-Regular.ttf'),('PaperBold','/usr/share/fonts/liberation-serif-fonts/LiberationSerif-Bold.ttf'),('PaperItalic','/usr/share/fonts/liberation-serif-fonts/LiberationSerif-Italic.ttf'),('Mono','/usr/share/fonts/liberation-mono-fonts/LiberationMono-Regular.ttf')]:pdfmetrics.registerFont(TTFont(name,path))
pdfmetrics.registerFontFamily('Paper',normal='Paper',bold='PaperBold',italic='PaperItalic',boldItalic='PaperBold')
W,H=A4;usable=W-106
body=ParagraphStyle('Body',fontName='Paper',fontSize=10.3,leading=14.2,spaceAfter=8,splitLongWords=True)
h1=ParagraphStyle('H1',parent=body,fontName='PaperBold',fontSize=14,leading=18,spaceBefore=14,spaceAfter=7,keepWithNext=True)
h2=ParagraphStyle('H2',parent=h1,fontSize=11.5,leading=15)
title=ParagraphStyle('Title',parent=h1,fontSize=22,leading=27,spaceBefore=0,spaceAfter=14)
small=ParagraphStyle('Small',parent=body,fontSize=8,leading=10,spaceAfter=0)
caption=ParagraphStyle('Caption',parent=body,fontName='PaperItalic',fontSize=9,leading=12,spaceAfter=10)
codeStyle=ParagraphStyle('Code',fontName='Mono',fontSize=8,leading=10,spaceBefore=6,spaceAfter=9,leftIndent=8,backColor=colors.HexColor('#f3f5f6'),borderPadding=6)
def rich(s):
 s=escape(s)
 s=re.sub(r'\[([^\]]+)\]\((https?://[^)]+)\)',lambda m:'<link href="'+m[2]+'" color="#264f73">'+m[1]+'</link>',s)
 s=re.sub(r'\*\*([^*]+)\*\*',r'<b>\1</b>',s)
 s=re.sub(r'`([^`]+)`',r'<font name="Mono" size="8.2">\1</font>',s)
 return s
lines=(P/'MANUSCRIPT.md').read_text().splitlines();story=[];i=0
while i<len(lines):
 l=lines[i]
 if not l.strip():i+=1;continue
 if l.startswith('```'):
  code=[];i+=1
  while i<len(lines) and not lines[i].startswith('```'):
   for z in textwrap.wrap(lines[i],width=91,replace_whitespace=False,drop_whitespace=False) or ['']:code.append(z)
   i+=1
  story.append(Preformatted('\n'.join(code),codeStyle));i+=1;continue
 if l.startswith('|'):
  rows=[]
  while i<len(lines) and lines[i].startswith('|'):
   cells=[c.strip() for c in lines[i].strip().strip('|').split('|')]
   if not all(set(c)<=set('-: ') for c in cells):rows.append(cells)
   i+=1
  n=len(rows[0]);weights={5:[2.25,1,1,1,1],6:[2.1,1,1,1.2,1.2,1.3],3:[1,2.2,2.4]}.get(n,[1]*n);widths=[usable*x/sum(weights) for x in weights]
  cells=[[Paragraph(('<b>'+rich(c)+'</b>') if j==0 else rich(c),small) for c in r] for j,r in enumerate(rows)]
  t=Table(cells,colWidths=widths,repeatRows=1,hAlign='LEFT');t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#e9eef2')),('VALIGN',(0,0),(-1,-1),'TOP'),('LINEBELOW',(0,0),(-1,0),.6,colors.HexColor('#405d78')),('LINEBELOW',(0,1),(-1,-1),.25,colors.HexColor('#d4dade')),('LEFTPADDING',(0,0),(-1,-1),5),('RIGHTPADDING',(0,0),(-1,-1),5),('TOPPADDING',(0,0),(-1,-1),5),('BOTTOMPADDING',(0,0),(-1,-1),5)]));story += [Spacer(1,5),t,Spacer(1,10)];continue
 m=re.match(r'!\[([^\]]+)\]\(([^)]+)\)',l)
 if m:
  imagepath=P/m[2]
  with PILImage.open(imagepath) as im:w,h=im.size
  story.append(KeepTogether([Image(str(imagepath),width=usable,height=usable*h/w),Paragraph(rich(m[1]),caption)]));i+=1;continue
 m=re.match(r'^(#{1,3}) (.*)',l)
 if m:
  story.append(Paragraph(rich(m[2]),title if len(m[1])==1 else (h1 if len(m[1])==2 else h2)));i+=1;continue
 para=[l];i+=1
 while i<len(lines) and lines[i].strip() and not re.match(r'^(#|\||```|!\[|- )',lines[i]):para.append(lines[i]);i+=1
 if para[0].startswith('- '):para[0]='• '+para[0][2:]
 story.append(Paragraph(rich(' '.join(para)),body))
 # Prevent a list-prefix loop; the first line above is always consumed.
def page(c,d):
 c.saveState();c.setStrokeColor(colors.HexColor('#cad3db'));c.line(53,H-37,W-53,H-37);c.setFont('Paper',8);c.setFillColor(colors.HexColor('#526477'));c.drawString(53,H-29,'SCOPE V1.1 | Evidence-supported research draft');c.drawRightString(W-53,29,str(d.page));c.drawString(53,29,'Human review only • compiled 31 October 2026');c.restoreState()
out=P/'output/pdf/scope-v1_1-journal-draft.pdf'
SimpleDocTemplate(str(out),pagesize=A4,rightMargin=53,leftMargin=53,topMargin=52,bottomMargin=48,title='SCOPE V1.1: A Bounded Policy-Membership Optimization for Signed-Intent Smart Accounts',author='Research draft; author metadata pending').build(story,onFirstPage=page,onLaterPages=page)
print(out)
