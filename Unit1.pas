unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, dxCore,
  dxCoreClasses, cxGraphics, dxGDIPlusAPI, dxGDIPlusClasses,
  dxRichEdit.NativeApi, dxRichEdit.Types, dxRichEdit.Options,
  dxRichEdit.Control, dxRichEdit.Control.SpellChecker,
  dxRichEdit.Dialogs.EventArgs, dxBarBuiltInMenu, cxControls,
  dxRichEdit.Platform.Win.Control, dxRichEdit.Control.Core;

type
  TForm1 = class(TForm)
    Button1: TButton;
    Memo1: TMemo;
    Memo2: TMemo;
    Button2: TButton;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation
uses StrUtils,inifiles;
{$R *.dfm}

function isPersonFirstName(const S:string):boolean;
begin
//中国百家姓
  result:=true;
  if Not StrUtils.MatchStr(S,['李','王','张','杨','习','江','胡','温','刘','娄','赵','易','陈','吕','朱','俞','颜','袁','龚','栗','丁','姚','刁','倪','韩','柯','薛','汤','焦','谷','董','邓','左','马','田','叶','许','穆','崔','咸','周','魏','郎','何']) then
    result:=False;
end;

function HasNums(const S:string):boolean;
var
  I:integer;
begin
   //xxx同志是否包含数字
   result:=False;
   for I := 1 to length(S) do
     if S[i] in['0'..'9'] then
        Exit(true);
end;


function CheckCiXing(const sWord:string):string;
var
 readJiebaDicts:THashedStringList;
 sLine:string;
begin
//分析词性
result:='';
readJiebaDicts:=THashedStringList.Create;
try
  readJiebaDicts.LoadFromFile('现代常用动词.txt',TEncoding.UTF8);
  for sLine in readJiebaDicts do
  begin
   if (pos(sWord,Sline)=1) and (length(sWord)=length(sline)) then
   begin
     result:='V';
   end;
  end;
finally
  freeandnil(readJiebaDicts);
end;
end;

function GetEntities(S:string):string;
var
 w,c,i:integer;
 words:TArray<string>;
 entityName,personName:string;
 WGRM:boolean;
 oneWord:string;
 endpos,startpos:integer;
 tmp,perName:string;
