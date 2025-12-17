// GdiPlus support classes. (c) FiveTech Software 2011-2013

#include "FiveWin.ch"

#ifdef __XHARBOUR__
   #xtranslate hb_NumToHex( [<n,...>] )        => NumToHex( <n> )
#endif

#DEFINE GDI_PEN_ROUND   1

#ifndef CBM_INIT
   #define CBM_INIT       4
#endif
#ifndef DIB_RGB_COLORS
   #define DIB_RGB_COLORS 0
   #endif

/*
*-- Encoder CLSIDs
#define CLSID_BMP            "{557CF400-1A04-11D3-9A73-0000F81EF32E}"
#define CLSID_JPEG            "{557CF401-1A04-11D3-9A73-0000F81EF32E}"
#define CLSID_GIF            "{557CF402-1A04-11D3-9A73-0000F81EF32E}"
#define CLSID_TIFF            "{557CF405-1A04-11D3-9A73-0000F81EF32E}"
#define CLSID_PNG            "{557CF406-1A04-11D3-9A73-0000F81EF32E}"

*-- Encoder parameter sets
#define GUID_Compress         "{e09d739d-ccd4-44ee-8eba-3fbf8be4fc58}"
#define GUID_ColorDepth         "{66087055-ad66-4c7c-9a18-38a2310b8337}"
#define GUID_Quality         "{1d5be4b5-fa4a-452d-9cdd-5db35105e7eb}"
#define GUID_Transform         "{8d0eb2d1-a58e-4ea8-aa14-108074b7b6f9}"
#define GUID_SaveFlag         "{292266fc-ac40-47bf-8cfc-a85b89a655de}"

*-- Predefined multi-frame dimension IDs
#define GUID_Time            "{6aedbd6d-3fb5-418a-83a6-7f45229dc872}"
#define GUID_Page            "{7462dc86-6180-4c7e-8e3f-ee7333a7a483}"

*-- Image file format identifiers
#define GUID_FormatUndefined   "{b96b3ca9-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatMemoryBMP   "{b96b3caa-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatBMP         "{b96b3cab-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatEMF         "{b96b3cac-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatWMF         "{b96b3cad-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatJPEG         "{b96b3cae-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatPNG         "{b96b3caf-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatGIF         "{b96b3cb0-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatTIFF         "{b96b3cb1-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatEXIF         "{b96b3cb2-0728-11d3-9d7b-0000f81ef32e}"
#define GUID_FormatIcon         "{b96b3cb5-0728-11d3-9d7b-0000f81ef32e}"

*/

//----------------------------------------------------------------------------//

CLASS Graphics

   DATA   hGraphics

   METHOD New( hDC, lNoHighQuality )
   
   METHOD NewFromWnd( oWnd , lNoHighQuality )

   METHOD SetHighQuality() INLINE GdiPlusHighQuality( ::hGraphics )

   METHOD SetNormalQuality() INLINE GdiPlusNormalQuality( ::hGraphics )

   METHOD DrawLine( oPen, nLeft, nTop, nRight, nBottom ) INLINE ;
          GdiPlusDrawLine( ::hGraphics, If( ! Empty( oPen ), oPen:hPen, NIL ),;
          nLeft, nTop, nRight, nBottom )

   METHOD DrawText( nTop, nLeft, cText, cFont, nFont, oBrush )
   
   METHOD DrawTextLFont( nTop, nLeft, cText, oFont, nH, oBrush, hDC, lB, lIt, lUnd, lStr, nOri, nEsc )

   METHOD DrawRect( oPen, oBrush, nLeft, nTop, nWidth, nHight ) INLINE ;
          GdiPlusDrawRect( ::hGraphics, If( ! Empty( oPen ), oPen:hPen, NIL ),;
          If( ! Empty( oBrush ), oBrush:hBrush, NIL ), nLeft, nTop, nWidth, nHight )

   METHOD DrawEllipse( oPen, oBrush, nLeft, nTop, nWidth, nHight ) INLINE ;
          GdiPlusDrawEllipse( ::hGraphics, If( ! Empty( oPen ), oPen:hPen, NIL ),;
          If( ! Empty( oBrush ), oBrush:hBrush, NIL), nLeft, nTop, nWidth, nHight )

   METHOD DrawArc( oPen, nLeft, nTop, nWidth, nHeight, startAngle, SweepAngle ) INLINE ;
          GdiPlusDrawArc( oPen:hPen, nLeft, nTop, nWidth, nHeight, startAngle, SweepAngle )

   METHOD DrawPath( oPen, oPath ) INLINE GdiPlusDrawPath( ::hGraphics, oPen:hPen, oPath:hPath )

   METHOD FillPath( oBrush, oPath) INLINE GdiPlusFillPath( ::hGraphics, oBrush:hBrush, oPath:hPath )

   METHOD DrawImage( oBmp, nTop, nLeft, nWidth, nHeight )

   METHOD DrawRoundRect(oPen, oBrush, nLeft, nTop, nWidth, nHeight, nRadious )

   METHOD Clear( nTrans, nRed, nGreen, nBlue ) INLINE GdiPlusClearColor( ::hGraphics, nTrans, nRed, nGreen, nBlue )

   METHOD RotateTransform( nAngle )   INLINE GdiPlusGraphRotateTransform( ::hGraphics, nAngle )
   METHOD TraslateTransform( nAngle ) INLINE GdiPlusGraphTraslateTransform( ::hGraphics, nTop, nLeft )
   METHOD ResetTransform()            INLINE GdiPlusGraphResetTransform( ::hGraphics )

   METHOD Destroy()

   DESTRUCTOR Destroy()

ENDCLASS

//----------------------------------------------------------------------------//

METHOD New( hDC, lNoHighQuality ) CLASS Graphics

   ::hGraphics = GdiPlusNewGraphics( hDC )

   SetPageUnit2Pixel( ::hGraphics )

   DEFAULT lNoHighQuality := .F.

   if lNoHighQuality
      ::SetNormalQuality()
   else
      ::SetHighQuality()
   endif

return Self

//----------------------------------------------------------------------------//

METHOD NewWnd( hWnd , lNoHighQuality , lImc ) CLASS Graphics

 DEFAULT lImc := .T.

   ::hGraphics = GdiPlusNewGraphicsWnd( hWnd, lImc )
  
   SetPageUnit2Pixel( ::hGraphics )     
   DEFAULT lNoHighQuality := .F.
   if lNoHighQuality
    	::SetNormalQuality()
   else
     	::SetHighQuality()
   endif
return Self

//----------------------------------------------------------------------------//

METHOD Destroy() CLASS Graphics

   GdiPlusDeleteGraphics( ::hGraphics )

   ::hGraphics = nil

return nil

//----------------------------------------------------------------------------//

METHOD DrawImage( oImage, nTop, nLeft, nWidth, nHeight ) CLASS Graphics

   if Empty( nWidth ) .or. Empty( nHeight )
      GdiPlusDrawImage( ::hGraphics, oImage:hBmp, nLeft, nTop )
   else
      GdiPlusDrawImage( ::hGraphics, oImage:hBmp, nLeft, nTop, nWidth, nHeight )
   endif

Return nil

//----------------------------------------------------------------------------//

