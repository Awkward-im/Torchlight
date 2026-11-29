{}
{$DEFINE UseBass}
{.$DEFINE UseTAudio}
{$IFDEF UseTAudio}
  {$UNDEF UseBass}
{$ENDIF}

{TODO: replace sound playing engine. maybe as alternative for bass}
{TODO: sound file info}
{TODO: replace Start and Stop buttons by one (move caption/hint text to resourcestrings}
{TODO: in ideal, position trackbar}
(*
    BASS_ChannelSetSync:function(handle: DWORD; type_: DWORD; param: QWORD; proc: SYNCPROC; user: Pointer): HSYNC; {$IFDEF MSWINDOWS}stdcall{$ELSE}cdecl{$ENDIF};
  SYNCPROC = procedure(handle: HSYNC; channel, data: DWORD; user: Pointer); {$IFDEF MSWINDOWS}stdcall{$ELSE}cdecl{$ENDIF};
  {
    Sync callback function.
    handle : The sync that has occured
    channel: Channel that the sync occured in
    data   : Additional data associated with the sync's occurance
    user   : The 'user' parameter given when calling BASS_ChannelSetSync
  }

трекбар саунда, отображение: длительность, позиция
    BASS_StreamGetFilePosition:function(handle: HSTREAM; mode: DWORD): QWORD; {$IFDEF MSWINDOWS}stdcall{$ELSE}cdecl{$ENDIF};
  // BASS_StreamGetFilePosition modes
  BASS_FILEPOS_CURRENT    = 0;
  BASS_FILEPOS_DECODE     = BASS_FILEPOS_CURRENT;
  BASS_FILEPOS_DOWNLOAD   = 1;
  BASS_FILEPOS_END        = 2;
  BASS_FILEPOS_START      = 3;
  BASS_FILEPOS_CONNECTED  = 4;
  BASS_FILEPOS_BUFFER     = 5;
  BASS_FILEPOS_SOCKET     = 6;
  BASS_FILEPOS_ASYNCBUF   = 7;
  BASS_FILEPOS_SIZE       = 8;
  BASS_FILEPOS_BUFFERING  = 9;
  BASS_FILEPOS_AVAILABLE  = 10;
  BASS_FILEPOS_ASYNCSIZE  = 12;

    BASS_ChannelGetLength:function(handle, mode: DWORD): QWORD; {$IFDEF MSWINDOWS}stdcall{$ELSE}cdecl{$ENDIF};
    BASS_ChannelSetPosition:function(handle: DWORD; pos: QWORD; mode: DWORD): BOOL; {$IFDEF MSWINDOWS}stdcall{$ELSE}cdecl{$ENDIF};
    BASS_ChannelGetPosition:function(handle, mode: DWORD): QWORD; {$IFDEF MSWINDOWS}stdcall{$ELSE}cdecl{$ENDIF};

  // BASS_ChannelGetLength/GetPosition/SetPosition modes
  BASS_POS_BYTE           = 0; // byte position
  BASS_POS_MUSIC_ORDER    = 1; // order.row position, MAKELONG(order,row)
  BASS_POS_OGG            = 3; // OGG bitstream number
  BASS_POS_RAW            = 6; // monotonic byte position
  BASS_POS_END            = $10; // trimmed end position
  BASS_POS_LOOP           = $11; // loop start positiom
  BASS_POS_FLUSH          = $1000000; // flag: flush decoder/FX buffers
  BASS_POS_RESET          = $2000000; // flag: reset user file buffers
  BASS_POS_RELATIVE       = $4000000; // flag: seek relative to the current position
  BASS_POS_INEXACT        = $8000000; // flag: allow seeking to inexact position
  BASS_POS_DECODE         = $10000000; // flag: get the decoding (not playing) position
  BASS_POS_DECODETO       = $20000000; // flag: decode to the position instead of seeking
  BASS_POS_SCAN           = $40000000; // flag: scan to the position
*)
unit rgvSound;

interface

uses
  Forms,
  RGCtrl;


function PreviewSound(var actrl:TRGController; aidx:integer):TForm;


implementation

{$IFDEF Windows}
  {$IFDEF UseBass}
    {$IFDEF CPU32}
      {$R bass32.rc}
    {$ELSE}
      {$R bass64.rc}
    {$ENDIF}
  {$ENDIF}
{$ENDIF}

uses
  Classes,
  Controls,
  Buttons,
{$IFDEF UseBass}
  fpc.Dynamic_Bass,
{$ENDIF}
{$IFDEF UseTAudio}
  xAudio,
  xmp3,
  xwav,
  xogg,
{$ENDIF}
  rgglobal,
  DMViewer;


resourcestring
  rsPlay     = 'Play';
  rsStop     = 'Stop';
  rsHintPlay = 'Play file';
  rsHintStop = 'Stop playing';

type
  TSoundForm = class(TBaseViewer)
    bbPlay:TBitBtn;
    bbStop:TBitBtn;
    procedure bbPlayClick(Sender: TObject);
    procedure bbStopClick(Sender: TObject);
  private
{$IFDEF UseTAudio}
    xel:TXelAudio;
{$ENDIF}
{$IFDEF UseBass}
    FChannel:THandle;
{$ENDIF}
    FBuffer :PByte;
    FSize   :integer;
  public
    destructor Destroy; override;
  end;

procedure PrepareSound;
{$IFDEF Windows}
  {$IFDEF UseBass}
var
  res:TResourceStream;
  {$ENDIF}
{$ENDIF}
{
  f:File Of Byte;
  res:TFPResourceHandle;
  lHandle:THANDLE;
  lptr:PByte;
  lsize:integer;
}
begin
{$IFDEF UseBass}
{$IFDEF Windows}
  if not Load_BASSDLL(bassdll) then
  begin
    res:=TResourceStream.Create(hInstance,'BASS','RT_RCDATA');
    try
      res.SaveToFile(bassdll);
    finally
      res.Free;
    end;
(*
    res:=FindResource(hInstance, 'BASS', 'TEXT');
    if res<>0 then
    begin
      lHandle:=LoadResource(hInstance,Res);
      if lHandle<>0 then
      begin
        lptr :=LockResource(lHandle);
        lsize:=SizeOfResource(hInstance,res);

        {$I-}
        AssignFile(f,'bass.dll');
        Rewrite(f);
        if IOResult=0 then
        begin
          BlockWrite(f,lptr^,lsize);
          CloseFile(f);
        end;

        UnlockResource(lHandle);
        FreeResource(lHandle);
      end;
    end;
*)
  end;
{$ENDIF Windows}
  if Load_BASSDLL(bassdll) then
  begin
    {$IFDEF MSWINDOWS}
    BASS_Init(-1, 44100, 0, hInstance, nil);
    {$ELSE}
    BASS_Init(-1, 44100, 0, nil, nil);
    {$ENDIF}
  end;
{$ENDIF UseBass}
end;

{$IFDEF UseBass}
procedure EndOfSoundPlay(handle: HSYNC; channel, data: DWORD; user: Pointer); {$IFDEF MSWINDOWS}stdcall{$ELSE}cdecl{$ENDIF};
begin
  with TSoundForm(user) do
  begin
    FChannel:=0;
    bbPlay.Visible:=true;
    bbStop.Visible:=false;
  end;
end;
{$ENDIF}

destructor TSoundForm.Destroy;
begin
{$IFDEF UseTAudio}
  xel.Free;
{$ENDIF}
{$IFDEF UseBass}
  if FChannel<>0 then bbStopClick(self);
{$ENDIF}
  FreeMem(FBuffer);
  inherited;
end;

procedure TSoundForm.bbPlayClick(Sender: TObject);
{$IFDEF UseTAudio}
var
  lst:TMemoryStream;
  ls:String;
{$ENDIF}
begin
{$IFDEF UseTAudio}
  lst:=TMemoryStream.Create;
  try
    lst.Write(FBuffer^,FSize);
//    lst.WriteData(FBuffer^,FSize);
    lst.Position:=0;

    ls:=ExtractExt(FastWideToStr(ctrl^.Files[idx]^.Name));
    Delete(ls,1,1);
    if xel.LoadFromStream(lst,ls) then
      xel.Play;
  finally
    lst.Free;
  end;

{$ENDIF}
{$IFDEF UseBass}
  bbPlay.Visible:=false;
  bbStop.Visible:=true;
  FChannel:=BASS_StreamCreateFile(true,FBuffer,0,FSize,BASS_STREAM_AUTOFREE);

  BASS_ChannelSetSync(FChannel,BASS_SYNC_END or BASS_SYNC_ONETIME,0,@EndOfSoundPlay,Self);

  BASS_ChannelPlay(FChannel, false);
{$ENDIF}
end;

procedure TSoundForm.bbStopClick(Sender: TObject);
begin
{$IFDEF UseTAudio}
  xel.Stop;
{$ENDIF}
{$IFDEF UseBass}
  BASS_ChannelStop(FChannel);
  FChannel:=0;
{$ENDIF}
  bbPlay.Visible:=true;
  bbStop.Visible:=false;
end;

function PreviewSound(var actrl:TRGController; aidx:integer):TForm;
var
  lbuf:PByte;
  lsize:integer;
begin
  result:=nil;
{$IFDEF UseBass}
  if BASS_Handle=0 then PrepareSound;
  if BASS_Handle=0 then exit;
{$ENDIF}
  lbuf:=nil;
  lsize:=actrl.GetBinary(aidx,lbuf);
  if lsize=0 then exit;

  result:=TSoundForm.Create(actrl,aidx);
  with TSoundForm(result) do
  begin
    FBuffer:=lbuf;
    FSize:=lsize;
{$IFDEF UseTAudio}
    xel:=TXelAudio.Create;
{$ENDIF}

    bbPlay:=TBitBtn.Create(result);
    with bbPlay do
    begin
  //    SetBounds(8, 8, 72, 26);
      Left       := 8;
      Height     := 26;
      Top        := (pnlInfo.ClientHeight-Height) div 2;
      Top        := 4;
      Width      := 72;
      Caption    := rsPlay;
      Hint       := rsHintPlay;
      Images     := Viewer.ilViewer;
      ImageIndex := iiPlay;
//      Enabled    := BASS_Handle<>0; // always true coz check before
      OnClick    := @bbPlayClick;
      Parent     := pnlInfo;
      Visible    := True;
    end;

    bbStop:=TBitBtn.Create(result);
    with bbStop do
    begin
  //    SetBounds(8, 8, 72, 26);
      Left       := 8;
      Height     := 26;
      Top        := (pnlInfo.ClientHeight-Height) div 2;
      Top        := 4;
      Width      := 72;
      Caption    := rsStop;
      Hint       := rsHintStop;
      Images     := Viewer.ilViewer;
      ImageIndex := iiStop;
//      Enabled    := BASS_Handle<>0; // always true coz check before
      OnClick    := @bbStopClick;
      Visible    := False;
      Parent     := pnlInfo;
    end;
  end;
end;

{$IFDEF UseBass}
finalization
  Unload_BASSDLL;
{$ENDIF}

end.
