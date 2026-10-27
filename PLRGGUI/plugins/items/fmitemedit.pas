unit fmItemEdit;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ComCtrls, Buttons,
  RGCtrl, rgpBase;

type

  { TFormItemEdit }

  TFormItemEdit = class(TForm)
    bbSave: TBitBtn;
    bbSaveAs: TBitBtn;
    cbAdvanced: TCheckBox;
    cbUTypeGroup: TComboBox;
    cbUnitType: TComboBox;
    edName: TEdit;
    edTitle: TEdit;
    edGUID: TEdit;
    lblName: TLabel;
    lblTitle: TLabel;
    lblGUID: TLabel;
    PageControl: TPageControl;
    pnlCommon : TTabSheet;
    pnlStats  : TTabSheet;
    pnlView   : TTabSheet;
    pnlSound  : TTabSheet;
    pnlAffixes: TTabSheet;
    sbGUID: TSpeedButton;
  private

  public

  end;

var
  FormItemEdit: TFormItemEdit;

function EditItem(var actrl:TRGController; idx:integer):integer;


implementation

{$R *.lfm}


function EditItem(var actrl:TRGController; idx:integer):integer;
begin
  result:=-1;

  with TFormItemEdit.Create(Application.MainForm) do
  begin
    try
      if ShowModal=mrOk then
        result:=idx
    finally
      Free;
    end;
  end;
end;

initialization
  RegisterPlugin('&Item edit',@EditItem,rgptEdit);

end.