METHOD DrawText( nTop, nLeft, cText, uFont, nFont, oBrush, hDC ) CLASS Graphics

   local cFont

   DEFAULT nTop   := 1
   DEFAULT nLeft  := 1
   DEFAULT cText  := "cText"

   if ValType( uFont ) = "C" .or. hb_IsNil( uFont )
      cFont  := uFont
   else
      if ValType( uFont ) = "O"
         cFont  := uFont:cFaceName
         nFont  := uFont:nHeight
      endif
   endif
   DEFAULT nFont  := 12
   DEFAULT cFont  := "Arial"
   nFont  := Abs( nFont )

   if Empty( oBrush )
      oBrush := Brush():NewSolidBrush( 255, 0, 0, 0 )
   endif
   if Empty( hDC )
   GdiPlusDrawText( ::hGraphics, cText, nTop, nLeft, cFont, nFont, oBrush:hBrush )
   else
   GdiPlusDrawTextFont( ::hGraphics, cText, nTop, nLeft, uFont:hFont,, oBrush:hBrush, hDC )
   endif

Return nil

//----------------------------------------------------------------------------//

METHOD DrawTextLFont( nTop, nLeft, cText, oFont, nH, oBrush, hDC, lB, lIt, lUnd, lStr, nOri, nEsc ) CLASS Graphics

   DEFAULT nTop       := 1
   DEFAULT nLeft      := 1
   DEFAULT cText      := "cText"
   DEFAULT oFont      := WndMain():oFont
   DEFAULT nH         := oFont:nHeight
   DEFAULT lB         := oFont:lBold
   DEFAULT lIt        := oFont:lItalic
   DEFAULT lUnd       := oFont:lUnderline
   DEFAULT lStr       := oFont:lStrikeOut
   DEFAULT nEsc       := oFont:nEscapement
   DEFAULT nOri       := oFont:nOrientation

   if Empty( oBrush )
      oBrush := Brush():NewSolidBrush( 255, 0, 0, 0 )
   endif
   GdiPlusDrawTextLf( ::hGraphics, cText, nTop, nLeft, hDC, oFont:hFont, ;
      oBrush:hBrush, nH, lB, lIt, lUnd, lStr, nOri, nEsc )

Return nil

//----------------------------------------------------------------------------//

METHOD DrawRoundRect(oPen,oBrush, nLeft, nTop, nWidth, nHeight, nRadious ) CLASS Graphics
   local oPath:= Path():new()
   DEFAULT nRadious := 8
      oPath:AddRoundRect( nLeft, nTop, nWidth, nHeight, nRadious )
      IF !Empty(oBrush)
         ::FillPath( oBrush,oPath)
      endif
      ::DrawPath( oPen, oPath )
      oPath:Destroy()
Return nil

//------------------------------------------------------------------------------

function GdiRoundRect( hDC, nLeft, nTop, nWidth, nHeight, nRadious, nTranspa, nRed, nGreen, nBlue )

   local oGraphics := Graphics():New( hDC )
   local oPen := Pen():New( nTranspa, nRed, nGreen, nBlue ) // nTransparency, nRed, nGreen, nBlue
      oGraphics:DrawRoundRect(oPen,, nLeft, nTop, nWidth, nHeight, nRadious )
      oPen:Destroy()
      oGraphics:Destroy()

return nil

//------------------------------------------------------------------------------

function GdiPaintImage( hDC, cImage, nTop, nLeft, nWidth, nHeight, lGray )

   local oGraphics := Graphics():New( hDC )
   local  oBmp:= GDIBmp():new( cImage )
   local hBitmap

   DEFAULT lgray := .F.
   IF !Empty(obmp:hbmp )
      IF lGray
         oBmp:ConvertoGray()
      endif
      oGraphics:DrawImage( oBmp, nTop, nleft, nWidth, nHeight )
   endif
   oBmp:End()
   oGraphics:Destroy()

return nil

//------------------------------------------------------------------------------

Function GdiRoundRectRgn( hDC, nLeft, nTop, nWidth, nHeight, nRadious, nTranspa, nRed, nGreen, nBlue )
   local oGraphics := Graphics():New( hDC )
   local oPen := Pen():New( nTranspa, nRed, nGreen, nBlue )
   local oBrush := Brush():NewSolidBrush( nTranspa, nRed, nGreen, nBlue )
      oGraphics:DrawRoundRect(oPen,oBrush, nLeft, nTop, nWidth, nHeight, nRadious )
     oPen:Destroy()
     oBrush:Destroy()
     oGraphics:Destroy()
RETURN nil

//----------------------------------------------------------------------------//

CLASS Pen

   DATA   hPen

   METHOD New( nTrans, nRed, nGreen, nBlue, nSize, lRound, lAlign )

   METHOD SetSize( nSize ) INLINE GdiPlusPenSize( ::hPen , nSize )

   METHOD SetStyle( nStyle )

   METHOD SetInset( ) INLINE GdiPlusAlign( ::hPen )

   METHOD SetNoInset( ) INLINE GdiPlusNoAlign( ::hPen )

   METHOD SetColor( nTrans, nRed, nGreen, nBlue ) INLINE ;
               GdiPlusPenSetClr( ::hPen, nTrans, nRed, nGreen, nBlue )

   METHOD SetLineJoin( nJoin ) INLINE GdiPlusPenSetLineJoin( ::hPen, nJoin )
  
   METHOD Destroy()

   DESTRUCTOR Destroy()

 
ENDCLASS

//----------------------------------------------------------------------------//

METHOD New( nTrans, nRed, nGreen, nBlue, nSize, lRound, lAlign ) CLASS Pen

   ::hPen = GdiPlusNewPen( nTrans, nRed, nGreen, nBlue )

   DEFAULT nSize := 1 , lRound := .F. , lAlign := .F.

   ::SetSize( nSize )

   if lRound
       ::SetStyle ( GDI_PEN_ROUND )
    endif

    if lAlign
        ::SetAlign ( )
    endif

return Self

//----------------------------------------------------------------------------//

METHOD SetStyle( nStyle ) CLASS Pen

   do case
       case nStyle == GDI_PEN_ROUND
             GdiPlusPenStyle( ::hPen, 2 )

   endcase

return nil

//----------------------------------------------------------------------------//

METHOD Destroy() CLASS Pen

   GdiPlusDeletePen( ::hPen )

   ::hPen = nil

return nil

//----------------------------------------------------------------------------//

CLASS Brush

   DATA   hBrush

   METHOD NewSolidBrush( nTrans, nRed, nGreen, nBlue )
   METHOD NewLinealGradientBrush( aRect, aClrArgb1, aClrArgb2, nTipo )
   
   METHOD NewTextureBrush( oGdiBmp )
  
   METHOD Destroy()
      
   DESTRUCTOR Destroy()

ENDCLASS

//----------------------------------------------------------------------------//

METHOD NewSolidBrush( nTrans, nRed, nGreen, nBlue ) CLASS Brush

   ::hBrush = GdiPlusNewSolidBrush( nTrans, nRed, nGreen, nBlue )

return Self

//----------------------------------------------------------------------------//

METHOD NewLinealGradientBrush( aRect, aClrArgb1, aClrArgb2, nTipo ) CLASS Brush

DEFAULT aRect:= { 1,1,10,10 }
DEFAULT aClrArgb1 := { 255, 0 ,0 ,0  }
DEFAULT aClrArgb2 := { 255, 255 ,255 ,255 }
DEFAULT nTipo := 0   // 0->horizontal ,1->vertical ,2->ForwardDiagonal,3->BackwardDiagonal

   ::hBrush = GdiPlusNewGradientBrush( aRect[1],aRect[2], aRect[3],aRect[4],;
                                       aClrArgb1[1],aClrArgb1[2],aClrArgb1[3],aClrArgb1[4],;
                                       aClrArgb2[1],aClrArgb2[2],aClrArgb2[3],aClrArgb2[4],;
                                       nTipo )

return Self

//----------------------------------------------------------------------------//