begin
 entityName:='';
 personName:='';
 WGRM:=false;
 words:=S.Split(['/']);
 endpos:=0; startpos:=0;  tmp:=''; perName:='';

 for w :=High(words)  downto Low(words) do
 begin

 // 提取人名   选举/朱/浩/东/为/某官职
 //            选举/朱/为/东/为/某官职
    if ('。'=words[w]) or ('，'=words[w])or ('；'=words[w])or ('、'=words[w]) or ('？'=words[w])
     or ('：'=words[w]) or ('　'=words[w]) or (' '=words[w])  then
    begin
       endpos:=0;
       startpos:=0;
       tmp:='';
    end
    else
    begin
       if tmp='' then
           tmp:=words[w]
         else
           tmp:=words[w]+tmp;
    end;

    if '为'=words[w] then
    begin
        if endpos=0 then
        begin
          endpos:=w;
          perName:='';
        end
        else
        begin
          if perName='' then
           perName:=trim(words[w])
         else
           perName:=trim(words[w])+perName;
        end;
    end
    else
    if ('选举'=words[w]) or ('任命'=words[w]) then
    begin
        startpos:=w;
        //showmessage(perName);
        form1.Memo2.Lines.Add('【选举XXX为某官职】'+perName);
    end
    else
    if endpos>0 then
    begin
       if perName='' then
           perName:=trim(words[w])
         else
           perName:=trim(words[w])+perName;
    end;

  //提取地名   国家主席习近平乘专机抵达加德满都

  if '抵达'=words[w] then
  begin

  end;



 //

   if (length(words[w])>=2) and ('村'=words[w].Substring(length(words[w])-1))
     and ('乡村'<>words[w])and ('农村'<>words[w])
     and ('荒村'<>words[w])and ('孤村'<>words[w])
     and ('寒村'<>words[w]){ and ('山村'<>words[w])}
     and ('该村'<>words[w]) and ('旧村'<>words[w])
     and ('全村'<>words[w]) and ('进村'<>words[w])
     and ('进村'<>words[w]) and ('入村'<>words[w]) and ('同村'<>words[w])
     and ('特困村'<>words[w]) and ('贫困村'<>words[w])
       then
   begin
    (* 提取XX村
     解决了两种情况：
       第1种情况：我/来自/盐池县/花马池/镇红沟/梁村/，/是/一名/普通/的/农民/。/
       第2种情况：我/来自/盐池县/花马池镇/红沟/梁村/，/是/一名/普通/的/农民/。/
       第3种情况：/我/从/县城/嫁/到/了/12/公里/外/的/红沟/梁村/。
       第4种情况：/习近平/在/井冈山市/茅/坪/乡/神/山村/给/乡亲们/拜年/
    *)

       entityName:='';



       for c :=w-1 downto Low(words) do //前导词
       begin
         if  (('整个'=words[w-1]) and (c=w-1))
              or ('充满'=words[w-1])
              or ('贫困'=words[w-1])
              or ('一个'=words[w-1])
              or ('建设'=words[w-1])
              or ('开发'=words[w-1])
              or ('感受'=words[w-1])
              or ('嫁到'=words[w-1])
              or ('踏访'=words[w-1])
              or ('寻访'=words[w-1])
              or ('进入'=words[w-1])
              or ('来到'=words[w-1])
         then   //例如：整个山村、充满山村、一个山村，等等
         begin
          entityName:='';
          if length(words[w])>2 then
          begin  //例如：2/0/1/0/年/时任/国家副主席/的/习近平/曾/踏访/北极村/。/
             form1.Memo2.Lines.Add('%%'+words[w]);
          end;

          break;
         end;

           oneWord:=words[c];

           if ('镇'=oneWord[1]) or ('乡'=oneWord[1]) then //前一个分词的头一个字
           begin
              if length(oneWord)=1 then
                entityName:=entityName+words[w]
              else
                entityName:=copy(oneWord,2)+words[w];

             // showmessage(entityName);

               if (''<>trim(entityName)) and (length(trim(entityName))>=3)then
                 form1.Memo2.Lines.Add('$$'+entityName);
              entityName:='';
              break;
           end
           else
           if ('镇'=oneWord[length(oneWord)]) or ('乡'=oneWord[length(oneWord)]) //最后一个字
              or ('的'=oneWord)
              or ('经过'=oneWord)
              or ('途经'=oneWord)
              or ('来到'=oneWord)
              or ('正在'=oneWord)
              or ('来到了'=oneWord)
              or ('踏访'=oneWord)
              or ('—'=oneWord)

           then
           begin
              if ''<>entityName then
              begin

                 if ('的'=oneWord) or ('经过'=oneWord) or ('途经'=oneWord) or ('来到'=oneWord) or ('来到了'=oneWord)
                   or ('正在'=oneWord) or ('踏访'=oneWord) or ('—'=oneWord)then
                   begin
                   entityName:=entityName+words[w];
                   showmessage(oneWord+'='+entityName);

                   end
                 else
                   entityName:=oneWord+entityName+words[w];

                 if (''<>trim(entityName)) and (length(trim(entityName))>=3)then
                 begin
                   form1.Memo2.Lines.Add('##'+entityName);
                 end;
                 entityName:='';
                 break;
              end;
           end
           else
           begin

               if ''=entityName then
                  entityName:=oneWord;
           end;
       end; //for c end

   end;



   {$Region '国家主席'}
    if ('国家主席'=words[w]) or ('主席夫人'=words[w]) then  //前导词
    begin
       for  c:= w+1 to High(words) do
       begin
            if ('{SW}'=trim(words[c])) //判断尾词
              or ('　'=trim(words[c]))
              or ('、'=trim(words[c]))
              or ('后'=trim(words[c]))
              or ('看望'=words[c])
              or (strtointdef(words[c],-1)<>-1)
              or ('V'=CheckCiXing(words[c]))  //为动词
            then
            begin
              if ''<>trim(personName) then
                form1.Memo2.Lines.Add(words[w]+personName);
              personName:='';
              break;
            end
            else
            begin
                if ''=personName then
                   personName:=words[c]
                else
                   personName:=personName+words[c];
                if length(personName)>=3 then
                begin
                   form1.Memo2.Lines.Add(words[w]+personName);
                   personName:='';
                   break;
                end;
            end;
       end;//for c end
    end; //国家主席
    {$EndRegion}

    {$Region '国家副主席'}
    if '国家副主席'=words[w] then
    begin
       for  c:= w+1 to High(words) do
       begin
            if ('{SW}'=trim(words[c]))  //判断尾词
              or ('　'=trim(words[c]))
              or ('、'=trim(words[c]))
              or ('；'=trim(words[c]))
              or ('，'=trim(words[c]))
              or ('。'=trim(words[c]))
              or ('看望'=words[c])
              or (strtointdef(words[c],-1)<>-1)
              then
            begin
              if ''<>trim(personName) then
                form1.Memo2.Lines.Add(words[w]+personName);
              personName:='';
              break;
            end
            else
            begin
                if ''=personName then
                   personName:=words[c]
                else
                   personName:=personName+words[c];
                if length(personName)>=3 then
                begin
                   form1.Memo2.Lines.Add(words[w]+personName);
                   personName:='';
                   break;
                end;
            end;
       end;//for c end
    end; //国家副主席
    {$EndRegion}

    {$Region '中央军委主席'}
    if ('中央军委主席'=words[w]) or ('中央军委委员'=words[w]) then
    begin
       for  c:= w+1 to High(words) do
       begin
            if ('{SW}'=trim(words[c]))   //判断尾词
            or ('　'=trim(words[c]))
            or ('、'=trim(words[c]))
            or ('，'=trim(words[c]))
            or ('。'=trim(words[c]))
            or ('《'=trim(words[c]))
            or ('》'=trim(words[c]))
            or ('在'=words[c])
            or ('听'=words[c])
            or ('站在'=words[c])
            or ('看望'=words[c])
            or ('近日'=words[c])
            or ('登上'=words[c])
            or ('听取'=words[c])
            or ('来到'=words[c])
            or ('结合'=words[c])
            or ('挥手'=words[c])
            or (strtointdef(words[c],-1)<>-1)
            then
            begin
              if ''<>trim(personName) then
                form1.Memo2.Lines.Add(words[w]+personName);
              personName:='';
              break;
            end
            else
            begin
                if ''=personName then
                   personName:=words[c]
                else
                   personName:=personName+words[c];
                if length(personName)>=3 then
                begin
                   form1.Memo2.Lines.Add(words[w]+personName);
                   personName:='';
                   break;
                end;
            end;
       end;//for c end
    end; //中央军委主席
    {$EndRegion}

    {$Region '书记，总书记，主席'}
    if ('书记'=words[w]) or ('总书记'=words[w]) or ('主席'=words[w]) or ('副主席'=words[w])
       or ('第一书记'=words[w])or ('党委书记'=words[w])or ('党委副书记'=words[w]) or ('政协主席'=words[w])
       or ('人大常委会主任'=words[w])  then  //前导词
    begin
       for  c:= w+1 to High(words) do
       begin
            if ('{SW}'=trim(words[c])) //判断尾词
              or ('　'=trim(words[c]))
              or ('、'=trim(words[c]))
              or ('，'=trim(words[c]))
              or ('”'=trim(words[c]))
              or ('。'=trim(words[c]))
              or ('的'=trim(words[c]))
              or ('好'=trim(words[c]))
              or ('等'=trim(words[c]))
              or ('看'=trim(words[c]))
              or ('听'=trim(words[c]))
              or ('说'=trim(words[c]))
              or ('给'=trim(words[c]))
              or ('步之所至'=trim(words[c]))
              or ('写给'=words[c])
              or ('任内'=words[c])
              or ('都'=trim(words[c]))
              or ('此'=trim(words[c]))
              or ('便'=trim(words[c]))
              or ('将'=trim(words[c]))
              or ('从'=trim(words[c]))
              or ('第'=trim(words[c]))
              or ('于'=trim(words[c]))
              or ('在'=trim(words[c]))
              or ('又'=trim(words[c]))
              or ('再'=trim(words[c]))
              or ('和'=trim(words[c]))
              or ('向'=trim(words[c]))
              or ('与'=trim(words[c]))
              or ('同'=trim(words[c]))
              or ('对'=trim(words[c]))
              or ('还'=trim(words[c]))
              or ('就'=trim(words[c]))
              or ('赴'=trim(words[c]))
              or ('用'=trim(words[c]))
              or ('来了'=trim(words[c]))
              or ('对于'=trim(words[c]))
              or ('提出'=words[c])
              or ('来到'=trim(words[c]))
              or ('出席'=trim(words[c]))
              or ('很'=trim(words[c])) //尾词为“很”
              or ('笑'=trim(words[c])) //尾词为“握”
              or ('笑着'=trim(words[c])) //尾词为“握”
              or ('微笑'=trim(words[c])) //尾词为“握”
              or ('握'=trim(words[c])) //尾词为“握”
              or ('握着'=trim(words[c])) //尾词为“握着”
              or ('拿'=trim(words[c])) //尾词为“拿”
              or ('拿着'=trim(words[c])) //尾词为“拿着”
              or ('拿起'=trim(words[c])) //尾词为“拿起”
              or ('再次'=trim(words[c])) //尾词为“再次”
              or ('看望'=words[c])
              or ('V'=CheckCiXing(words[c]))  //尾词为动词
              or (strtointdef(words[c],-1)<>-1)
               then
            begin
              if ''<>trim(personName) then
              begin
                if length(personName)=1 then  //如果只取了姓氏，则继续往下查找
                begin  //例如 ： 副主席张又侠
                   if ''=personName then
                       personName:=words[c]
                    else
                       personName:=personName+words[c];

                   continue;
                end;

                form1.Memo2.Lines.Add('[姓氏]'+words[w]+personName);

              end;
              personName:='';
              break;
            end
            else
            begin
                if ''=personName then
                   personName:=words[c]
                else
                   personName:=personName+words[c];

                if length(personName)>=2+length(words[w]) then
                begin
                   if isPersonFirstName(personName[1]) then //首个字是否为中国人的姓名
                   begin
                     form1.Memo2.Lines.Add('@@'+words[w]+personName);
                   end;
                   personName:='';
                   break;
                end;



            end;
       end;//for c end
    end; //书记
    {$EndRegion}

    {$Region '省长'}
      if ('省长'=words[w]) or ('省委副书记的'=words[w])or ('省委副书记'=words[w]) then
      begin
         for  c:= w+1 to High(words) do
         begin

              if ('{SW}'=trim(words[c]))  //判断尾词
                or ('　'=trim(words[c]))
                or ('、'=trim(words[c]))
                or ('，'=trim(words[c]))
                or ('又'=trim(words[c])) //尾词为“时”
                or ('时'=trim(words[c])) //尾词为“时”
                or ('很'=trim(words[c])) //尾词为“很”
                or ('笑'=trim(words[c])) //尾词为“握”
                or ('说'=words[c]) //尾词为“说”
                or ('地'=words[c]) //尾词为“地”
                or ('笑着'=trim(words[c])) //尾词为“握”
                or ('握'=trim(words[c])) //尾词为“握”
                or ('拿'=trim(words[c])) //尾词为“拿”
                or ('的'=trim(words[c]))   //尾词为“的”
                or ('V'=CheckCiXing(words[c]))  //尾词为动词
                or (strtointdef(words[c],-1)<>-1)
              then
              begin
                if ''<>trim(personName) then
                begin
                  if length(personName)=1 then //当只取了姓氏时，则继续查找
                  begin //处理的情况为：省长/张/又/侠/，/
                      if ''=personName then
                        personName:=words[c]
                     else
                         personName:=personName+words[c];
                     continue;
                  end;
                  form1.Memo2.Lines.Add('[]'+words[w]+personName);
                end;

                personName:='';
                break;
              end
              else
              begin
                  if ''=personName then
                     personName:=words[c]
                  else
                     personName:=personName+words[c];

                 if ('·'=words[c]) then  WGRM:=true;
                 if  ('{SW}'=trim(words[c]))  //判断尾词
                      or ('　'=trim(words[c]))
                      or ('、'=trim(words[c]))
                      or ('又'=trim(words[c]))
                      or ('时'=trim(words[c])) //尾词为“时”
                      or ('很'=trim(words[c])) //尾词为“很”
                      or ('笑'=trim(words[c])) //尾词为“握”
                      or ('说'=words[c]) //尾词为“说”
                      or ('地'=words[c]) //尾词为“地”
                      or ('笑着'=trim(words[c])) //尾词为“握”
                      or ('握'=trim(words[c])) //尾词为“握”
                      or ('拿'=trim(words[c])) //尾词为“拿”
                      or ('的'=trim(words[c]))   //尾词为“的”
                      or ('V'=CheckCiXing(words[c]))  //尾词为动词
                      or (strtointdef(words[c],-1)<>-1)  //尾词为动词
                 then
                 begin
                   if WGRM then
                   begin   //处理外国人名
                      if (length(personName)>=13) then
                        begin
                           form1.Memo2.Lines.Add('【外国人名】'+words[w]+personName+words[c-1]);
                           personName:='';
                           WGRM:=false;
                           break;
                        end;
                   end
                   else
                   if (length(personName)>=2) then //处理中国人名
                   begin
                       form1.Memo2.Lines.Add('【中国人名】'+words[w]+personName+words[c+1]);
                       personName:='';
                       break;
                   end;
                 end;



              end;


         end;//for c end
      end; //省长
    {$EndRegion}

    {$Region '部长'}
      if ('部长'=words[w]) or ('副部长'=words[w]) then
      begin
         for  c:= w+1 to High(words) do
         begin
              if ('{SW}'=trim(words[c]))  //判断尾词
                or ('　'=trim(words[c]))
                or ('、'=trim(words[c]))
                or ('，'=trim(words[c]))
                or ('。'=trim(words[c]))
                or ('“'=trim(words[c]))
                or ('”'=trim(words[c]))
                or ('）'=trim(words[c]))
                or ('等'=trim(words[c]))
                or ('和'=trim(words[c])) //尾词为“和”
                or ('很'=trim(words[c])) //尾词为“很”
                or ('笑'=trim(words[c])) //尾词为“握”
                or ('笑着'=trim(words[c])) //尾词为“握”
                or ('微笑'=trim(words[c])) //尾词为“握”
                or ('握'=trim(words[c])) //尾词为“握”
                or ('握着'=trim(words[c])) //尾词为“握着”
                or ('拿'=trim(words[c])) //尾词为“拿”
                or ('拿着'=trim(words[c])) //尾词为“拿着”
                or ('拿起'=trim(words[c])) //尾词为“拿起”
                or ('再次'=trim(words[c])) //尾词为“再次”
                or ('看望'=words[c])
                or ('V'=CheckCiXing(words[c]))  //尾词为动词
                or (strtointdef(words[c],-1)<>-1)
                 then
              begin
                if ''<>trim(personName) then
                  form1.Memo2.Lines.Add(words[w]+personName);
                personName:='';
                break;
              end
              else
              begin
                  if ''=personName then
                     personName:=words[c]
                  else
                     personName:=personName+words[c];
                  if length(personName)>=3 then
                  begin
                     form1.Memo2.Lines.Add(words[w]+personName);
                     personName:='';
                     break;
                  end;
              end;
         end;//for c end
      end; //部长
    {$EndRegion}

    {$Region '院长'}
    if ('院长'=words[w]) or ('副院长'=words[w]) or ('教授'=words[w]) or ('主任'=words[w])
     or ('文学家'=words[w]) or ('董事长'=words[w]) or ('副董事长'=words[w]) or ('总经理'=words[w])
    then //特定前导词
    begin  //主要针对中国人名，外国人名暂不考虑
       for  c:= w+1 to High(words) do
       begin
            if ('{SW}'=trim(words[c]))  //判断尾词
              or ('　'=trim(words[c]))
              or ('、'=trim(words[c]))
              or ('，'=trim(words[c]))
              or ('。'=trim(words[c]))
              or ('”'=trim(words[c]))
              or ('“'=trim(words[c]))
              or ('—'=trim(words[c]))
              or ('）'=trim(words[c]))
              or ('（'=trim(words[c]))
              or ('一起'=trim(words[c]))
              or ('联合'=trim(words[c]))
              or ('合作'=trim(words[c]))
              or ('共同'=trim(words[c]))
              or ('研究'=trim(words[c]))
              or ('牵头'=trim(words[c]))
              or ('表示'=trim(words[c]))
              or ('担任'=trim(words[c]))

              or ('当选'=trim(words[c]))

              or ('很'=trim(words[c])) //尾词为“很”
              or ('笑'=trim(words[c])) //尾词为“握”
              or ('笑着'=trim(words[c])) //尾词为“握”
              or ('微笑'=trim(words[c])) //尾词为“握”
              or ('握'=trim(words[c])) //尾词为“握”
              or ('握着'=trim(words[c])) //尾词为“握着”
              or ('拿'=trim(words[c])) //尾词为“拿”
              or ('拿着'=trim(words[c])) //尾词为“拿着”
              or ('拿起'=trim(words[c])) //尾词为“拿起”
              or ('再次'=trim(words[c])) //尾词为“再次”
              or ('V'=CheckCiXing(words[c]))  //尾词为动词
              or ('为'=trim(words[c]))
              or ('任'=trim(words[c]))
              or ('上任'=trim(words[c]))
              or (strtointdef(words[c],-1)<>-1)
               then
            begin
              if ''<>trim(personName) then
              begin
                if length(words[w]+personName)<length(words[w])+2 then
                begin
                  if ''=personName then
                   personName:=words[c]
                  else
                     personName:=personName+words[c];

                  continue;
                end;

                form1.Memo2.Lines.Add('【院长、教授@】'+words[w]+personName);
              end;
              personName:='';
              break;
            end
            else
            begin
                if ''=personName then
                   personName:=words[c]
                else
                   personName:=personName+words[c];

                if (length(personName)>=length(words[w])+2)  then
                begin
                   form1.Memo2.Lines.Add('【院长、教授】'+words[w]+personName);
                   personName:='';
                   break;
                end;
            end;
       end;//for c end
    end; //院长
    {$EndRegion}


   {$region '村'}
    if '村'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do //从后往前读取
        begin
            if ('，'=words[c])   //前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('，'=words[c])
              or ('{SW}'=words[c])
              or ('是'=words[c])
              or ('的'=words[c])
              or ('与'=words[c])
              or ('和'=words[c])
              or ('以'=words[c])
              or ('为'=words[c])
              or ('乡'=words[c])
              or ('个'=words[c])
              or ('这个'=words[c])
              or ('没有'=words[c])
              or ('垫底'=words[c])
              or ('我们'=words[c])
              or ('一'=words[c])
              or ('第一'=words[c])
              or ('该'=words[c])
              or ('到'=words[c])
              or ('沿'=words[c])
              or ('历经'=words[c])
              or ('视察'=words[c])
              or ('通过'=words[c])
              or ('派驻'=words[c])
              or ('捐助'=words[c]) //动词
              or ('其中'=words[c])
              or ('有'=words[c])
              or ('到达'=words[c])
              or ('到了'=words[c])
              or ('抵达'=words[c])
              or ('没有'=words[c])
              or ('对'=words[c])
              or ('有了'=words[c])
              or ('了'=words[c])
              or ('来到'=words[c])
              or ('来到了'=words[c])
              or ('走进了'=words[c])
              or ('走进'=words[c])
              or ('走出'=words[c])
              or ('走出了'=words[c])
              or ('回到'=words[c])
              or ('回到了'=words[c])
              or ('在'=words[c])
              or ('但'=words[c])
              or ('同'=words[c])
              or ('虽然'=words[c])
              or ('但是'=words[c])
              or ('而且'=words[c])
              or ('并且'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('位于'=words[c])
              or ('前往'=words[c])
              or ('爬上'=words[c])
              or ('困难'=words[c])
              or ('支持'=words[c])
              or ('踏访'=words[c])
              or ('寻访'=words[c])
              or ('仿佛'=words[c])
              or ('管委会'=words[c])   // 自治区/科协/驻/海/源/县/甘/盐池/管委会/张/寨/村/和/盐池/村/第一书记/，/自
              or ('乡'=StrUtils.ReverseString(words[c])[1])
              or ('县'=StrUtils.ReverseString(words[c])[1])//山东/单县/张/寨/村/，/志愿者/举办/孝/善/敬老/饺子宴/，/欢乐/幸福/迎新春/
              then
            begin
            //  showmessage('ccc');
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];


                 end; //for i end
              end;
              if (''<>trim(entityName)) and (length(trim(entityName))>=3) and (length(trim(entityName))<=10) then
                 form1.Memo2.Lines.Add('【村】'+entityName);

              entityName:='';
              break;
            end
            else
            begin
              // 第1种情形 ： 由/张/寨/村/地处/丰县/凤城/街道/最/东北/处/
              // 第2种情形 ： 张/寨/村/地处/丰县/凤城/街道/最/东北/处/

               if ('，'=words[c])   //前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('，'=words[c])
              or ('{SW}'=words[c])
              or ('由'=words[c])
              or ('的'=words[c])
              or ('与'=words[c])
              or ('和'=words[c])
              or ('以'=words[c])
              or ('为'=words[c])
              or ('乡'=words[c])
              or ('个'=words[c])
              or ('这个'=words[c])
              or ('没有'=words[c])
              or ('垫底'=words[c])
              or ('我们'=words[c])
              or ('一'=words[c])
              or ('第一'=words[c])
              or ('该'=words[c])
              or ('到'=words[c])
              or ('沿'=words[c])
              or ('历经'=words[c])
              or ('视察'=words[c])
              or ('通过'=words[c])
              or ('派驻'=words[c])
              or ('捐助'=words[c]) //动词
              or ('其中'=words[c])
              or ('有'=words[c])
              or ('到达'=words[c])
              or ('到了'=words[c])
              or ('抵达'=words[c])
              or ('没有'=words[c])
              or ('对'=words[c])
              or ('有了'=words[c])
              or ('了'=words[c])
              or ('来到'=words[c])
              or ('来到了'=words[c])
              or ('走进了'=words[c])
              or ('走进'=words[c])
              or ('走出'=words[c])
              or ('走出了'=words[c])
              or ('回到'=words[c])
              or ('回到了'=words[c])
              or ('在'=words[c])
              or ('但'=words[c])
              or ('同'=words[c])
              or ('虽然'=words[c])
              or ('但是'=words[c])
              or ('而且'=words[c])
              or ('并且'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('位于'=words[c])
              or ('前往'=words[c])
              or ('爬上'=words[c])
              or ('困难'=words[c])
              or ('支持'=words[c])
              or ('踏访'=words[c])
              or ('寻访'=words[c])
              or ('管委会'=words[c])   // 自治区/科协/驻/海/源/县/甘/盐池/管委会/张/寨/村/和/盐池/村/第一书记/，/自
              or ('乡'=StrUtils.ReverseString(words[c])[1])
              or ('县'=StrUtils.ReverseString(words[c])[1])//山东/单县/张/寨/村/，/志愿者/举办/孝/善/敬老/饺子宴/，/欢乐/幸福/迎新春/
              then

                break;

               if ''=entityName then
                       entityName:=words[c]
                    else
                       entityName:=words[c]+entityName;

              //  showmessage(entityName);



            end;
        end; //for c end

       if (''<>trim(entityName)) and (pos('村',entityName)=0) and (length(trim(entityName))>=2) and (length(trim(entityName))<=10) then
                 form1.Memo2.Lines.Add('【村2】'+entityName+words[w]);
        //w:=
    end; //村
    {$endregion}

   {$region '村等'}
    if '村等'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('，'=words[c])
              or ('{SW}'=words[c])
              or ('的'=words[c])
              or ('为'=words[c])
              or ('和'=words[c])
              or ('以'=words[c])
              or ('乡'=words[c])
              or ('个'=words[c])
              or ('一'=words[c])
              or ('第一'=words[c])
              or ('该'=words[c])
              or ('到'=words[c])
              or ('通过'=words[c])
              or ('派驻'=words[c])
              or ('捐助'=words[c]) //动词
              or ('其中'=words[c])
              or ('有'=words[c])
              or ('来到'=words[c])
              or ('到达'=words[c])
              or ('到了'=words[c])
              or ('抵达'=words[c])
              or ('没有'=words[c])
              or ('对'=words[c])
              or ('有了'=words[c])
              or ('了'=words[c])
              or ('在'=words[c])
              or ('但'=words[c])
              or ('虽然'=words[c])
              or ('但是'=words[c])
              or ('而且'=words[c])
              or ('并且'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('位于'=words[c])
              or ('前往'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=length(words[w])) and (length(trim(entityName))<=12)  then
                 form1.Memo2.Lines.Add('【村等】'+entityName.Replace('等',''));
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //村等
    {$endregion}

   {$region '乡'}
    if '乡'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('，'=words[c])
              or ('{SW}'=words[c])
              or ('让'=words[c])
              or ('以'=words[c])
              or ('县'=words[c])
              or ('个'=words[c])
              or ('一'=words[c])
              or ('第一'=words[c])
              or ('该'=words[c])
              or ('到'=words[c])
              or ('建'=words[c])
              or ('捐助'=words[c]) //动词
              or ('其中'=words[c])
              or ('有'=words[c])
              or ('来到'=words[c])
              or ('到达'=words[c])
              or ('到了'=words[c])
              or ('抵达'=words[c])
              or ('没有'=words[c])
              or ('对'=words[c])
              or ('有了'=words[c])
              or ('了'=words[c])
              or ('来到了'=words[c])
              or ('走进了'=words[c])
              or ('走进'=words[c])
              or ('走出'=words[c])
              or ('走出了'=words[c])
              or ('回到'=words[c])
              or ('回到了'=words[c])
              or ('在'=words[c])
              or ('但'=words[c])
              or ('虽然'=words[c])
              or ('但是'=words[c])
              or ('而且'=words[c])
              or ('并且'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('位于'=words[c])
              or ('前往'=words[c])
              or ('时任'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=2)and (length(trim(entityName))<=10)   then
                 form1.Memo2.Lines.Add('【乡】'+entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //乡
    {$endregion}

   {$region '镇'}
    if '镇'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])   //前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('（'=words[c])
              or ('）'=words[c])
              or ('，'=words[c])
              or ('—'=words[c])
              or ('{SW}'=words[c])
              or ('的'=words[c])
              or ('为'=words[c])
              or ('以'=words[c])
              or ('某'=words[c])
              or ('我'=words[c])
              or ('县'=words[c])
              or ('个'=words[c])
              or ('一'=words[c])
              or ('第一'=words[c])
              or ('该'=words[c])
              or ('到'=words[c])
              or ('通过'=words[c])
              or ('捐助'=words[c]) //动词
              or ('其中'=words[c])
              or ('有'=words[c])
              or ('来到'=words[c])
              or ('到达'=words[c])
              or ('到了'=words[c])
              or ('抵达'=words[c])
              or ('没有'=words[c])
              or ('对'=words[c])
              or ('有了'=words[c])
              or ('了'=words[c])
              or ('来到了'=words[c])
              or ('走进了'=words[c])
              or ('走进'=words[c])
              or ('走出'=words[c])
              or ('走出了'=words[c])
              or ('回到'=words[c])
              or ('回到了'=words[c])
              or ('在'=words[c])
              or ('但'=words[c])
              or ('虽然'=words[c])
              or ('但是'=words[c])
              or ('而且'=words[c])
              or ('并且'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('前往'=words[c])
              or ('借助'=words[c])
              or ('作为'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>2) then
                 form1.Memo2.Lines.Add('【镇】'+entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //镇
    {$endregion}

   {$region '县'}
    if ('县'=words[w]) or ('贫困县'=words[w]) then
    begin
        entityName:='';
      //  showmessage(words[w]);
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])   //特定前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('： '=words[c])
              or ('《'=words[c])
              or ('（'=words[c])
              or ('）'=words[c])
              or ('，'=words[c])
              or ('{SW}'=words[c])
              or ('以'=words[c])
              or ('某'=words[c])
              or ('我'=words[c])
              or ('市'=words[c])
              or ('个'=words[c])
              or ('了'=words[c])
              or ('个'=words[c])
              or ('一'=words[c])
              or ('第一'=words[c])
              or ('该'=words[c])
              or ('到'=words[c])
              or ('有'=words[c])
              or ('穷'=words[c])
              or ('大'=words[c])
              or ('治'=words[c])
              or ('驻'=words[c])
              or ('通过'=words[c])
              or ('都是'=words[c])//动词
              or ('就是'=words[c])//动词
              or ('捐助'=words[c]) //动词
              or ('其中'=words[c])
              or ('来到'=words[c])
              or ('到达'=words[c])
              or ('到了'=words[c])
              or ('抵达'=words[c])
              or ('没有'=words[c])
              or ('对'=words[c])
              or ('有了'=words[c])
              or ('来到了'=words[c])
              or ('走进了'=words[c])
              or ('走进'=words[c])
              or ('走出'=words[c])
              or ('走出了'=words[c])
              or ('回到'=words[c])
              or ('回到了'=words[c])
              or ('在'=words[c])
              or ('但'=words[c])
              or ('虽然'=words[c])
              or ('但是'=words[c])
              or ('而且'=words[c])
              or ('并且'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('关于'=words[c])
              or ('省市'=words[c])
              or ('位于'=words[c])
              or ('前往'=words[c])
              or ('时任'=words[c])
              or ('确保'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
            //  showmessage(entityName);
              if ''<>trim(entityName) then
              begin
                if length(trim(entityName))>=1+length(words[w]) then
                 form1.Memo2.Lines.Add('【县】'+entityName);
              end;
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //县
    {$endregion}

    {$region '市'}
    if '市'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])  //前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('（'=words[c])
              or ('，'=words[c])
              or ('{SW}'=words[c])
              or ('和'=words[c])
              or ('的'=words[c])
              or ('以'=words[c])
              or ('某'=words[c])
              or ('我'=words[c])
              or ('省'=words[c])
              or ('自治区'=words[c])
              or ('一'=words[c])
              or ('个'=words[c])
              or ('了'=words[c])
              or ('是'=words[c])
              or ('有'=words[c])
              or ('没有'=words[c])
              or ('对'=words[c])
              or ('有了'=words[c])
              or ('捐助'=words[c]) //动词
              or ('其中'=words[c])
              or ('来到'=words[c])
              or ('到达'=words[c])
              or ('到了'=words[c])
              or ('抵达'=words[c])
              or ('直达'=words[c])
              or ('看到'=words[c])
              or ('经过'=words[c])
              or ('路过'=words[c])
              or ('通过'=words[c])
              or ('看了'=words[c])
              or ('吃了'=words[c])
              or ('来到了'=words[c])
              or ('走进了'=words[c])
              or ('走进'=words[c])
              or ('走出'=words[c])
              or ('走出了'=words[c])
              or ('回到'=words[c])
              or ('回到了'=words[c])
              or ('在'=words[c])
              or ('但'=words[c])
              or ('首届'=words[c])
              or ('虽然'=words[c])
              or ('但是'=words[c])
              or ('而且'=words[c])
              or ('并且'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('位于'=words[c])
              or ('前往'=words[c])
              or ('纪委'=words[c])
              or ('接受'=words[c])
              or ('建'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if ''<>trim(entityName) then
              begin
                if (length(trim(entityName))>=2) and (length(trim(entityName))<8) then
                 form1.Memo2.Lines.Add('【市】'+entityName);
              end;
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //市
    {$endregion}

    {$region '节'}
    if '节'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('这'=words[c])
              or ('那'=words[c])
              or ('个'=words[c])
              or ('以'=words[c])
              or ('了'=words[c])
              or ('在'=words[c])
              or ('但'=words[c])
              or ('参与'=words[c])
              or ('参加'=words[c])
              or ('首届'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=2) then
                 form1.Memo2.Lines.Add('【节】'+entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //节
    {$endregion}

    {$region '节等'}
    if '节等'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('以'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('但'=words[c])
              or ('参与'=words[c])
              or ('参加'=words[c])
              or ('首届'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=4)then
              begin
                 form1.Memo2.Lines.Add('【节等】'+entityName.Replace('节等','节'));
              end;
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //节等
    {$endregion}

    {$region '旅游节'}
    if '旅游节'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('以'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('与'=words[c])
              or ('和'=words[c])
              or ('但'=words[c])
              or ('参与'=words[c])
              or ('参加'=words[c])
              or ('首届'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=4)then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //旅游节
    {$endregion}

    {$region '文化节'}
    if '文化节'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('以'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('和'=words[c])
              or ('与'=words[c])
              or ('但'=words[c])
              or ('举办'=words[c])
              or ('参与'=words[c])
              or ('参加'=words[c])
              or ('首届'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=4)then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //文化节
    {$endregion}

    {$region '景区'}
    if ('景区'=words[w]) then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('的'=words[c])
              or ('以'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('正在'=words[c])
              or ('参观'=words[c])
              or ('访问'=words[c])
              or ('创立'=words[c])
              or ('创建'=words[c])
              or ('建立'=words[c])
              or ('成立'=words[c])
              or ('一些'=words[c])
              or ('诸多'=words[c])
              or ('很多'=words[c])
              or ('许多'=words[c])
              or ('大量'=words[c])
              or ('到达'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('看到'=words[c])
              or ('发现'=words[c])
              or ('开发'=words[c])
              or ('规划'=words[c])
              or ('游览'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('创建'=words[c])
              or ('提升'=words[c])
              or ('建设'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=4)then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //景区
    {$endregion}

    {$region '风景区,风光带,旅游区'}
    if ('风景区'=words[w]) or ('风光带'=words[w]) or ('旅游区'=words[w]) then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('的'=words[c])
              or ('以'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('正在'=words[c])
              or ('参观'=words[c])
              or ('访问'=words[c])
              or ('创立'=words[c])
              or ('创建'=words[c])
              or ('建立'=words[c])
              or ('成立'=words[c])
              or ('一些'=words[c])
              or ('诸多'=words[c])
              or ('很多'=words[c])
              or ('许多'=words[c])
              or ('大量'=words[c])
              or ('到达'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('看到'=words[c])
              or ('发现'=words[c])
              or ('开发'=words[c])
              or ('规划'=words[c])
              or ('游览'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('创建'=words[c])
              or ('提升'=words[c])
              or ('建设'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=5)then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //风景区
    {$endregion}

    {$region '园'}
    if '园'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('的'=words[c])
              or ('以'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('同意'=words[c])
              or ('实施'=words[c])
              or ('设计'=words[c])
              or ('策划'=words[c])
              or ('正在'=words[c])
              or ('创立'=words[c])
              or ('创建'=words[c])
              or ('建立'=words[c])
              or ('成立'=words[c])
              or ('参观'=words[c])
              or ('访问'=words[c])
              or ('一些'=words[c])
              or ('诸多'=words[c])
              or ('很多'=words[c])
              or ('许多'=words[c])
              or ('大量'=words[c])
              or ('到达'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('来到'=words[c])
              or ('看到'=words[c])
              or ('发现'=words[c])
              or ('开发'=words[c])
              or ('规划'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('游览'=words[c])then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=3) then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //园
    {$endregion}

    {$region '公园'}
    if '公园'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or ('—'=words[c])
              or ('{SW}'=words[c])
              or ('的'=words[c])
              or ('以'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('正在'=words[c])
              or ('参观'=words[c])
              or ('访问'=words[c])
              or ('创立'=words[c])
              or ('创建'=words[c])
              or ('建立'=words[c])
              or ('成立'=words[c])
              or ('一些'=words[c])
              or ('诸多'=words[c])
              or ('很多'=words[c])
              or ('许多'=words[c])
              or ('大量'=words[c])
              or ('到达'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('看到'=words[c])
              or ('发现'=words[c])
              or ('开发'=words[c])
              or ('规划'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('游览'=words[c])then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              //showmessage(entityName);
              if (''<>trim(entityName)) and (length(trim(entityName))>=4) then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //公园
    {$endregion}

    {$region '古城'}
    if '古城'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('和'=words[c])
              or ('与'=words[c])
              or ('到'=words[c])
              or ('正在'=words[c])
              or ('参观'=words[c])
              or ('访问'=words[c])
              or ('创立'=words[c])
              or ('创建'=words[c])
              or ('建立'=words[c])
              or ('成立'=words[c])
              or ('一些'=words[c])
              or ('诸多'=words[c])
              or ('很多'=words[c])
              or ('许多'=words[c])
              or ('大量'=words[c])
              or ('到达'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('看到'=words[c])
              or ('发现'=words[c])
              or ('开发'=words[c])
              or ('规划'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('游览'=words[c])then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              if (''<>trim(entityName)) and (length(trim(entityName))>=4) then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //古城
    {$endregion}

    {$region '高速公路,公路,路'}
    if ('高速公路'=words[w]) or ('公路'=words[w]) or ('路'=words[w])then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])    //前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or ('“'=words[c])
              or ('”'=words[c])
              or ('{SW}'=words[c])
              or ('之'=words[c])
              or ('的'=words[c])
              or ('在'=words[c])
              or ('了'=words[c])
              or ('和'=words[c])
              or ('与'=words[c])
              or ('至'=words[c])
              or ('一些'=words[c])
              or ('诸多'=words[c])
              or ('很多'=words[c])
              or ('许多'=words[c])
              or ('大量'=words[c])
              or ('行驶'=words[c])
              or ('走'=words[c])
              or ('修建'=words[c])
              or ('记者'=words[c])
              or ('来到'=words[c])
              or ('到达'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('看到'=words[c])
              or ('发现'=words[c])
              or ('开发'=words[c])
              or ('规划'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('支教'=words[c])
              or ('回家'=words[c])
              or ('硬化'=words[c])
              or ('支持'=words[c])
              or ('没有'=words[c])
              or ('奋斗'=words[c])
              or ('位于'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              if (''<>trim(entityName)) and (length(trim(entityName))>=3) then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //公路
    {$endregion}

    {$region '总部'}
    if '总部'=words[w] then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('的'=words[c])
              or ('将'=words[c])
              or ('对'=words[c])
              or ('个'=words[c])
              or ('在'=words[c])
              or ('在于'=words[c])
              or ('通过'=words[c])
              or ('了'=words[c])
              or ('和'=words[c])
              or ('与'=words[c])
              or ('创立'=words[c])
              or ('创建'=words[c])
              or ('建立'=words[c])
              or ('成立'=words[c])
              or ('一些'=words[c])
              or ('诸多'=words[c])
              or ('很多'=words[c])
              or ('许多'=words[c])
              or ('大量'=words[c])
              or ('走进'=words[c])
              or ('经过'=words[c])
              or ('前往'=words[c])
              or ('到达'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('看到'=words[c])
              or ('开发'=words[c])
              or ('规划'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('访问'=words[c])
              or ('赠予'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              if (''<>trim(entityName)) and (length(trim(entityName))>=4) then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //总部
    {$endregion}


    {$region '有限公司,公司,集团'}
    if ('有限公司'=words[w]) or ('公司'=words[w]) or ('总公司'=words[w]) or ('分公司'=words[w])
     or ('集团公司'=words[w])  or ('股份公司'=words[w])  //尾词
    or ('集团'=words[w])
    or ('美术馆'=words[w])
    or ('文学馆'=words[w])
    or ('度假村'=words[w])
    or ('合作社'=words[w])
    or ('旗舰店'=words[w])
    or ('医院'=words[w])
    or ('瑞金医院'=words[w])
    or ('管理站'=words[w])
    or ('地产'=words[w])
    or ('重工'=words[w])
    or ('职业中学'=words[w])
    or ('开发区'=words[w])
    or ('工业园'=words[w])
    or ('示范园'=words[w])
    or ('研究所'=words[w])
    or ('师范大学'=words[w])
    or ('工程系'=words[w])
    or ('基金会'=words[w])
    or ('管委会'=words[w])
    or ('实训中心'=words[w])
    or ('事务所'=words[w])
    then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if
              (#13=words[c])     //前导词
              or(#10=words[c])
              or('，'=words[c])
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('“'=words[c])
              or ('”'=words[c])
              or (' '=words[c])
              or ('：'=words[c])
              or ('？'=words[c])
              or ('《'=words[c])
              or ('（'=words[c])
              or ('）'=words[c])
              or ('。'=words[c])
              or ('◆'=words[c])
              or ('—'=words[c])
              or ('】'=words[c])
              or ('【'=words[c])
              or ('{SW}'=words[c])
              or ('从'=words[c])
              or ('驻'=words[c])
              or ('家'=words[c])
              or ('等'=words[c])
              or ('实力雄厚'=words[c])
              or ('各'=words[c])
              or ('到'=words[c])
              or ('的'=words[c])
              or ('除'=words[c])
              or ('去'=words[c])
              or ('所有'=words[c])
              or ('对'=words[c])
              or ('对本'=words[c])
              or ('对于'=words[c])
              or ('归属'=words[c])
              or ('归属于'=words[c])
              or ('在'=words[c])
              or ('在于'=words[c])
              or ('通过'=words[c])
              or ('为'=words[c])
              or ('了'=words[c])
              or ('成立了'=words[c])
              or ('着'=words[c])
              or ('和'=words[c])
              or ('与'=words[c])
              or ('组建'=words[c])
              or ('组建了'=words[c])
              or ('创立'=words[c])
              or ('创建'=words[c])
              or ('建立'=words[c])
              or ('成立'=words[c])
              or ('简称'=words[c])
              or ('走过'=words[c])
              or ('走入'=words[c])
              or ('进入'=words[c])
              or ('走进'=words[c])
              or ('经过'=words[c])
              or ('前往'=words[c])
              or ('到达'=words[c])
              or ('抵达'=words[c])
              or ('开发'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('看到'=words[c])
              or ('离开'=words[c])
              or ('视察'=words[c])
              or ('考察'=words[c])
              or ('规划'=words[c])
              or ('设立'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('这家'=words[c])
              or ('以'=words[c])
              or ('该'=words[c])
              or ('某'=words[c])
              or ('我'=words[c])
              or ('省'=words[c])
              or ('自治区'=words[c])
              or ('一家'=words[c])
              or ('多家'=words[c])
              or ('数家'=words[c])
              or ('关联'=words[c])
              or ('别家'=words[c])
              or ('其他'=words[c])
              or ('V'=CheckCiXing(words[c]))  //为动词
              then
            begin
              if w-c+1<=15 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end; //for i end
              end;
              if (''<>trim(entityName)) and (length(trim(entityName))>=length(words[w])+2) then
              begin  // showmessage(words[c]);

                if ('和'<>words[c])and ('与'<>words[c])
                and ('关联'<>words[c])
                and ('一家'<>words[c])
                and ('数家'<>words[c])
                and ('关联'<>words[c])
                and('，'<>words[c])
                and  ('。'<>words[c])
                and  ('、'<>words[c])
                and  ('；'<>words[c])
                and  ('？'<>words[c])
                and ('　'<>words[c])
                and ('“'<>words[c])
                and ('”'<>words[c])
                and (' '<>words[c])
                and ('：'<>words[c])
                and ('？'<>words[c])
                and ('《'<>words[c])
                and ('（'<>words[c])
                and ('）'<>words[c])
                and ('。'<>words[c])
                and ('◆'<>words[c])
                and ('—'<>words[c])
                and ('】'<>words[c])
                and ('【'<>words[c])
                and ('简称'<>words[c])
                and ('着'<>words[c])
                and ('的'<>words[c])
                and ('在'<>words[c])
                and ('驻'<>words[c])
                and ('以'<>words[c])
                and ('从'<>words[c])
                and ('到'<>words[c])
                and ('为'<>words[c])
                and ('别家'<>words[c])
                and ('其他'<>words[c])
                and ('V'<>CheckCiXing(words[c]))
                  then  //直到碰到特定这些文字中的一个时为止
                begin
                  entityName:='';
                  continue;
                end;


                if pos('我们',entityName)=0 then
                begin
                   form1.Memo2.Lines.Add('【公司】'+entityName);
                end;



              end;
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //公司
    {$endregion}


    {$region '电台,电视台,电视网'}
    if ('电台'=words[w]) or ('电视台'=words[w])or ('电视网'=words[w]) then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do
        begin
            if ('，'=words[c])   //前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or ('（'=words[c])
              or ('('=words[c])
              or (' '=words[c])
              or ('{SW}'=words[c])
              or ('在'=words[c])
              or ('在于'=words[c])
              or ('通过'=words[c])
              or ('经过'=words[c])
              or ('走进'=words[c])
              or ('走入'=words[c])
              or ('赶往'=words[c])
              or ('直往'=words[c])
              or ('抵达'=words[c])
              or ('路过'=words[c])
              or ('看到'=words[c])
              or ('创立'=words[c])
              or ('创建'=words[c])
              or ('建立'=words[c])
              or ('成立'=words[c])
              or ('了'=words[c])
              or ('和'=words[c])
              or ('与'=words[c])
              or ('到'=words[c])
              or ('作为'=words[c])
              or ('一些'=words[c])
              or ('诸多'=words[c])
              or ('很多'=words[c])
              or ('许多'=words[c])
              or ('大量'=words[c])
              or ('经过'=words[c])
              or ('前往'=words[c])
              or ('到达'=words[c])
              or ('开发'=words[c])
              or ('规划'=words[c])
              or ('著名'=words[c])
              or ('著名的'=words[c])
              or ('地方'=words[c])
              or ('时任'=words[c])
              or ('没有'=words[c])
              or ('游览'=words[c])
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              if (''<>trim(entityName)) and (length(trim(entityName))>=4) then
                 form1.Memo2.Lines.Add(entityName);
              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //电台
    {$endregion}

    {$region 'XXX说,XXX率,XXX主席'}
    if ('说'=words[w])   //特定尾词
       or ('未'=words[w])
       or ('率'=words[w])
       or ('率领'=words[w])
       or ('率领'=words[w])
       or ('陪同'=words[w])  // 陪同
       or ('明说'=words[w])
       or ('会见'=words[w])
       or ('检阅'=words[w])
       or ('宣布'=words[w])
       or ('指出'=words[w])
       or ('表示'=words[w])
       or ('强调'=words[w])
       or ('讲话'=words[w])
       or ('致贺信'=words[w])
       or ('致贺电'=words[w])
       or ('主席'=words[w])
       or ('出席'=words[w])
       or ('同志'=words[w]) //同志
       or ('援引'=words[w])
       or ('总书记'=words[w])
       or  ('同时表示'=words[w])
       or  ('同时指出'=words[w])
       or  ('同时强调'=words[w])
       or ('社区'=words[w])
       or ('根据地'=words[w])
       or ('出生于'=words[w])

       then
    begin
        entityName:='';
        for c :=w-1 downto Low(words) do //往前
        begin
            if ('，'=words[c]) //特定前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or (')'=words[c])
              or ('）'=words[c])
              or ('》'=words[c])
              or ('《'=words[c])
              or ('”'=words[c])
              or ('—'=words[c])
              or ('“'=words[c])
              or ('…'=words[c])
              or ('：'=words[c])

              or ('◆'=words[c])
              or ('{SW}'=words[c])
              or ('担任'=words[c])
              or ('被'=words[c])
              or ('上'=words[c])
              or ('好'=words[c])
              or ('跟'=words[c])
              or ('同'=words[c])
              or ('并'=words[c])
              or ('了'=words[c])
              or ('于'=words[c])
              or ('的'=words[c])
              or ('有'=words[c])
              or ('赴'=words[c])
              or ('使'=words[c])
              or ('由'=words[c])
              or ('将'=words[c])
              or ('给'=words[c])
              or ('是'=words[c])
              or ('这是'=words[c])
              or ('也是'=words[c])
              or ('他'=words[c])
              or ('地'=words[c])
              or ('指'=words[c])
              or ('对'=words[c])
              or ('让'=words[c])
              or ('为'=words[c])
              or ('作为'=words[c])
              or ('她'=words[c])
              or ('对'=words[c])
              or ('时'=words[c])
              or ('中'=words[c])
              or ('到'=words[c])
              or ('当'=words[c])
              or ('但'=words[c])
              or ('被'=words[c])
              or ('着'=words[c])
              or ('篇'=words[c])
              or ('用'=words[c])
              or ('记'=words[c])
              or ('后'=words[c])
              or ('下'=words[c])
              or ('格外'=words[c])
              or ('再度'=words[c])
              or ('再次'=words[c])
              or ('这篇'=words[c])
              or ('九篇'=words[c])
              or ('多次'=words[c])
              or ('有关'=words[c])
              or ('方面'=words[c])
              or ('这是'=words[c])
              or ('成为'=words[c])
              or ('写给'=words[c])
              or ('听到'=words[c])
              or ('见到'=words[c])
              or ('引用'=words[c])
              or ('引述'=words[c])
              or ('告诉'=words[c])
              or ('以及'=words[c])
              or ('一次'=words[c])
              or ('一场'=words[c])
              or ('一组'=words[c])
              or ('多组'=words[c])
              or ('几组'=words[c])
              or ('一边'=words[c])
              or ('一同'=words[c])
              or ('那一边'=words[c])
              or ('进一步'=words[c])
              or ('再进一步'=words[c])
              or ('身份'=words[c])
              or ('纷纷'=words[c])
              or ('人员'=words[c])
              or ('赴'=words[c])
              or ('继'=words[c])
              or ('请'=words[c])
              or ('向'=words[c])
              or ('见'=words[c])
              or ('为'=words[c])
              or ('见到'=words[c])
              or ('看望'=words[c])
              or ('评价'=words[c])
              or ('又'=words[c])
              or ('和'=words[c])
              or ('与'=words[c])
              or ('我'=words[c])
              or ('在'=words[c])
              or ('在以'=words[c])
              or ('以'=words[c])
              or ('从'=words[c])
              or ('做'=words[c])
              or ('任'=words[c])
            //  or ('未'=words[c])
              or ('会议'=words[c])
              or ('全会'=words[c])
              or ('党的'=words[c])
              or ('沿着'=words[c])
              or ('在于'=words[c])
              or ('看到'=words[c])
              or ('教授'=words[c])
              or ('元首'=words[c])
              or ('峰会'=words[c])
              or ('成绩'=words[c])
              or ('成果'=words[c])
              or ('业绩'=words[c])
              or ('效益'=words[c])
              or ('效果'=words[c])
              or ('会上'=words[c])
              or ('各方'=words[c])
              or ('发言人'=words[c])
              or ('领导人'=words[c])
              or ('开玩笑'=words[c])
              or ('新闻发言人'=words[c])
              or ('联合声明'=words[c])
              or ('中央领导'=words[c])
              or ('领导'=words[c])
              or ('政协'=words[c])
              or ('县政协'=words[c])
              or ('市政协'=words[c])
              or ('省政协'=words[c])
              or ('V'=CheckCiXing(words[c]))  //为动词
              then
            begin
              if w-c+1<=12 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=trim(words[i])
                    else
                       entityName:=entityName+trim(words[i]);

                 end;
              end;
              //showmessage(entityName);


              if (''<>trim(entityName))
                 and (length(trim(entityName))>=length(words[w])+2)
                 and (Not HasNums(entityName))  //名字中不可包含数字
                 then
              begin
                if  ('与'<>words[c])
                and ('关联'<>words[c])
                and ('一家'<>words[c])
                and ('数家'<>words[c])
                and ('关联'<>words[c])
                and ('社区'<>words[c])
                and ('　'<>words[c])
                and (' '<>words[c])
                and (')'<>words[c])
                and ('）'<>words[c])
                and ('》'<>words[c])
                and ('、'<>words[c])
                and ('。'<>words[c])
                and ('，'<>words[c])
                and ('“'<>words[c])
                and ('”'<>words[c])
                and ('—'<>words[c])
                and ('：'<>words[c])
                and ('；'<>words[c])
                and ('◆'<>words[c])
                //and ('未'<>words[c])
                and ('了'<>words[c])
                and ('为'<>words[c])
                and ('作为'<>words[c])
                and ('在'<>words[c])
                and ('和'<>words[c])
                and ('同'<>words[c])
                and ('向'<>words[c])
                and ('着'<>words[c])
                and ('是'<>words[c])
                and ('但'<>words[c])
                and ('被'<>words[c])
                and ('被'<>words[c])
                and ('指'<>words[c])
                and ('到'<>words[c])
                and ('以'<>words[c])
                and ('在以'<>words[c])
                and ('用'<>words[c])
                and ('对'<>words[c])
                and ('从'<>words[c])
                and ('做'<>words[c])
                and ('任'<>words[c])
                and ('赴'<>words[c])
                and ('有'<>words[c])
                and ('的'<>words[c])
                and ('…'<>words[c])
                and ('记'<>words[c])
                and ('后'<>words[c])
                and ('下'<>words[c])
                and ('给'<>words[c])
                and ('《'<>words[c])
                and ('政协'<>words[c])
                and ('县政协'<>words[c])
                and ('市政协'<>words[c])
                and ('省政协'<>words[c])
                and ('再度'<>words[c])
                and ('再次'<>words[c])
                and ('格外'<>words[c])
                and ('进一步'<>words[c])
                and ('再进一步'<>words[c])
                and ('身份'<>words[c])
                and ('纷纷'<>words[c])
                and ('人员'<>words[c])
                and ('V'<>CheckCiXing(words[c]))
                  then  //直到碰到特定这些文字中的一个时为止
                begin
                  entityName:='';
                  continue;
                end;

                form1.Memo2.Lines.Add('【说】'+entityName{.Replace('表示','').Replace('指出','').Replace('强调','')});
              end;



              entityName:='';
              break;
            end;
        end; //for c end
        //w:=
    end; //  指出
    {$endregion}

    {$region 'XXX担任某官职'}
    if (w-1>=low(words)) and (
        ('为国家主席'=words[w-1]+words[w])
       or ('为全国政协主席'=words[w-1]+words[w])
       or ('为国家中央军委主席'=words[w-1]+words[w])
       or ('为国务院总理'=words[w-1]+words[w])
       or ('为国家副主席'=words[w-1]+words[w])
       or ('为全国人大常委会委员长'=words[w-1]+words[w])
       or ('为中央委员会总书记'=words[w-1]+words[w])
       or ('作政府工作报告'=words[w-1]+words[w])
       or ('作全国人大常委会工作报告'=words[w-1]+words[w])
       or ('作全国政协常委会工作报告'=words[w-1]+words[w])
       )
    then
    begin
        entityName:='';
        for c :=w-2 downto Low(words) do //往前查找
        begin
            if c<Low(words) then break;

             if ('，'=words[c]) //特定前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or (')'=words[c])
              or ('）'=words[c])
              or ('》'=words[c])
              or ('”'=words[c])
              or ('{SW}'=words[c])
              or ('并'=words[c])
              or ('了'=words[c])
              or ('的'=words[c])
              or ('由'=words[c])
              or ('给'=words[c])
              or ('是'=words[c])
              or ('他'=words[c])
              or ('作为'=words[c])
              or ('她'=words[c])
              or ('对'=words[c])
              or ('这是'=words[c])
              or ('成为'=words[c])
              or ('写给'=words[c])
              or ('听到'=words[c])
              or ('见到'=words[c])
              or ('引用'=words[c])
              or ('引述'=words[c])
              or ('告诉'=words[c])
              or ('一边'=words[c])
              or ('一同'=words[c])
              or ('那一边'=words[c])
              or ('向'=words[c])
              or ('见'=words[c])
              or ('见到'=words[c])
              or ('看望'=words[c])
              or ('又'=words[c])
              or ('我'=words[c])
              or ('在'=words[c])
              or ('在以'=words[c])
              or ('以'=words[c])
              or ('会议'=words[c])
              or ('全会'=words[c])
              or ('党的'=words[c])
              or ('沿着'=words[c])
              or ('在于'=words[c])
              or ('看到'=words[c])
              or ('教授'=words[c])
              or ('元首'=words[c])
              or ('峰会'=words[c])
              or ('会上'=words[c])
              or ('发言人'=words[c])
              or ('开玩笑'=words[c])
              or ('新闻发言人'=words[c])
              or ('V'=CheckCiXing(words[c]))  //为动词
              then
            begin
              if w-c+1<=length(words[w])+4 then
              begin
                 for i := c+1 to w do
                 begin
                    if ''=entityName then
                       entityName:=words[i]
                    else
                       entityName:=entityName+words[i];

                 end;
              end;
              if (''<>trim(entityName))
                 and (length(trim(entityName))>=length(words[w])+2)
                 and (length(trim(entityName))<=length(words[w])+4)
                 and (Not HasNums(entityName))  //名字中不可包含数字
                 then
              begin
                form1.Memo2.Lines.Add('【担任某官职】'+entityName);
              end;

              entityName:='';
              break;
            end;
        end; //for c end

    end; // 为国家主席   （担任某官职）
    {$endregion}

    {$region 'XXX外交思想,XXX新时代'}
    if (('外交思想'=words[w])) or ('新时代'=words[w]) or ('新闻思想'=words[w]) or ('生态文明思想'=words[w])
      or ('新时代中国特色社会主义思想'=words[w])
    then   //特定尾词
    begin
      //  /光明日报社/联合/主办/的/习近平/外交/思想理论/研讨会/在京/召开/
      //  /做/习近平/生态文明思想/的/坚定/信仰者/
        entityName:='';
        for c :=w-1 downto Low(words) do //往前
        begin
            if ('，'=words[c]) //特定前导词
              or  ('。'=words[c])
              or  ('、'=words[c])
              or  ('；'=words[c])
              or  ('？'=words[c])
              or ('　'=words[c])
              or (' '=words[c])
              or (')'=words[c])
              or ('）'=words[c])
              or ('》'=words[c])
              or ('”'=words[c])
              or ('“'=words[c])
              or ('.'=words[c])
              or ('—'=words[c])
              or (pos('.',words[c])>0)
              or (pos('—',words[c])>0)
              or ('{SW}'=words[c])
              or ('的'=words[c])
              or ('了'=words[c])
              or ('以'=words[c])
              or ('用'=words[c])
              or ('做'=words[c])
              or ('是'=words[c])
              or ('这是'=words[c])
              or ('也是'=words[c])
              or ('把'=words[c])
              or ('为'=words[c])
              or ('对'=words[c])
              or ('在'=words[c])
              or ('实'=words[c])
              or ('与'=words[c])
              or ('重要'=words[c])
              or ('学习'=words[c])
              or ('领悟'=words[c])
              or ('感悟'=words[c])
              or ('体会'=words[c])
              or ('关于'=words[c])
              or ('传播'=words[c])
              or ('好'=words[c])
              or ('V'=CheckCiXing(words[c]))  //为动词
              then
              begin
                 if w-c+1<=length(words[w])+10 then
                  begin
                     for i := c+1 to w do
                     begin
                        if ''=entityName then
                           entityName:=words[i]
                        else
                           entityName:=entityName+words[i];

                     end;
                  end;
                  if (''<>trim(entityName)) and (length(trim(entityName))>=5)
                     and (length(trim(entityName))<=length(words[w])+10) then
                  begin

                    form1.Memo2.Lines.Add('【外交】'+entityName);
                  end;
                  entityName:='';
                  break;
              end;
        end;

    end; //外交思想
    {$endregion}



 end;//for w end


end;

procedure TForm1.Button1Click(Sender: TObject);
begin
   GetEntities(Memo1.Text);
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
{if Not isPersonFirstName('浓') then
  showmessage('不是姓名 ');
   }

  CheckCiXing('感悟');
end;

end.
