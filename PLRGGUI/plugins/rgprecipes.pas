unit RGPRecipes;

interface

uses
  RGCtrl,
  rgpBase;


function EditRecipes(var actrl:TRGController; idx:integer):integer;


implementation

uses
  RGGlobal;


function EditRecipes(var actrl:TRGController; idx:integer):integer;
begin
  result:=-1;
  if idx>=0 then
  begin
    if CompareWide(actrl.PathOfFile(idx),'MEDIA/RECIPES/',14)=0 then
    begin
{
      with TFormRecipesEdit.Create(Application.MainForm) do
      begin
        try
          if ShowModal=mrOk then
            result:=idx
        finally
          Free;
        end;
      end;
}
    end;
  end;
end;

initialization
  RegisterPlugin('&Recipes',@EditRecipes,rgptEdit);

end.