METHOD NewTextureBrush( oGdiBmp ) CLASS Brush
   ::hBrush = GdiPlusNewTextureBrush( oGdiBmp:hbmp ) 
return Self  

//----------------------------------------------------------------------------//

METHOD Destroy() CLASS Brush

   GdiPlusDeleteBrush( ::hBrush )

   ::hBrush = nil

return nil

//----------------------------------------------------------------------------//

init procedure GdiPlusStart()

   GdiPlusStartup()

return

//----------------------------------------------------------------------------//

exit procedure GdiPlusEnd()

   GdiPlusShutdown()

return

//----------------------------------------------------------------------------//

CLASS Path

   DATA   hPath
   DATA   lNoHighQuality

   METHOD New()
   
   METHOD AddArc( nLeft, nTop, nWidth, nHeight, nStartAngle, nSweepAngle ) INLINE ;
          GdiPlusPathAddArc( ::hPath, nLeft, nTop, nWidth, nHeight, nStartAngle, nSweepAngle )
  
   METHOD AddLine ( nLeft, nTop, nRight, nBottom ) INLINE ;
          GdiPlusPathAddLine( ::hPath, nLeft, nTop, nRight, nBottom )

   METHOD AddRectangle ( nLeft, nTop, nRight, nBottom ) INLINE ;
          GdiPlusPathAddRectangle ( ::hPath, nLeft, nTop, nRight, nBottom )

   METHOD AddRoundRect( x, y, width, height, nRadius )

   METHOD CloseFigure() INLINE GdiPlusPathCloseFigure( ::hPath )

   METHOD AddString( cText, cFont, nStyle, eMSize, nTop, nLeft, nRight, nBottom )

   METHOD FillPath( oGraphics, oBrush, oWnd )
   METHOD DrawPath( oGraphics, oPen, oWnd )

   METHOD Destroy()
   DESTRUCTOR Destroy()


ENDCLASS

//----------------------------------------------------------------------------//


METHOD New( lNoHq ) CLASS Path

   DEFAULT lNoHq    := .F.
   ::lNoHighQuality := lNoHq

   ::hPath = GdiPlusCreatePath()

return Self

//----------------------------------------------------------------------------//

METHOD AddRoundRect( x, y, nWidth, nHeight, nRadius ) CLASS Path

   if ( nRadius == 0 )
      ::AddRectangle( x, y, nWidth, nHeight )
   else
      ::AddLine( x + nRadius, y, x + nWidth - nRadius, y )
      ::AddArc( x + nWidth - nRadius, y, nRadius, nRadius, 270, 90 )
      ::AddLine( x + nWidth, y + nRadius, x + nWidth, y + nHeight - nRadius )
      ::AddArc( x + nWidth - nRadius, y + nHeight - nRadius, nRadius, nRadius, 0, 90 )
      ::AddLine( x + nWidth - nRadius, y + nHeight, x + nRadius, y + nHeight )
      ::AddArc( x, y + nHeight - nRadius, nRadius, nRadius, 90, 90 )
      ::AddLine( x, y + nHeight - nRadius, x, y + nRadius )
      ::AddArc( x, y, nRadius, nRadius, 180, 90 )
     
      ::CloseFigure()
     
   endif

Return nil

//----------------------------------------------------------------------------//

METHOD AddString( cText, cFont, nStyle, eMSize, nTop, nLeft, nRight, nBottom ) CLASS Path

   GdiPlusPathAddString( ::hPath, cText, cFont, nStyle, eMSize, nTop, nLeft, nRight, nBottom )

Return nil

//----------------------------------------------------------------------------//

//----------------------------------------------------------------------------//

METHOD FillPath( oGraphics, oBrush ) CLASS Path

    GdiPlusFillPath( oGraphics:hGraphics, oBrush:hBrush, ::hPath )
 

Return nil

//----------------------------------------------------------------------------//

METHOD DrawPath( oGraphics, oPen ) CLASS Path

   GdiPlusDrawPath( oGraphics:hGraphics, oPen:hPen, ::hPath )
 
Return nil

//----------------------------------------------------------------------------//


METHOD Destroy() CLASS Path

   GdiPlusDeletePath( ::hPath )

   ::hPath = nil

return nil

//----------------------------------------------------------------------------//

