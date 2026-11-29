{ Copyright (C) 2003 Mattias Gaertner

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit LCLImgReg;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes, FPImage, IntfGraphics, Graphics,
  FPReadDDS ,
  FPReadTGA , FPWriteTGA,
  FPReadWEBP, FPWriteWEBP,
  ClipBrd;

const
  DefaultTGAMimeType  = 'image/tga';
  DefaultWebPMimeType = 'image/webp';
  DefaultDDSMimeType  = 'image/dds';

  SDDSFormatName = 'DirectDraw Surface';

type
  { TDDSImage }

  TDDSImage = class(TFPImageBitmap)
  protected
    class function GetReaderClass: TFPCustomImageReaderClass; override;
    class function GetWriterClass: TFPCustomImageWriterClass; override;
    class function GetSharedImageClass: TSharedRasterImageClass; override;
  public
    class function GetFileExtensions: string; override;
  end;

  TSharedTGAImage = class(TSharedCustomBitmap)
  end;

  { TTGAImage }

  TTGAImage = class(TFPImageBitmap)
  protected
    class function GetReaderClass: TFPCustomImageReaderClass; override;
    class function GetWriterClass: TFPCustomImageWriterClass; override;
    class function GetSharedImageClass: TSharedRasterImageClass; override;
  public
    class function GetFileExtensions: string; override;
  end;

  TSharedDDSImage = class(TSharedCustomBitmap)
  end;

  { TWebImage }

  TWEBPImage = class(TFPImageBitmap)
  protected
    class function GetReaderClass: TFPCustomImageReaderClass; override;
    class function GetWriterClass: TFPCustomImageWriterClass; override;
    class function GetSharedImageClass: TSharedRasterImageClass; override;
  public
    class function GetFileExtensions: string; override;
  end;

  TSharedWebPImage = class(TSharedCustomBitmap)
  end;


procedure Register;
procedure UnRegister;


implementation

{ TDDSImage }

class function TDDSImage.GetReaderClass: TFPCustomImageReaderClass;
begin
  Result:=TFPReaderDDS;
end;

class function TDDSImage.GetWriterClass: TFPCustomImageWriterClass;
begin
  Result:=nil;
end;

class function TDDSImage.GetSharedImageClass: TSharedRasterImageClass;
begin
  Result:=TSharedDDSImage;
end;

class function TDDSImage.GetFileExtensions: string;
begin
  Result:='dds';
end;

{ TTGAImage }

class function TTGAImage.GetReaderClass: TFPCustomImageReaderClass;
begin
  Result:=TFPReaderTarga;
end;

class function TTGAImage.GetWriterClass: TFPCustomImageWriterClass;
begin
  Result:=TFPWriterTarga;
end;

class function TTGAImage.GetSharedImageClass: TSharedRasterImageClass;
begin
  Result:=TSharedTGAImage;
end;

class function TTGAImage.GetFileExtensions: string;
begin
  Result:='tga';
end;

{ TWebPImage }

class function TWEBPImage.GetReaderClass: TFPCustomImageReaderClass;
begin
  Result:=TFPReaderWebP;
end;

class function TWEBPImage.GetWriterClass: TFPCustomImageWriterClass;
begin
  Result:=TFPWriterWebP;
end;

class function TWEBPImage.GetSharedImageClass: TSharedRasterImageClass;
begin
  Result:=TSharedWEBPImage;
end;

class function TWEBPImage.GetFileExtensions: string;
begin
  Result:='webp';
end;


procedure Register;
begin
  TPicture.RegisterFileFormat('dds', 'DirectDraw Surface', TDDSImage);
  TPicture.RegisterClipboardFormat(RegisterClipboardFormat(DefaultDDSMimeType),TDDSImage);

  TPicture.RegisterFileFormat('tga', 'TGA Image File', TTGAImage);
  TPicture.RegisterClipboardFormat(RegisterClipboardFormat(DefaultTGAMimeType),TTGAImage);

  TPicture.RegisterFileFormat('webp', 'WebP Format', TWEBPImage);
  TPicture.RegisterClipboardFormat(RegisterClipboardFormat(DefaultWEBPMimeType),TWEBPImage);
end;

procedure UnRegister;
begin
  TPicture.UnregisterGraphicClass(TDDSImage);
  TPicture.UnregisterGraphicClass(TTGAImage);
  TPicture.UnregisterGraphicClass(TWEBPImage);
end;

end.

