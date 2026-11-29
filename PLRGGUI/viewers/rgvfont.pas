{NOTE: Bold and Italic requires another font file but same family. So. it not visible (but presents)}
{TODO: add (show) locales}
{TODO: change color}
unit rgvFont;

interface

uses
  Forms,
  RGCtrl;


function PreviewFont(var actrl:TRGController; aidx:integer):TForm;


implementation

uses
  Classes,
  SysUtils,

  Controls,
  StdCtrls,
  Graphics,
  Buttons,
  ExtCtrls,
  Spin,

  fpimage,
  IntfGraphics, GraphType, 
{
  lazfreetype,
  TTTypes,
  dialogs,
}
  EasyLazFreeType,
//  lazfreetypefontcollection,
  LazFreeTypeIntfDrawer,

  RGGlobal,
  DMViewer;
  

const
  defText     = 'The quick brown fox jumps over the lazy dog';
  defFontSize = 24;

type
  TFontForm = class(TBaseViewer)
    edText:TEdit;
    seSize:TSpinEdit;
    imgPreview:TImage;
    cbBold:TCheckBox;
    cbItalic:TCheckBox;

    procedure edTextChange(Sender:TObject);
    procedure seSizeChange(Sender:TObject);
    procedure StyleClick  (Sender:TObject);
    procedure FormShow(Sender: TObject);

  private
    FStream:TMemoryStream;
    lazimg: TLazIntfImage;
    drawer: TIntfFreeTypeDrawer;
    ftFont: TFreeTypeFont;

    function  LoadFont(abuf:system.pbyte; asize:integer):TFreeTypeFont;
    procedure DrawFont;
  public
    destructor Destroy; override;
  end;


destructor TFontForm.Destroy;
begin
  FStream.Free;

  ftFont.Free;
  drawer.Free;
  lazimg.Free;

  inherited;
end;

procedure TFontForm.StyleClick(Sender:TObject);
var
  ls:String;
begin
  if cbBold  .Checked then ls:='Bold ' else ls:='';
  if cbItalic.Checked then ls:=ls+'Italic ';
  if ls<>'' then SetLength(ls,High(ls));

  ftFont.StyleAsString:=ls;
  DrawFont;
end;

procedure TFontForm.edTextChange(Sender:TObject);
begin
  DrawFont;
end;

procedure TFontForm.seSizeChange(Sender:TObject);
begin
  ftFont.SizeInPoints:=seSize.Value;
  DrawFont;
end;

procedure TFontForm.FormShow(Sender: TObject);
begin
  seSizeChange(Sender);
end;

procedure TFontForm.DrawFont;
var
//  bmp: TBitmap;
  tx,ty: integer;

begin
  if lazimg = nil then exit;

  tx := imgPreview.ClientWidth;
  ty := imgPreview.ClientHeight;
  if (lazimg.Width  <> tx) or
     (lazimg.Height <> ty) then
    lazimg.SetSize(tx,ty);

  drawer.FillPixels(TColorToFPColor(clWhite));

  if ftFont<>nil then
  begin

    ftFont.Hinted := true;
    ftFont.ClearType := false; //not CheckBox_Rot.Checked; // ClearType and rotation is not working yet
    ftFont.Quality := grqHighQuality;
    ftFont.SmallLinePadding := false;
    ftFont.Orientation := 0;
    drawer.DrawTextRect(edText.Text, ftFont, 8,8, tx-16,ty-16, colBlack, [ftaCenter,ftaVerticalCenter])
//    drawer.DrawText(edText.Text, ftFont, 8, 8, colBlack, [ftaCenter,ftaVerticalCenter])
  end;
{
  bmp := TBitmap.Create;
  bmp.LoadFromIntfImage(lazimg);
  imgPreview.Canvas.StretchDraw(rect(0,0,lazimg.width*zoom,lazimg.height*zoom),bmp);
  bmp.Free;
}
  imgPreview.Picture.Bitmap.LoadFromIntfImage(lazimg);
end;