CLASS GDIBmp

   DATA hBmp
   DATA aCLSID
   DATa aExtIni, aExtEnd
   DATA nStatus
 //  DATA cGUIQuality,cGUICompresion

   METHOD New( cFile, cResname )
   METHOD Destroy()
   METHOD Save( cFile, nQuality )
   METHOD CreateThumbnail( nWidth, nHeight )
   METHOD getWidth()  INLINE GdiPlusGetWidthBitmap( ::hBmp )
   METHOD getHeight() INLINE GdiPlusGetHeightBitmap( ::hBmp )
   METHOD Resize( nWidth, nHeight )
   

   METHOD CreateFromRes( Hbitmap, hPalette ) INLINE ::hBmp:= GdiPlusCreateImageFromRes( Hbitmap, hPalette )
   METHOD CreateFromhBitmap( hBitmap ) INLINE ::hBmp:= GdiPlusCreateImageFromhBitmap( hBitmap )

   METHOD GetGDIHbitmap()   INLINE GdiPlusCreateHBitmapImage( ::hBmp )
   METHOD Rotate( nRotate ) INLINE GdiPlusImageRotateFlip( ::hBmp, nRotate )
   METHOD LoadPngFromStr( cStr ) INLINE  ::hBmp := GdiPlusImageLoadPngFromStr( cStr, len( cStr ) )
   METHOD LoadFromStr( cStr )    INLINE  ::hBmp := GdiPlusImageLFromStr( cStr, len( cStr ) )
   METHOD Set32Bits( lPremultiplex ) INLINE ;
          ::hBmp := GdiPlusImageSet32Bits( ::hBmp, if( Empty(lPremultiplex),.f. , lPremultiplex ) )
   METHOD GetColorPix( nX, nY ) INLINE GdiPlusImageGetPixColor( ::hBmp, nX, nY ) // retorna un HColor
   METHOD SetColorPix( nX, nY, nAlpha, nR, nG ,nB ) INLINE GdiPlusImageSetPixColor( ::hBmp, nX, nY, nAlpha, nR , nG , nB )
   METHOD SetHColorPix( nX, nY , hColor ) INLINE GdiPlusImageSetPixHColor( ::hBmp, nX, nY, hColor )
   METHOD SetColorGrayPix( nX, nY )       INLINE GdiPlusImagePixToGrayColor( ::hbmp, nX, nY )
   METHOD GetAlphaPix( nX, nY )           INLINE GdiPlusImagePixGetAlpha ( ::hbmp, nX, nY )
   METHOD SetAlphaPix( nX, nY, nAlpha )  INLINE GdiPlusImagePixSetAlpha ( ::hbmp, nX, nY, nAlpha )
   METHOD GetRedPix( nX, nY )             INLINE GdiPlusImagePixGetRed   ( ::hbmp, nX, nY )
   METHOD GetGreenPix( nX, nY )           INLINE GdiPlusImagePixGetGreen ( ::hbmp, nX, nY )
   METHOD GetBluePix( nX, nY )            INLINE GdiPlusImagePixGetBlue  ( ::hbmp, nX, nY )

   METHOD Conver24to32Alpha(lPremulti)
   METHOD Conver24to32AlphaGray(lPremulti)
   METHOD ConverAlphatoColor( nRed, nGreen, nBlue  )
   METHOD SetPixeltoAlpha(x,y) INLINE  ::hbmp:= GdiPlusPixelColorToAlpha(::hbmp,x-1,y-1)
   METHOD SetColortoAlpha( nAlpha, nRed, nGreen, nBlue ) INLINE GDIPLUSCOLORTOALPHA( ::hBmp, nAlpha, nRed, nGreen, nBlue )

   METHOD ConvertoGray()            INLINE ::hbmp := GdiPlusImageMatrixToGray( ::hBmp )
   METHOD SetColorMatrix( aMatrix ) INLINE ::hbmp := GdiPlusImageMatrixCustom( ::hbmp, aMatrix )

   METHOD GetBAColorMatrix()
   METHOD GetWAColorMatrix()
   METHOD GetBWColorMatrix()
   METHOD GetPolaroidColorMatrix()
   METHOD GetInvertColorMatrix()
   METHOD GetSepiaColorMatrix()
   METHOD GetGrayColorMatrix()
   METHOD SetGrayColorMatrix() INLINE ::SetColorMatrix( ::GetGrayColorMatrix() )

   METHOD GetSaturationColorMatrix( nSaturation )
   METHOD SetSaturationColorMatrix( nSaturation ) INLINE ;
          ::SetColorMatrix( ::GetSaturationColorMatrix( nSaturation ) )

   METHOD GetAlphaColorMatrix( nAlpha )
   METHOD SetAlphaColorMatrix( nAlpha ) INLINE ::SetColorMatrix( ::GetAlphaColorMatrix( nAlpha ) )

   METHOD GetRecolorColorMatrix( nRed, nGreen, nBlue )
   METHOD SetRecolorColorMatrix( nRed, nGreen, nBlue ) INLINE ;
          ::SetColorMatrix( ::GetRecolorColorMatrix( nRed, nGreen, nBlue ) )

   METHOD GetTranslateColorMatrix( nRed, nGreen, nBlue )
   METHOD SetTranslateColorMatrix( nRed, nGreen, nBlue ) INLINE ;
          ::SetColorMatrix( ::GetTranslateColorMatrix( nRed, nGreen, nBlue ) )

   METHOD GetContrastColorMatrix( nContrast )
   METHOD SetContrastColorMatrix( nContrast ) INLINE ::SetColorMatrix( ::GetContrastColorMatrix( nContrast ) )

   METHOD GetBrightColorMatrix( nBright ) INLINE ::GetTranslateColorMatrix( nBright, nBright, nBright )
   METHOD SetBrightColorMatrix( nBright ) INLINE ::SetColorMatrix( ::GetBrightColorMatrix( nBright ) )

   METHOD GetMultiplyColorMatrix( aColorM1, aColorM2 )
   METHOD SetMultiplyColorMatrix( aColorM1, aColorM2 ) INLINE ;
          ::SetColorMatrix( ::GetMultiplyColorMatrix( aColorM1, aColorM2 ) )

   METHOD is32Bits()           INLINE GdiPlusImageIs32Bits( ::hBmp )
   METHOD GetLastStatus()      INLINE GdiPlusImageGetLastStatus( ::hBmp )
   METHOD isAlphaChannel()

   METHOD Crop( nTop, nLeft, nWidth, nHeight )  INLINE ;
   				::hbmp:= GdiPlusImageCrop( ::hbmp , nTop, nLeft, nWidth, nHeight ) 

   METHOD ImageRotate( nDegrees, lAdjust, nInterPolation ) INLINE ;
          ::hBmp := GdiPlusImageRotateAngle( ::hBmp, nDegrees, lAdjust, nInterPolation )

   METHOD End()

   DESTRUCTOR Destroy()

ENDCLASS

//----------------------------------------------------------------------------//

METHOD New( uBmp, cResName ) CLASS GDIBmp  // por compatiblicidad

//METHOD New( cFile, cResname  ) CLASS GDIBmp
//local aBmpPal
local cBuffer ,nLen, i
local nStatus
local cExt
local nType
local cImage
local aBmpPal
local hBitmap

   ::aExtIni := { "BMP", "JPG", "GIF", "TIF", "PNG","EMF","WMF","ICO" }
   ::aExtEnd := { "BMP", "JPG", "GIF", "TIF", "PNG" }
   ::aCLSID := { "{557CF400-1A04-11D3-9A73-0000F81EF32E}" ,;
                 "{557CF401-1A04-11D3-9A73-0000F81EF32E}" ,;
                 "{557CF402-1A04-11D3-9A73-0000F81EF32E}" ,;
                 "{557CF405-1A04-11D3-9A73-0000F81EF32E}" ,;
                 "{557CF406-1A04-11D3-9A73-0000F81EF32E}" ,;
                 "{557CF403-1A04-11D3-9A73-0000F81EF32E}" ,;
                 "{557CF404-1A04-11D3-9A73-0000F81EF32E}" ,;
                 "{557CF407-1A04-11D3-9A73-0000F81EF32E}" ;
               }


if ! Empty( cImage := IfNil( cResName, cFile ) )

   cExt  := Upper( cFileExt( cImage ) )
   if Empty( cExt )
      If Empty( ::hBmp := GdiplusImageLoadNewFromResources( GetResources(), cImage , 10  ) )
         If Empty( ::hBmp := GdiplusImageLoadNewFromResources( GetResources(), cImage , 2  ) )
            msginfo( "no se ha encontrado el recurso "+ cImage )
         endif
      EndIf
   else
     if File( cImage )
       // ::hBmp := GdiPlusLoadImageFromBmpFile( cImage )
         ::hBmp:= GdiPlusImageLoadCachedFile( cImage )
     else
          msginfo( "fichero no encontrado" )
      endif

   endif
   
endif

/*
If ! Empty( cImage := IfNil( cResName, uBmp ) )
      cExt  := Upper( cFileExt( cImage ) )
      if Empty( cExt )
         IF FindResource( GetResources(), cImage , 10 )  != 0
            ::hBmp := GdiplusImageLoadPNGFromResources( GetResources(), cImage , 10  )
         ELSE
            if FindResource( GetResources(), cImage , 2 )  != 0
               aBmpPal    = PalBmpLoad( cImage )
            if len(aBmpPal) != 0
               IF aBmpPal[2] == 0
                  hBitmap := ResizeBitmap( aBmpPal[1] ,,,3 )
                  DeleteObject( aBmpPal[1] )
                  ::CreateFrom32Hbitmap( hBitmap )
                  DeleteObject( hBitmap )
               ELSE
                  ::hBmp = GdiPlusCreateImageFromRes( aBmpPal[ 1 ], aBmpPal[ 2 ] )
               ENDIF
            endif
         else
            msginfo( "no se ha encontrado el recurso "+ cImage )
         endif
      ENDIF
   else
     if File( cImage )
         ::hBmp := GdiPlusImageLoadCachedFile( cImage )
     else
          msginfo( "fichero no encontrado" )
      endif
   endif
ENDIF
*/
return Self

//----------------------------------------------------------------------------//

METHOD Save( cFile , nQuality ) CLASS GDIBmp
local cExtension := Upper(cFileExt(cFile))
local cCLSID
local hQuality := nil
local nScan:= aScan( ::aExtEnd, cExtension )
local lRet

if nScan == 0
    msginfo( "Formato no soportado" )
    Return .f.
endif

cCLSID := ::aCLSID[ nScan ]

// cCLSID = AnsiToWide( cCLSID )
//cFile  = AnsiToWide( cFile )

if !Empty( nQuality ) .and. cExtension == "JPG"
   lRet := GdiPlusImageSaveQuality( ::hBmp, cFile, cCLSID, nQuality )
else
   lRet := GdiPlusImageSave( ::hBmp, cFile, cCLSID )
endif

Return lRet

