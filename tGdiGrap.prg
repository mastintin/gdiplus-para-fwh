// GdiPlus Graphics Class

#include "FiveWin.ch"

//----------------------------------------------------------------------------//

CLASS Graphics

   DATA   hGraphics

   METHOD New( hDC, lNoHighQuality )
   
   METHOD NewFromWnd( oWnd , lNoHighQuality, lImc )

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