function TFontForm.LoadFont(abuf:system.pbyte; asize:integer):TFreeTypeFont;
{
var
  lf:TT_Face;
  ls:String;
  err,i,platform, encoding,language,nameid:integer;
}
begin
  result:=nil;
  FStream:=TMemoryStream.Create;

  FStream.Write(abuf^,asize);
{
  FStream.Position:=0;
  err:=TT_Init_FreeType;
  err:=TT_Open_Face(FStream,false,lf);
  i:=TT_Get_Name_Count(lf);
  ls:=TT_Get_Name_String(lf,0);
  ShowMessage(IntToStr(i)+' names. first is '+ls);

  err:=TT_Get_Name_ID(lf,0,
     platform,
     encoding,
     language,
     nameid);
  ShowMessage('platform '+IntToStr(platform)+' encoding '+IntToStr(encoding)+
      ' language '+IntToStr(language)+' id '+INtToStr(nameid));
  err:=TT_Close_Face(lf);
  TT_Done_FreeType;
}

  FStream.Position:=0;
//  FontCollection.AddStream(FStream,false);
  result:=TFreeTypeFont.Create;
//  result.Name:=FontCollection.FontFile[''].Family.FamilyName;
  result.AccessFromStream(FStream,false);
end;

function PreviewFont(var actrl:TRGController; aidx:integer):TForm;
var
  fi:TCustomFamilyCollectionItem;
  lbuf:system.pbyte;
  lsize:integer;
begin
  lbuf:=nil;
  lsize:=actrl.GetBinary(aidx,lbuf);
  if lsize=0 then exit(nil);

  result:=TFontForm.Create(actrl,aidx);
  with TFontForm(result) do
  begin
    edText:=TEdit.Create(result);
    with edText do
    begin
      Left       :=4;
      Top        :=(pnlInfo.ClientHeight-edText.Height) div 2;
      Width      :=256;
      Text       :=defText;
      OnChange   :=@edTextChange;
      Parent     :=pnlInfo;
    end;

    seSize:=TSpinEdit.Create(result);
    with seSize do
    begin
      Left       :=edText.Left+edText.Width+16;
      Top        :=(pnlInfo.ClientHeight-seSize.Height) div 2;
      Value      :=defFontSize;
      OnChange   :=@seSizeChange;
      Parent     :=pnlInfo;
    end;

    cbBold:=TCheckBox.Create(result);
    with cbBold do
    begin
      Left       :=seSize.Left+seSize.Width+16;
      Top        :=(pnlInfo.ClientHeight-cbBold.Height) div 2;
      Autosize   :=True;
      Caption    :='Bold';
      OnClick    :=@StyleClick;
      Visible    :=false;
      Parent     :=pnlInfo;
    end;

    cbItalic:=TCheckBox.Create(result);
    with cbItalic do
    begin
      Left       :=cbBold.Left+cbBold.Width+16;
      Top        :=(pnlInfo.ClientHeight-cbItalic.Height) div 2;
      Autosize   :=True;
      Caption    :='Italic';
      OnClick    :=@StyleClick;
      Visible    :=false;
      Parent     :=pnlInfo;
    end;


    imgPreview:=TImage.Create(result);
    imgPreview.Center      :=True;
    imgPreview.Proportional:=True;
    imgPreview.Align       :=alClient;
    imgPreview.Parent      :=TFontForm(result);


    lazimg := nil;
    drawer := nil;
    ftFont := nil;

    try
      ftFont := LoadFont(lbuf,lsize);
      if ftFont<>nil then
      begin
//        ftFont.Name:=ExtractNameOnly(actrl.Files[aidx]^.Name);
        lazimg := TLazIntfImage.Create(0,0, [riqfRGB]);
        drawer := TIntfFreeTypeDrawer.Create(lazimg);
      end;
    except
      on E: Exception do
      begin
        FreeAndNil(drawer);
        FreeAndNil(lazimg);
        FreeAndNil(ftFont);
        RGLog.Add(E.Message);
      end;
    end;
    if ftFont.Collection<>nil then
    begin
      fi:=ftFont.Collection.Family[ftFont.Family];
      cbBold  .Visible:=fi.HasStyle('Bold');
      cbItalic.Visible:=fi.HasStyle('Italic');
    end;

    FreeMem(lbuf);

    OnShow  :=@FormShow;
    OnResize:=@seSizeChange;
  end;
end;

end.