//----------------------------------------------------------------------------//

METHOD End() CLASS GDIBmp

   if ::hBmp != nil
      GdiPlusImageDispose(::hBmp )
      ::hBmp = nil
   endif

return nil

//----------------------------------------------------------------------------//

METHOD Destroy() CLASS GDIBmp

   ::End()

return nil

//----------------------------------------------------------------------------//

METHOD Conver24to32Alpha(lPremulti) CLASS GDIBmp

   local x,y
   local hAlphaColor, hColor
   local nxWidth := ::GetWidth()
   local nxHeight:= ::GetHeight()

   ::Set32Bits(lPremulti)
   ::SetPixeltoAlpha(0,0)
   
/*  hAlphaColor:= ::GetColorPix(0,0)
   for x=1 to nxWidth
     for y = 1 to nxHeight
         hColor:= ::GetColorPix( x-1, y-1 )
       If hColor == hAlphaColor
         ::setColorPix( x-1, y-1, 0 )
       EndIf
     next
   next
*/

Return nil

//------------------------------------------------------------------------------

METHOD ConverAlphatoColor( nRed, nGreen, nBlue  ) CLASS GDIBmp

   local x,y
   local hAlphaColor, hAlpha
   local nxWidth := ::GetWidth()
   local nxHeight:= ::GetHeight()

   for x=1 to nxWidth
      for y = 1 to nxHeight
         hAlpha:= ::GetAlphaPix( x-1, y-1 )
       If hAlpha != 255
         ::setColorPix( x-1, y-1, 255, nRed,nGreen, nBlue )
       EndIf
     next
   next

Return nil

//----------------------------------------------------------------------------//

METHOD GetGrayColorMatrix() CLASS GDIBmp

local aGrayMatrix:= { 0.3,0.3,0.3,0,0 ,;
                  0.59,0.59,0.59,0,0, ;
                  0.11,.11,.11, 0, 0,;
                  0,0,0,1,0, ;
                  0,0,0,0,1 }

RETURN aGrayMatrix

//----------------------------------------------------------------------------//

METHOD GetSepiaColorMatrix() CLASS GDIBmp

local aSepiaMatrix:= { 0.393,0.349,0.272,0,0 ,;
                  0.769,0.686,0.534,0,0, ;
                  0.189,.1168,.131, 0, 0,;
                  0,0,0,1,0, ;
                  0,0,0,0,1 }

RETURN aSepiaMatrix


//----------------------------------------------------------------------------//

METHOD GetPolaroidColorMatrix() CLASS GDIBmp

local aPolaroidMatrix:= { 1.438,-0.062,-0.062,0,0 ,;
                     -0.122,1.378,-0.122,0,0, ;
                     -0.016,-0.016,1.483, 0, 0,;
                      0,0,0,1,0, ;
                     -0.03,0.05,-0.02,0,1 }

RETURN aPolaroidMatrix

//------------------------------------------------------------------------------

METHOD GetInvertColorMatrix() CLASS GDIBmp

local aInvertMatrix:= { -1, 0,0,0,0, ;
                         0, -1,0,0,0, ;
                         0, 0,-1,0,0, ;
                         0, 0,0,1,0, ;
                         1, 1,1, 0,1 }
RETURN aInvertMatrix

//----------------------------------------------------------------------------//

METHOD GetWAColorMatrix() CLASS GDIBmp //White to alpha

local aWtoAlphaMatrix:= { 1, 0,0,-1,0, ;
                          0, 1,0,-1,0, ;
                          0, 0,1,-1,0, ;
                          0, 0,0, 1,0, ;
                          0, 0,0, 0,1 }

RETURN aWtoAlphaMatrix

//----------------------------------------------------------------------------//

METHOD GetBAColorMatrix() CLASS GDIBmp //Black to alpha

local aBtoAlphaMatrix:= { -1, 0, 0, 1,0, ;
                           0,-1, 0, 1,0, ;
                           0, 0,-1, 1,0, ;
                           0, 0, 0,-1,0, ;
                           0, 0, 0, 1,1 }

RETURN aBtoAlphaMatrix

//------------------------------------------------------------------------------

METHOD GetBWColorMatrix() CLASS GDIBmp

local aBWMatrix:= { 1.5, 1.5,1.5,0,0, ;
                    1.5, 1.5,1.5,0,0, ;
                    1.5, 1.5,1.5,0,0, ;
                      0,0,0,1,0, ;
                     -1, -1,-1, 0,1 }

RETURN aBWMatrix

//----------------------------------------------------------------------------//

METHOD GetSaturationColorMatrix( nSaturation ) CLASS GDIBmp

LOCAL rWeight := 0.3086
LOCAL gWeight := 0.6094
LOCAL bWeight := 0.0820

LOCAL a := (1.0 - nSaturation) * rWeight + nSaturation
LOCAL b := (1.0 - nSaturation) * rWeight
LOCAL c := (1.0 - nSaturation) * rWeight
LOCAL d := (1.0 - nSaturation) * gWeight
LOCAL e := (1.0 - nSaturation) * gWeight + nSaturation
LOCAL f := (1.0 - nSaturation) * gWeight
LOCAL g := (1.0 - nSaturation) * bWeight
LOCAL h := (1.0 - nSaturation) * bWeight
LOCAL i := (1.0 - nSaturation) * bWeight + nSaturation

LOCAL aSaturation := { ;
              a,  b,  c,  0, 0,;
              d,  e,  f,  0, 0,;
              g,  h,  i,  0, 0,;
              0,  0,  0,  1, 0,;
              0, 0, 0, 0, 1 }

RETURN aSaturation

//----------------------------------------------------------------------------//

METHOD GetAlphaColorMatrix( nAlpha ) CLASS GDIBmp

LOCAL a := nAlpha/100.0

LOCAL aAlphaMatrix := { ;
            1, 0, 0, 0, 0, ;
            0, 1, 0, 0, 0, ;
            0, 0, 1, 0, 0, ;
            0, 0, 0, a, 0, ;
            0, 0, 0, 0, 1  }

RETURN aAlphaMatrix

//----------------------------------------------------------------------------//

METHOD GetRecolorColorMatrix( nRed, nGreen, nBlue ) CLASS GDIBmp

LOCAL aRecolorMatrix

   nRed   := nRed  /255.0
   nGreen := nGreen/255.0
   nBlue  := nBlue /255.0

   aRecolorMatrix := { ;
            0, 0, 0, 0, 0, ;
            0, 0, 0, 0, 0, ;
            0, 0, 0, 0, 0, ;
            0, 0, 0, 1, 0, ;
            nRed, nGreen, nBlue, 0, 1  }

RETURN aRecolorMatrix

//----------------------------------------------------------------------------//

METHOD GetTranslateColorMatrix( nRed, nGreen, nBlue ) CLASS GDIBmp

LOCAL aRecolorMatrix

   nRed   := nRed  /255.0
   nGreen := nGreen/255.0
   nBlue  := nBlue /255.0

   aRecolorMatrix := { ;
            1, 0, 0, 0, 0, ;
            0, 1, 0, 0, 0, ;
            0, 0, 1, 0, 0, ;
            0, 0, 0, 1, 0, ;
            nRed, nGreen, nBlue, 0, 1  }

RETURN aRecolorMatrix

//----------------------------------------------------------------------------//

METHOD GetContrastColorMatrix( nContrast ) CLASS GDIBmp

LOCAL aContrastMatrix
local nC

   nC   :=  ( nContrast+100 ) / 100.0

   aContrastMatrix := { ;
            nC, 0, 0, 0, 0, ;
            0, nC, 0, 0, 0, ;
            0, 0, nC, 0, 0, ;
            0, 0, 0, 1, 0, ;
            0, 0, 0, 0, 1  }

