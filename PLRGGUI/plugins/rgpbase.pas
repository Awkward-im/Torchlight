{
  This is common unit for plugins
}
{TODO: maybe?? adopt editor open to Viewers}
{TODO: change Create/close editor to class methods}
{TODO: register with imageindex for iconlist (can use separate bitmap)}
{TODO: make imagelist for menus/buttons}
unit rgpBase;

interface

uses
  Menus,
  RGCtrl;


type
  TPluginProc = function(var actrl:TRGController; aidx:integer):integer;

const
  rgptEdit = 0;
  rgptTool = 1;

procedure RegisterPlugin(const atitle:AnsiString; aproc:TPluginProc; atype:integer=rgptEdit);
{
var
  CurCtrl:PRGController=nil;
  CurIdx:integer=-1;
}
type
  TPluginListElement = record
    proc :TPluginProc;
    title:AnsiString;
    menu :integer;
  end;
const
  plcount:integer=0;
  pluginlist:array of TPluginListElement=nil;



//!! change to base class

function CreateEditor(var actrl:TRGController; aidx:integer):integer;
procedure CloseEditor(aid:integer);

var
  miEditors:TMenuItem;


implementation

uses
  Classes,
  Forms,
  rgglobal;

const
  listbase = 32;
  listincr = 16;

procedure RegisterPlugin(const atitle:AnsiString; aproc:TPluginProc; atype:integer=rgptEdit);
begin
  if pluginlist=nil then
    SetLength(pluginlist,listbase)
  else if plcount=Length(pluginlist) then
    SetLength(pluginlist,plcount+listincr);

  with pluginlist[plcount] do
  begin
    proc :=aproc;
    title:=atitle;
    menu :=atype;
  end;
  inc(plcount);
end;


type
  TEdListElement = record
    ctrl:PRGController;
    idx :integer;
    id  :integer;
  end;
const
  EdCount:integer=0;
  EdList:array of TEdListElement = nil;


function CreateEditor(var actrl:TRGController; aidx:integer):integer;
var
  mi:TMenuItem;
  i:integer;
begin
  result:=-1;
  for i:=0 to EdCount-1 do
  begin
    with EdList[i] do
    begin
      if (ctrl=@actrl) and (idx=aidx) then exit;

    end;
    if EdList=nil then
      SetLength(EdList,listbase)
    else if EdCount=Length(EdList) then
      SetLength(EdList,EdCount+listincr);
    With EdList[EdCount] do
    begin
      ctrl:=PRGController(@actrl);
      idx :=aidx;
    end;
    inc(EdCount);

    if miEditors=nil then
    begin
      miEditors:=TMenuItem.Create(Application.MainForm.Menu);
      miEditors.Caption:='E&ditors';
      Application.MainForm.Menu.Items.Add(miEditors);
    end;
    if miEditors.Parent<>nil then
    begin
      mi:=TMenuItem.Create(miEditors);
//      mi.Tag    :=UIntPtr(Self);
//      mi.OnClick:=TNotifyEvent(MakeMethod(nil,@OnMenuItemClick));

      mi.Caption:=actrl.PAK.Name+': '+
  //!!       WideToStr(actrl.PathOfFile(aidx))+
         WideToStr(actrl.Files[aidx]^.Name);

      miEditors.Add(mi);
    end;
    
  end;
end;

procedure CloseEditor(aid:integer);
var
  i:integer;
begin
  for i:=0 to EdCount-1 do
  begin
    if EdList[i].id=aid then
    begin
      //??
      dec(EdCount);
      Delete(EdList,i,1);
      exit;
    end;
  end;
end;

procedure ClosrAllEditors;
begin
  //??
  EdCount:=0;
  SetLength(EdList,0);
end;

{ move initialization to declaration to ability of register in plugin initialization section
initialization
  pluginlist:=nil;
  plcount:=0;
}
finalization
  SetLength(pluginlist,0);
end.
