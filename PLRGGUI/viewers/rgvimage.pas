{$DEFINE UseFCL}
unit rgvImage;

interface

uses
  Forms,
  RGCtrl;


function PreviewImage(var actrl:TRGController; aidx:integer):TForm;


implementation

uses
  Classes,
  SysUtils,

  Controls,
  Graphics,
  Buttons,
  ExtCtrls,

  fpimage,
  fpwritebmp,
//  berodds,
  xeldds,

{$IFDEF UseFCL}
  lclimgreg,
{$ELSE UseFCL}
  Imaging,
  ImagingTypes,
  ImagingComponents,
  ImagingDds,
  ImagingNetworkGraphics,
  ImagingTarga,
  ImagingJpeg,
  ImagingWebP,
{$ENDIF UseFCL}

  RGGlobal,
  DMViewer;
  

resourcestring
  rsHintScale  = 'Stretch image';
  rsHintDarkBg = 'Draw dark background';

type
  TImageForm = class(TBaseViewer)
    sbScale :TSpeedButton;
    sbDarkBG:TSpeedButton;
    imgPreview:TImage;
    procedure ScaleClick (Sender:TObject);
    procedure DarkBGClick(Sender:TObject);
    procedure DrawDarkBg (ASender: TObject; ACanvas: TCanvas; ARect: TRect);
  end;

procedure TImageForm.DrawDarkBg(ASender: TObject; ACanvas: TCanvas; ARect: TRect);
begin
  ACanvas.Brush.Color := clGray;
  ACanvas.FillRect(ARect);
end;

procedure TImageForm.ScaleClick(Sender:TObject);
begin
  imgPreview.Stretch:=sbScale.Down;
  imgPreview.Repaint;
end;

procedure TImageForm.DarkBGClick(Sender:TObject);
begin
  if sbDarkBg.Down then
    imgPreview.OnPaintBackground:=@DrawDarkBg
  else
    imgPreview.OnPaintBackground:=nil;

  imgPreview.Repaint;
end;

function RGVDDSLoad(abuf:PByte; asize:integer; aimg:TImage):boolean;
var
  limg:TFPMemoryImage;
  lstr:TMemoryStream;
  lwriter: TFPWriterBMP;
  lfpc:TFPColor;
  ldata:PByte;
  lidx,y,x,lheight,lwidth:integer;

  lll,lldata:TBytes;
begin
  result:=false;

  setlength(lldata,asize);
  move(abuf^,lldata[0],asize);
  lll:=DecodeDds(lldata, lWidth, lHeight);
  ldata:=@lll[0];
  setlength(lldata,0);
  
  if ldata<>nil then

//! BeRoDDS code
//  if LoadDDSImage(abuf,asize,ldata,lwidth,lheight) then
  begin
    limg:=TFPMemoryImage.Create(lwidth,lheight);
    lidx:=0;
    for y:=0 to lheight-1 do
    begin
      for x:=0 to lwidth-1 do
      begin
        lfpc.Red  :=ldata[lidx+0] shl 8;
        lfpc.Green:=ldata[lidx+1] shl 8;
        lfpc.Blue :=ldata[lidx+2] shl 8;
        lfpc.Alpha:=ldata[lidx+3] shl 8;
        limg.Colors[x,y]:=lfpc;
        inc(lidx,4);
      end;
    end;
//    FreeMem(ldata);
    SetLength(lll,0);

    lstr:=TMemoryStream.Create();
    try
      lwriter := TFPWriterBMP.Create;
      try
        limg.SaveToStream(lstr, lwriter);
        // or: lwriter.ImageWrite(lstr, limg);
      finally
        lwriter.Free;
      end;
      lstr.Position := 0;
      aimg.Picture.LoadFromStream(lstr);
      result:=true;
    finally
      lstr.Free;
    end;

    limg.Free;
  end;
end;

function PreviewImage(var actrl:TRGController; aidx:integer):TForm;
var
  lst :TMemoryStream;
{$IFNDEF UseFCL}
  limg:TImageData;
{$ENDIF}
  lbuf:PByte;
  ls:AnsiString;
  lsize:integer;
  ldone:boolean;
begin
  lbuf:=nil;
  lsize:=actrl.GetBinary(aidx,lbuf);
  if lsize=0 then exit(nil);

  result:=TImageForm.Create(actrl,aidx);
  with TImageForm(result) do
  begin
    sbScale:=TSpeedButton.Create(result);
    with sbScale do
    begin
      Left       :=4;
      Top        :=4;
      AllowAllUp :=True;
      GroupIndex :=1;
      ShowCaption:=False;
      ShowHint   :=true;
      Hint       :=rsHintScale;
      Images     :=Viewer.ilViewer;
      ImageIndex :=iiStretch;
      OnClick    :=@ScaleClick;
      Parent     :=pnlInfo;
    end;

    sbDarkBG:=TSpeedButton.Create(result);
    with sbDarkBG do
    begin
      Left       :=sbScale.Left+sbScale.Width+4;
      Top        :=4;
      AllowAllUp :=True;
      GroupIndex :=2;
      ShowCaption:=False;
      ShowHint   :=true;
      Hint       :=rsHintDarkBg;
      Images     :=Viewer.ilViewer;
      ImageIndex :=iiDarkBg;
      OnClick    :=@DarkBGClick;
      Parent     :=pnlInfo;
    end;

    imgPreview:=TImage.Create(result);
    imgPreview.Center      :=True;
    imgPreview.Proportional:=True;
    imgPreview.Align       :=alClient;
    imgPreview.Parent      :=TImageForm(result);

    ls:=ExtractExt(FastWideToStr(actrl.Files[aidx]^.Name));

    if ((PByte(lbuf)[0]=ORD('D')) and
        (PByte(lbuf)[1]=ORD('D')) and
        (PByte(lbuf)[2]=ORD('S'))) and
       (ls<>'.DDS') then ls:='.DDS';

    ldone:=false;
{$IFNDEF UseFCL}
    InitImage(limg);
    ldone:=LoadImageFromMemory(lbuf,lsize,limg);
    if ldone then
    begin
      try
        ConvertDataToBitmap(limg,imgPreview.Picture.Bitmap);
      except
        on E: Exception do
        begin
          ldone:=false;
          RGLog.Add(E.Message);
        end;
      end;
      FreeImage(limg);
    end;

    if not ldone then
{$ENDIF}
    begin
      lst:=TMemoryStream.Create();
      try
        // PUData cleared in ClearInfo() and/or FormClose;
  //      lstr.SetBuffer(FUData);
        lst.Write(lbuf^,lsize);
        lst.Position:=0;
        try
//          imgPreview.Picture.LoadFromStream(lst);
          imgPreview.Picture.LoadFromStreamWithFileExt(lst, ls);
          ldone:=true;
        except
          on E: Exception do
          begin
            ldone:=false;
            RGLog.Add(E.Message);
          end;
        end;
      finally
        lst.Free;
      end;
    end;

    if (not ldone) and (ls='.DDS') then 
      RGVDDSLoad(lbuf,lsize,imgPreview);

    FreeMem(lbuf);
    imgPreview.Hint:='Size: '+
        IntToStr(imgPreview.Picture.Width)+' x '+
        IntToStr(imgPreview.Picture.Height);
  end;
end;

{$IFDEF UseFCL}
initialization
 lclimgreg.Register;

finalization
 lclimgreg.UnRegister;
{$ENDIF}

end.