RETURN aContrastMatrix

//----------------------------------------------------------------------------//

METHOD GetMultiplyColorMatrix( aColorM1, aColorM2 ) CLASS GDIBmp
LOCAL j, k, i
LOCAL s
LOCAL aNewMatrix:= Array(25)
LOCAL aColumn := Array(5)
LOCAL aRow:= {}

FOR j=1 TO 5
   FOR k= 1 TO 5
      aColumn[k] = aColorM1[ (k-1)*5 + j ]
   NEXT
   FOR i= 1 TO 5
      aRow ={ acolorM2[ (i-1)*5+1 ], acolorM2[ (i-1)*5+ 2 ],;
              acolorM2[ (i-1)*5+3 ], acolorM2[ (i-1)*5+4 ], acolorM2[ (i-1)*5 + 5 ] }
       s := 0
       for k= 1 TO 5
          s += aRow[k] * aColumn[k]
       next
       aNewMatrix[ (i-1)*5 + j ] = s
   NEXT
NEXT

RETURN aNewMatrix

//----------------------------------------------------------------------------//

METHOD Conver24to32AlphaGray(lPremulti) CLASS GDIBmp

   local x,y
   local hAlphaColor, hColor
   local nxWidth := ::GetWidth()
   local nxHeight:= ::GetHeight()

   ::Set32Bits(lPremulti)
    
   hAlphaColor:= ::GetColorPix(0,0)

   for x=1 to nxWidth
     for y = 1 to nxHeight
         hColor:= ::GetColorPix( x-1, y-1 )
       If hColor == hAlphaColor
         ::setColorPix( x-1, y-1, 0 )
      else
         ::SetColorGrayPix( x-1, y-1 )
       EndIf
     next
   next

Return nil

//----------------------------------------------------------------------------//

METHOD isAlphaChannel() CLASS GDIBmp
   LOCAL lAlpha := .f.
   local x,y

   local hAlphaColor, hColor
   local nxWidth := ::GetWidth()
   local nxHeight:= ::GetHeight()

   for x=1 to nxWidth
      for y = 1 to nxHeight
          hColor:= ::GetAlphaPix( x-1, y-1 )
          lAlpha := ( hColor != 255 )
          IF lAlpha
             exit
          endif
     next
   next

Return lAlpha

//------------------------------------------------------------------------------

METHOD CreateThumbnail( nWidth, nHeight ) CLASS GDIBmp
local oThumb:= gdiBmp():new()
local hImage
local nOldWidth, nOldHeight, nRatio

  nOldWidth  := ::GetWidth()
  nOldHeight := ::GetHeight()

   if Empty( nHeight )
     nRatio :=  nOldHeight / nOldWidth
     nHeight := nWidth * nRatio
  endif

   if Empty( nWidth )
     nRatio :=  nOldHeight /  nOldWidth
     nWidth := nHeight * nRatio
  endif

  hImage := GdiPlusImageCreateThumb( ::hbmp, nWidth, nHeight )
  oThumb:hBmp := hImage

Return oThumb

//----------------------------------------------------------------------------//

METHOD Resize( nWndW, nWndH, nMode ) CLASS GDIBmp
   local newhBmp
   local hBmpNew
   local nWidth, nHeight
   local nBmpW       := ::GetWidth()
   local nBmpH       := ::GetHeight()

   if Empty( nWndW ) .and. Empty( nWndH )
      nMode          := 0
      RETURN nil
   else
      DEFAULT nMode  := 1      // 0 = no resize, 1 = Stretch, 2 := FitOutside, 3 := Fitinside
      DEFAULT nWndW  := nWndH * nBmpW / nBmpH
      DEFAULT nWndH  := nWndW * nBmpH / nBmpW
   endif

   if nMode == 0
      nWidth := nBmpW; nHeight := nBmpH
   elseif nMode == 1
      nWidth := nWndW; nHeight := nWndH
   elseif ( nMode == 3 .and. ( nWndW / nBmpW ) < ( nWndH / nBmpH ) ) .or. ;
          ( nMode == 2 .and. ( nWndW / nBmpW ) > ( nWndH / nBmpH ) )
      nWidth := nWndW; nHeight := nBmpH * ( nWndW / nBmpW )
   else
      nHeight := nWndH; nWidth := nBmpW * ( nWndH / nBmpH )
   endif


/*
IF nHeight == 0
    IF nOldHeight > nOldWidth
       nHeight := nWidth
       nWidth := nHeight * ( nOldWidth /  nOldHeight  )
    ELSE
       nHeight := nWidth * ( nOldHeight / nOldWidth )
    ENDIF
 ENDIF

 if Empty( nHeight )
    nRatio :=  nOldHeight / nOldWidth
    nHeight := nWidth * nRatio
 endif

 if Empty( nWidth )
    nRatio :=  nOldHeight /  nOldWidth
    nWidth := nHeight * nRatio
 endif
 */

   newhBmp:= GdiPlusImageResize(::hBmp , nWidth, nHeight )
  ::END()
  ::hBmp:= newhBmp


Return nil

//----------------------------------------------------------------------------//

Function GDIPlusSaveThumbnail( cImageIni, cImageEnd , nWidth, nHeight )

local cExtIni := Upper(cFileExt( cImageIni ))
local oImage:= GDIBmp():New( cImageIni )
local oThumb
local nScan
local nOldHeight, nOldWidth, nRatio


 if( nScan:= aScan( oImage:aExtIni, cExtIni )) == 0
    Msginfo( " el archivo "+ cImageIni + " tiene un formato no soportado")
    return .f.
 endif

 oThumb:= oImage:CreateThumbnail( nWidth, nHeight )
 oThumb:Save( cImageEnd )

 oImage:End()
 oThumb:End()

Return .t.

//----------------------------------------------------------------------------//

Function GdiPlusConver24to32AlphaGray( cImageIni, cImageEnd )
local oBmp:= GDIBmp():new( cImageIni )
     oBmp:Conver24to32AlphaGray()
       oBmp:Save( cImageEnd )
     oBmp:End()

Return nil

//----------------------------------------------------------------------------//

Function GdiPlusConver24to32Alpha( cImageIni, cImageEnd )
local oBmp:= GDIBmp():new( cImageIni )
     oBmp:Conver24to32Alpha()
      oBmp:Save( cImageEnd )
     oBmp:End()

Return nil

//------------------------------------------------------------------------------

FUNCTION IsGdiHbitmapAlpha( hBitmap  )
   local oBmp := GDIBmp():new()
   LOCAL lAlpha
   oBmp:CreateFromRes( hBitmap )
   lAlpha := oBmp:IsAlphaChannel()
   oBmp:End()

RETURN lAlpha

//----------------------------------------------------------------------------//

Function GDIPlusConvertImage( cImageIni, cImageEnd , nQuality )

local cExtIni := Upper(cFileExt( cImageIni ))
local cExtEnd := Upper(cFileExt( cImageEnd ))
local oImage
local nScan

if cImageIni == cImageEnd
   msginfo( "Error. La imagen inicial y final son la misma" )
   Return .f.
endif

oImage:= GDIBmp():New( cImageIni )

 if( nScan:= aScan( oImage:aExtIni, cExtIni )) == 0
    Msginfo( " el archivo "+ cImageIni + " tiene un formato no soportado")
    return .f.
 endif

 if( nScan:= aScan( oImage:aExtEnd, cExtEnd )) == 0
    Msginfo( " el archivo "+ cImageEnd + " tiene un formato no soportado")
    return .f.
 endif

oImage:Save( cImageEnd, nQuality )
oImage:End()

Return nil

//------------------------------------------------------------------------------

Function GDIPlusResizeImage( cImageIni, cImageEnd , nWidth, nHeight ,lAlpha  )

local cExtIni := Upper(cFileExt( cImageIni ))
local cExtEnd := Upper(cFileExt( cImageEnd ))
local oImage
local nScan
local nOldHeight, nOldWidth, nRatio

if cImageIni == cImageEnd
   msginfo( "Error. La imagen inicial y final son la misma" )
   Return .f.
endif


oImage:= GDIBmp():New( cImageIni )

 if( nScan:= aScan( oImage:aExtIni, cExtIni )) == 0
    Msginfo( " el archivo "+ cImageIni + " tiene un formato no soportado")
    return .f.
 endif

 if( nScan:= aScan( oImage:aExtEnd, cExtEnd )) == 0
    Msginfo( " el archivo "+ cImageEnd + " tiene un formato no soportado")
    return .f.
 endif

   IF lAlpha
      if !oImage:is32Bits()
          oImage:Conver24to32Alpha( .t. )
      endif
   endif
  oImage:Resize( nWidth, nHeight )
  oImage:Save( cImageEnd )

  oImage:End()

Return nil

//----------------------------------------------------------------------------//

FUNCTION cGetBmpName( cBmp )
   LOCAL aName:={}
   LOCAL aToken
   LOCAL nLen
   IF ValType( cBmp ) != "N"

      aToken:= hb_atokens(cBmp,"|")
      nLen := Len(aToken )
      IF nLen == 1
         aName:= { cBmp , nil, nil }
      ELSEIF nLen == 2
         aName:= { AllTrim(aToken[1]) , Val(aToken[2]),  nil }
      ELSEIF nLen == 3
         aName:= { AllTrim(aToken[1]) , Val(aToken[2]),   Val(aToken[3]) }
      ELSE
         aName:=  { AllTrim(aToken[1]) , nil ,  nil }
      ENDIF
   ELSE
      aName:= { cBmp , nil, nil }
   ENDIF

 RETURN aName

//----------------------------------------------------------------------------//

Function hBmpFromFile( cFile, nWidth, nHeight , lAlpha ,lGray )

local hBitmap
local oBmp := GDIBmp():new(cFile)
local  aBmpPal := {}
DEFAULT lGray := .F.
DEFAULT lalpha := .F.

     IF lalpha
        if !oBmp:is32Bits()
            oBmp:Conver24to32Alpha( .t. )
        endif
     ENDIF
     IF lGray
        oBmp:ConvertoGray()
     endif
     IF ( !Empty(nWidth) .or. !Empty(nHeight))
          oBmp:Resize( nWidth, nHeight )
     endif

     hBitmap:= oBmp:GetGDIHbitmap()
     aBmpPal := { hBitmap , 0 }
     oBmp:End()

Return aBmpPal

//----------------------------------------------------------------------------//


Function hBmpFromRes( cResName, nWidth, nHeight, lGray )

local hBmp,hBitmap,hBitmap2
local oBmp:= GDIBmp():new()
local aBmpPal := {0,0}
local u

DEFAULT lGray := .F.


   If Empty( oBmp:hBmp := GdiplusImageLoadNEWFromResources( GetResources(), cResName , 10  ) )
      If Empty( oBmp:hBmp := GdiplusImageLoadNEWFromResources( GetResources(), cResName , 2  ) )
         //msginfo(cResName)
         if Empty( aBmpPal[ 1 ] )
            u  := LoadIcon( GetResources(), cResName )
            if ! Empty( u )
                aBmpPal[ 1 ] := BmpFromIcon( u )
                aBmpPal[ 2 ] := 0
                DestroyIcon( u )
            endif
            Return aBmpPal
         endif
      EndIf
   EndIf

   If lGray
      oBmp:ConvertoGray()
   Endif

   If ( !Empty( nWidth ) .or. !Empty( nHeight ) )
       oBmp:Resize( nWidth, nHeight )
   Endif

   hBitmap := oBmp:GetGDIhBitmap()
   aBmpPal := { hBitmap , 0 }

   /*
     IF ( hbmp := FindResource( GetResources(), cResName, 10 ) ) != 0
         oBmp:hBmp := GdiplusImageLoadNEWFromResources( GetResources(), cResName , 10  )

       //  If !obmp:is32Bits()
       //      oBmp:SetPixeltoAlpha(1,1)
       //  Endif

         If lGray
            oBmp:ConvertoGray()
         Endif
         If ( !Empty( nWidth ) .or. !Empty( nHeight ) )
             oBmp:Resize( nWidth, nHeight )
         Endif
         hBitmap := oBmp:GetGDIhBitmap()
         aBmpPal := { hBitmap , 0 }

      elseIF ( hbmp:= FindResource( GetResources(), cResName , 2 ) )  != 0

        // oBmp:hBmp := GdiplusImageLoadNEWFromResources( GetResources(), cResName , 2  )
        // hBitmap := oBmp:GetGDIhBitmap()
        // aBmpPal := { hBitmap , 0 }

       aBmpPal := PalBmpLoad( cResName )
       if Empty( aBmpPal[ 1 ] )
         u  := LoadIcon( GetResources(), cResName )
         if ! Empty( u )
              aBmpPal[ 1 ] := BmpFromIcon( u )
              aBmpPal[ 2 ] := 0
              DestroyIcon( u )
         endif
      endif

   else
      aBmpPal := PalBmpLoad( cResName )
      if Empty( aBmpPal[ 1 ] )
         u  := LoadIcon( GetResources(), cResName )
         if ! Empty( u )
              aBmpPal[ 1 ] := BmpFromIcon( u )
              aBmpPal[ 2 ] := 0
              DestroyIcon( u )
         endif
      endif

   endif
   */

   oBmp:End()

Return aBmpPal

//------------------------------------------------------------------------------

FUNCTION hBmpGdiPlusFromName( uBmp , nWidth, nHeight, lAlpha, lGray )

LOCAL cExt  := Upper( cFileExt( uBmp ) )
LOCAL aBmpPal := {}
LOCAL oBmp:= GDIBmp():new()
LOCAL hBmp
DEFAULT lGray  := .F.
DEFAULT lAlpha := .F.

 if Empty( cExt )
    aBmpPal := hBmpFromRes( uBmp, nWidth, nHeight, lGray )
 ELSE
    hBmp := hBmpFromFile( uBmp, nWidth, nHeight, lAlpha, lGray )
    aBmpPal:= { hBmp , 0 }
 ENDIF

RETURN aBmpPal

//----------------------------------------------------------------------------//

Function ImageFrom10Resource( cResource, nWidth, nHeight )
local  hBmp
local  oBmp:= GDIBmp():new( , cResource )

       oBmp:Resize( nWidth, nHeight )
hBmp:= oBmp:GetGDIHbitmap()
       oBmp:End()

Return hbmp

//----------------------------------------------------------------------------//

Function SaveWindow( hWnd, cImageEnd, nWidth , nHeight )

local oThumb
local hBitmap := WndBitmap( hWnd )
local oBmp:=GDIBmp():new()
local hGDIbmp := oBmp:CreateFromRes( hBitmap )

     oThumb:= obmp:CreateThumbnail( nWidth, nHeight )
     oThumb:Save( cImageEnd )

     oThumb:End()
     oBmp:End()

Return nil

//----------------------------------------------------------------------------//

Function ImageFromStr( cStr, nWidth, nHeight )

local  hBmp
local  oBmp:= GDIBmp():new()
       oBmp:LoadFromStr( cStr )
       IF ( !Empty(nWidth) .or. !Empty(nHeight))
          oBmp:Resize( nWidth, nHeight )
       endif
       hBmp:= oBmp:GetGDIHbitmap()
       oBmp:End()

Return hbmp

//------------------------------------------------------------------------------

Function oBmpLoadFromStr( oBmp, cStr, nWidth, nHeight )
local hBmpOld := oBmp:hBitmap
local hPalOld := oBmp:hPalette
local ohBmp := GDIBmp():new()

 if ! Empty( cStr )
    ohBmp:LoadFromStr( cStr )
    if ( ! Empty( nWidth ) .or. ! Empty( nHeight ) )
        ohBmp:Resize( nWidth, nHeight )
    endif
    oBmp:hBitmap  := ohBmp:GetGDIHbitmap()   
 else   
    oBmp:hBitmap  := 0
 endif 
       
 oBmp:hPalette := 0
 
  if ! Empty( hBmpOld )
     PalBmpFree( hBmpOld, hPalOld )
 endif
   
 ohBmp:End()
 
RETURN nil

//----------------------------------------------------------------------------//

Function lIsPng( cStr )
local cIsPng :=  left( cStr, 8 )
local lPng
local i, nChar, cChar
local cHex:= ""

 For i = 1 To 8
   nChar = Asc( SubStr( cIsPng , i, 1 ) )
    cChar = hb_NumToHex( nChar )
    cChar:= If( Len( cChar ) == 1, "0", "" ) + cChar
    cHex:= cHex + Upper( cChar )
  Next

  lPng := ( cHex == "89504E470D0A1A0A" )
Return lPng

//----------------------------------------------------------------------------//

Function lIsBmp( cStr )
Return left( cStr, 2 ) == "BM"

//----------------------------------------------------------------------------//

Function lIsGif( cStr )
Return left( cStr, 3 ) == "GIF"      
    
//----------------------------------------------------------------------------//

Function NewEMFtoJPG ( cFileIni , cFileFin , nQuality, nDensity )

local hbmp
local cBuffer
local obmp:=GDIbmp():new()  // inicializa sistema gdi+

DEFAULT nQuality := 100
DEFAULT nDensity := 300

   if upper(right(cfileIni,3)) == "EMF"
   GDIPLUSEMFTOJPG(   cFileIni , AllTrim( cFileFin )  , nQuality,  nDensity )
endif

Return nil

//------------------------------------------------------------------------------

FUNCTION GDIhBmptoGrayhBmp( hBitmap )

local hBmp
local oBmp := GDIBmp():new()

   oBmp:CreateFrom32hBitmap( hBitmap ) 

   oBmp:ConvertoGray()
   hBmp:= oBmp:GetGDIHbitmap()
   oBmp:End()

Return hbmp

//------------------------------------------------------------------------------

FUNCTION GDIhBmpResizehBmp( hBitmap , nWidth, nHeight )

local hBmp
local oBmp := GDIBmp():new()

   oBmp:CreateFrom32hBitmap( Hbitmap )
   oBmp:Resize( nWidth,nHeight )
   hBmp:= oBmp:GetGDIHbitmap()
   oBmp:End()

Return hBmp

//------------------------------------------------------------------------------

FUNCTION hBmpGDIResize( hBitmap , nWidth, nHeight )
 local hBitmapNew
 local hBmp    := GdiPlusCreateImageFromhBitmap( Hbitmap )
 local newhBmp := GdiPlusImageResize( hBmp, nWidth, nHeight )

   GdiPlusImageDispose( hBmp )
   hBitmapNew:= GdiPlusCreateHBitmapImage( newhBmp )
   GdiPlusImageDispose( newhBmp )

Return  hBitmapNew

//------------------------------------------------------------------------------

FUNCTION GDIcFileResizehBmp( cName, nWidth, nHeight )

local hBmp
local oBmp := GDIBmp():new( cName )
   oBmp:Resize( nWidth,nHeight )
   hBmp:= oBmp:GetGDIHbitmap()
   oBmp:End()

Return hbmp

//------------------------------------------------------------------------------


Function Hextobmp( cHex, cFile  )   
   
 local cBytes := ""
 local n, nChar
 local aToken:= hb_atokens( cHex , "," )

for n =1  to len( aToken )
    aToken[n] := alltrim( aToken[n] )
    aToken[n] := substr( aToken[n], 3 )  
    aToken[n] := if( left( aToken[n],1) == "0" , right( aToken[n], 1 ) , aToken[n]   )   
    nChar = hb_HextoNum( aToken[n]  ) 
    cBytes+= chr( nChar )   
next
 
 hb_memowrit( cFile, cBytes )  
  
Return nil

//------------------------------------------------------------------------------

Function hBitmapfromCursorFile( cFile )
 
local hCur 		:= ICON_EXEREAD( cFile ) 
local hGdiBmp := GDIPLUSIMAGEFROMICO( hCur )
local hBitmap := GdiPlusCreateHBitmapImage( hGdiBmp )

      GdiPlusImageDispose( hGdiBmp )
      
Return hBitmap

//------------------------------------------------------------------------------

Function GetImgFromList( cResName, hBitMap, nParts, nOrd, nW, nH )

   local oBmp
   local nSize
   local nWidth
   local i
   local aHBitmaps  := {}
   local hGdiBmp
   local hBitMapNew
   local hPalette   := 0

   DEFAULT nParts   := 0
   DEFAULT nOrd     := 0
   DEFAULT nW       := 0
   DEFAULT nH       := 0
   
   
   if IsGDIObject( uBmp )     
      oBmp          := GdiBmp():New()
      oBmp:hBmp     := oBmp:CreateFromRes( uBmp , 0 )
      DeleteObject( uBmp )
   else
      oBmp         := GdiBmp():New( uBmp )          
   endif
  
        
  /*  
   if Empty( hBitMap )
      oBmp         := GdiBmp():New( cResName )
   else
      oBmp          := GdiBmp():New()
      oBmp:hBmp     := oBmp:CreateFromRes( hBitMap, hPalette )
      DeleteObject( hBitMap )
   endif
   
   */
   
   nSize   := IF( Empty( nH ), oBmp:GetHeight(), nH )
   nWidth  := IF( Empty( nW ), oBmp:GetWidth(), nW )

   if Empty( nParts )
      For i = 1 to nWidth step nSize
         hGdiBmp    := GDIPLUSIMAGECROP( oBmp:hBmp, 0, i, nSize, nSize )  //, nWidth, nHeight
         hBitMapNew := GDIPLUSCREATEHBITMAPIMAGE( hGdiBmp )
         AAdd( aHBitmaps, hBitMapNew )
         GdiPlusImageDispose( hGdiBmp )
      Next i
      if !Empty( nOrd )
         hBitMap  := aHBitmaps[ nOrd ]
         For i = 1 to Len( aHBitmaps )
             GdiPlusImageDispose( aHBitmaps[ i ] )
             aHBitmaps[ i ] := nil
         Next i
      endif
   else
      hGdiBmp      := GDIPLUSIMAGECROP( oBmp:hBmp, 0, ;
                                    Int( nWidth / nParts ) * ( nOrd - 1 ), ;
                                    Int( nWidth / nParts ), nSize )  //, nWidth, nHeight
      hBitMapNew   := GDIPLUSCREATEHBITMAPIMAGE( hGdiBmp )
      GdiPlusImageDispose( hGdiBmp )
   endif
   oBmp:End()

Return IF( Empty( nParts ), IF( Empty( nOrd ), aHBitmaps, hBitMapNew ), hBitMapNew )