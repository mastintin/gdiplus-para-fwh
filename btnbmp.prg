#include "FiveWin.ch"

#define THEME       // Implement Themed btns by Mr Antonio Perricone

#define LTGRAY_BRUSH        1
#define RT_BITMAP           2

#define OPAQUE              2
#define TRANSPARENT         1

#define COLOR_BTNFACE      15
#define COLOR_BTNSHADOW    16
#define COLOR_BTNHIGHLIGHT 20

#define NO_FOCUSWIDTH      25
#define POPWIDTH           12
#define GWL_STYLE         -16

#define TME_LEAVE           2
#define WM_MOUSELEAVE     675

#define DT_TOP              0
#define DT_LEFT             0
#define DT_CENTER           1
#define DT_RIGHT            2
#define DT_VCENTER          4
#define DT_BOTTOM           8
#define DT_WORDBREAK       16
#define DT_SINGLELINE      32
#define DT_CALCRECT      1024

#define BTN_UP              1
#define BTN_DOWN            2
#define BTN_DISABLE         3
#define BTN_OVERMOUSE       4

#define LAYOUT_CENTER  0
#define LAYOUT_TOP     1
#define LAYOUT_LEFT    2
#define LAYOUT_BOTTOM  3
#define LAYOUT_RIGHT   4

#define DST_BITMAP      4
#define DSS_UNION      16
#define DSS_DISABLED   32
#define DSS_MONO      128

#define SRCCOPY      0x00CC0020

#define WM_SYSCHAR    262  // 0x0106

#define NULL_BRUSH      5

#define WS_EX_CLIENTEDGE  0x0200

#define GWL_EXSTYLE          -20

#define SWP_NOSIZE        0x0001
#define SWP_NOMOVE        0x0002
#define SWP_NOZORDER      0x0004
#define SWP_FRAMECHANGED  0x0020

#ifdef THEME
   #define WM_THEMECHANGED 794
   // DrawThemeBackground constants
   #define BP_PUSHBUTTON 1
   #define PBS_NORMAL    1
   #define PBS_HOT       2
   #define PBS_PRESSED   3
   #define PBS_DISABLED  4
   #define PBS_DEFAULTED 5
   // DrawFrameControl constants
   #define DFC_BUTTON 4
   #define DFCS_BUTTONPUSH 0x0010
   #define DFCS_INACTIVE   0x0100
   #define DFCS_PUSHED     0x0200
   #define DFCS_HOT        0x1000
#endif


static aLayouts := { "TOP", "LEFT", "BOTTOM", "RIGHT" }

//----------------------------------------------------------------------------//

CLASS TBtnBmp FROM TControl

   DATA   bAction
   DATA   aBmpRect
   DATA   cAction   // A string description of the action
   DATA   lPressed, lAdjust, lGroup AS LOGICAL
   DATA   lWorking, lBtnUp, lBtnDown
   DATA   lBoxSelect
   DATA   hBitmap1, hPalette1
   DATA   hBitmap2, hPalette2
   DATA   hBitmap3, hPalette3
   DATA   hBitmap4, hPalette4

   // bitmap. palette, alpha, nClrBack currently being painted
   // changes with every call to Pain()
   DATA   hBmp, hPal, lAlpha, nClrBack, nTxtW, nBmpMargin READONLY
   //
   DATA   hRgn
   DATA   cResName1, cResName2, cResName3, cResName4
   DATA   cBmpFile1, cBmpFile2, cBmpFile3, cBmpFile4
   DATA   lProcessing AS LOGICAL INIT .F.
   DATA   lBorder AS LOGICAL INIT .T.
   DATA   lRound AS LOGICAL INIT .T.
   DATA   lEllipse AS LOGICAL INIT .F.
   DATA   lBmpTransparent AS LOGICAL INIT .t.

   DATA   oPopup
   DATA   nLayout
   DATA   lMOver // mouse is over it
   DATA   bClrGrad
   DATA   l2007   INIT .F.
   DATA   l2010   INIT .F.
   DATA   lBarBtn INIT .F.
   DATA   aAlpha
   DATA   bAlphaLevel
   DATA   hAlphaLevel
   DATA   lDisColor INIT .T.
   DATA   nClrTextDis
   DATA   nClrBorder INIT nrgb(70,70,70)
   DATA   lFlatStyle INIT .f.
#ifdef THEME
   DATA   lThemed INIT .f.
   DATA   oTheme INIT 0
#endif


   CLASSDATA lRegistered AS LOGICAL
#ifdef THEME
   CLASSDATA lDefaultTheme INIT .F.
#endif


   METHOD New( nTop, nLeft, nWidth, nHeight,;
               cResName1, cResName2, cBmpFile1, cBmpFile2,;
               bAction, oWnd, cMsg, bWhen, lAdjust, lUpdate,;
               cPrompt, oFont, cResName3, cBmpFile3, lBorder, cLayout, ;
               l2007, cResName4, cBmpFile4, lTransparent, cToolTip,;
               lRound, bGradColors, lPixel, lDesign, lFlatStyle, nClrFore, nClrBack ) CONSTRUCTOR

   METHOD NewBar( cResName1, cResName2, cBmpFile1, cBmpFile2,;
                  cMsg, bAction, lGroup, oBar, lAdjust, bWhen,;
                  cToolTip, lPressed, bDrop, cAction, nPos,;
                  cResName3, cBmpFile3, lBorder, cLayout, cResName4, cBmpFile4 ) CONSTRUCTOR

   METHOD ReDefine( nId, cResName1, cResName2, cBmpFile1, cBmpFile2,;
                    cMsg, bAction, oBar, lAdjust, bWhen, lUpdate,;
                    cToolTip, cPrompt, oFont, cResName3,;
                    cBmpFile3, lBorder, cLayout, cResName4, cBmpFile4, lTransparent,;
                    lRound, bGradColors ) CONSTRUCTOR

   METHOD Click()

   METHOD Display() INLINE ::BeginPaint(), ::Paint(), ::EndPaint(), 0

   METHOD Disable() INLINE ::Super:Disable(), ::Refresh()
   METHOD Enable()  INLINE ::Super:Enable(), ::Refresh()

   METHOD End() INLINE ::Destroy()

   METHOD EraseBkGnd( hDC ) INLINE 1

   METHOD FreeBitmaps()

   METHOD GetBmp()  // select the bitmap handle to paint

   METHOD GoUp() INLINE ::lPressed := ::lBtnDown := .F.,;
                        ::Refresh()

   METHOD GoDown() INLINE ::lPressed := ::lBtnDown := .T.,;
                        ::Refresh()

   METHOD ResetBorder() INLINE ::lBorder := .F.,;
                        ::Refresh()

   METHOD cGenPRG()
   METHOD LButtonDown( nRow, nCol )
   METHOD LButtonUp( nRow, nCol )
   METHOD LoadBitmaps( cResName1, cResName2, cBmpFile1, cBmpFile2, cResName3, cBmpFile3, cResName4, cBmpFile4 )

   METHOD GotFocus( hCtlLost )

   METHOD Initiate( hDlg )

   METHOD KeyChar( nKey, nFlags )
   METHOD KeyDown( nKey, nFlags )

   METHOD LostFocus()

   METHOD Paint()

   METHOD PaintBitmap()

   METHOD PaintBorder()

   METHOD PaintCaption()

   METHOD PaintPopupSection()

   METHOD PaintBackGroundAs20072010()

   METHOD PaintBackGroundStandard()
#ifdef THEME
   METHOD PaintBackGroundThemed()
#endif
   METHOD MouseMove( nRow, nCol, nKeyFlags )

   METHOD Destroy()

   METHOD DrawEllipse( hDC, nRGBColor, n )

   METHOD DrawFocusEllipse( hDC )

   METHOD SetFile( cBmpUpFile, cBmpDownFile )

   METHOD Toggle() INLINE ::lBtnDown := ! ::lBtnDown,;
                          ::lPressed := ::lBtnDown,;
                          ::Refresh()

   METHOD HandleEvent( nMsg, nWParam, nLParam )

   METHOD HasAlpha( hBitmap, nBtn ) INLINE ::aAlpha[ MAX( MAX( MIN( nBtn,1 ), MIN( nBtn, 4 ) ), 0 ) ] := HasAlpha( hBitmap )

   METHOD MouseLeave( nRow, nCol, nFlags )

   METHOD ShowPopup()

   METHOD SetColor( nClrText, nClrPane )

   METHOD nAlphaLevel( nLevel ) SETGET

   METHOD aGrad() INLINE If( ::bClrGrad != nil, Eval( ::bClrGrad, ( ::lMOver .OR. ::lPressed ), Self ),;
                         If( ::oWnd:bClrGrad != nil, Eval( ::oWnd:bClrGrad, ::lMOver, Self ), ) )

#ifdef THEME

   METHOD CheckTheme()

   METHOD SetThemed( lOnOff ) INLINE ::lThemed := lOnOff, ::CheckTheme(), ::Refresh()

#endif


ENDCLASS

//----------------------------------------------------------------------------//

METHOD New( nTop, nLeft, nWidth, nHeight,;
            cResName1, cResName2, cBmpFile1, cBmpFile2,;
            bAction, oWnd, cMsg, bWhen, lAdjust, lUpdate,;
            cPrompt, oFont, cResName3, cBmpFile3, lBorder, cLayout, ;
            l2007, cResName4, cBmpFile4, lTransparent, cToolTip, lRound,;
            bGradColors, lPixel, lDesign, lFlatStyle, nClrFore, nClrBack )  CLASS TBtnBmp

   local o

   DEFAULT cMsg := " ", nTop := 0, nLeft := 0, lAdjust := .F.,;
           lUpdate := .F., oWnd := GetWndDefault(), lBorder := .f.,;
           l2007 := .F., cLayout := "TOP", lTransparent := .F., lRound := .T.,;
           lPixel := .T., lDesign := .F., lFlatStyle := .f.

   ::nStyle    = nOR( WS_CHILD, WS_VISIBLE,; // WS_CLIPSIBLINGS
                      If( lBorder, If( l2007 .or. lFlatStyle , 0, WS_BORDER ), 0 ),;
                      If( lBorder .and. ;
                      ! Upper( oWnd:ClassName() ) $ "TBAR;TOUTLOOK;TXBROWSE", WS_TABSTOP, 0 ),;
                      If( ( ! lBorder ) .and. oWnd:IsKindOf( "TDIALOG" ), WS_TABSTOP, 0 ) )

   ::nId       = ::GetNewId()
   ::oWnd      = oWnd
   ::bAction   = bAction
   ::cMsg      = cMsg
   ::nTop      = nTop
   ::nLeft     = nLeft
   ::nLayout   = AScan( aLayouts, cLayout )

   o  := IfNil( oFont, oWnd:oFont )
   if Empty( nHeight )
      if Empty( o ) .or. Empty( cPrompt )
         nHeight  := If( Empty( nWidth ), 40, Max( 40, nWidth ) )
      else
         if Empty( o:nEscapement )
            nHeight  = FontHeight( oWnd, IfNil( oFont, oWnd:oFont ) ) * 2
         else
            nHeight  = oWnd:GetWidth( XEval( cPrompt, Self ) + "W", IfNil( oFont, oWnd:oFont ) )
         endif
      endif
      if Empty( oWnd:hWnd ) .and. oWnd:IsKindOf( "TDIALOG" ) .and. !oWnd:lTruePixel
         nHeight  /= 2
      endif
      if ! ( Empty( cBmpFile1 ) .and. Empty( cResName1 ) ) .and. ;
         ( ::nLayOut == LAYOUT_TOP .or. ::nLayOut == LAYOUT_BOTTOM )
         nHeight   *= 2
      endif
   endif

   if Empty( nWidth ) .or. nWidth < 5
      if Empty( o ) .or. Empty( cPrompt )
         nWidth   = nHeight
      else
         if Empty( o:nEscapement )
            nWidth   = oWnd:GetWidth( XEval( cPrompt, Self ) + "W", IfNil( oFont, oWnd:oFont ) )
         else
            nWidth   = FontHeight( oWnd, IfNil( oFont, oWnd:oFont ) ) * 2
         endif
         if Empty( oWnd:hWnd ) .and. oWnd:IsKindOf( "TDIALOG" ) .and. !oWnd:lTruePixel
            nWidth  /= 2
         endif
         if ! ( Empty( cBmpFile1 ) .and. Empty( cResName1 ) ) .and. ;
            ( ::nLayOut == LAYOUT_LEFT .or. ::nLayOut == LAYOUT_RIGHT )
            nWidth   += nHeight + 4
         endif
      endif
   endif

   ::nBottom   = nTop + nHeight - 1
   ::nRight    = nLeft + nWidth - 1

   ::lPressed  = .F.
   ::lWorking  = .F.
   ::lAdjust   = lAdjust
   ::lDrag     = lDesign
   ::lCaptured = .F.
   ::bWhen     = bWhen
   ::nClrText  = IfNil( nClrFore, ::oWnd:nClrText )
   ::nClrPane  = IfNil( nClrBack, GetSysColor( COLOR_BTNFACE ) )
   ::lUpdate   = lUpdate
   ::l97Look   = !lBorder
   ::lBorder   = lBorder
   ::lFlatStyle = lFlatStyle
   ::lBtnDown  = .F.
//   ::nLayout   = AScan( aLayouts, cLayout )
   ::lRound    = lRound

   ::lTransparent = lTransparent

   ::cToolTip = cToolTip

   ::lBoxSelect = .T.

   ::aAlpha    = { .F., .F., .F., .F. } //for all possible bitmaps

   ::hAlphaLevel = 255

   ::hBitmap1  = 0
   ::hPalette1 = 0
   ::hBitmap2  = 0
   ::hPalette2 = 0
   ::hBitmap3  = 0
   ::hPalette3 = 0
   ::hBitmap4  = 0
   ::hPalette4 = 0
#ifdef THEME
   ::lThemed   = ::lDefaultTheme
#endif
   ::cCaption  = XEval( cPrompt )
   if ValType( cPrompt ) == 'B'
      ::bSetGet = cPrompt
   endif
   ::SetFont( oFont )
   ::nDlgCode  = If( ::oWnd:IsKindOf( "TBAR" ), nil, DLGC_WANTALLKEYS )
   ::lMOver    = .F.
   ::l2007     = l2007
   ::l2010     = l2007

   ::nClrTextDis = ::nClrText

   ::Register( nOR( CS_VREDRAW, CS_HREDRAW ) )

   if ! Empty( oWnd:hWnd )
      ::Create()
      ::GetFont()
      ::SetColor( If( ValType( ::nClrText ) == "B", Eval( ::nClrText, ::lMOver ), ::nClrText ), ::nClrPane )
      oWnd:AddControl( Self )
   else
      oWnd:DefControl( Self )
   endif

   if Empty( bGradColors )
      ::bClrGrad = ::oWnd:bClrGrad
   else
      ::bClrGrad = bGradColors
   endif

   if l2007
      DEFAULT ::bClrGrad := { | lInvert | If( lInvert, ;
         { { 1/3, nRGB( 255, 253, 222 ), nRGB( 255, 231, 151 ) }, ;
           { 2/3, nRGB( 255, 215,  84 ), nRGB( 255, 233, 162 ) }  ;
         }, ;
         { { 1/2, nRGB( 219, 230, 244 ), nRGB( 207-50, 221-25, 255 ) }, ;
           { 1/2, nRGB( 201-50, 217-25, 255 ), nRGB( 231, 242, 255 ) }  ;
         } ) }
   endif

   ::LoadBitmaps( cResName1, cResName2, cBmpFile1, cBmpFile2,;
                  cResName3, cBmpFile3, cResName4, cBmpFile4  )

   if Empty( nWidth ) .and. Empty( nHeight )
      // ::SetPos( ::nTop, ::nLeft )
      // ::SetSize( nBmpWidth( ::hBitmap1 ), nBmpHeight( ::hBitmap1 ), .T. )
      ::nWidth = nBmpWidth( ::hBitmap1 ) + 2
      ::nHeight = nBmpHeight( ::hBitmap1 ) + 2
   endif

   if lDesign
      ::CheckDots()
   endif

#ifdef THEME
   ::oTheme       := 0
   ::CheckTheme()
#endif

return Self

//----------------------------------------------------------------------------//

METHOD NewBar( cResName1, cResName2, cBmpFile1, cBmpFile2, cMsg, bAction,;
               lGroup, oBar, lAdjust, bWhen, cToolTip, lPressed,;
               bDrop, cAction, nPos, cPrompt, oFont, cResName3, cBmpFile3,;
               lBorder, oPopup, cLayout, cResName4, cBmpFile4, lTransparent) CLASS TBtnBmp

   local l3D := .f.

   DEFAULT cMsg := "", lAdjust := .F., lPressed := .F., lBorder := .T.,; //ojo
           cLayout := "TOP", lTransparent := .F.

   if oBar:IsKindOf( "TBAR" ) .and. ( oBar:l2007 .or. oBar:l2010 .or. oBar:l2013 )
      ::nStyle    = nOR( WS_CHILD, WS_VISIBLE )
      ::l2007     = oBar:l2007
      ::l2010     = oBar:l2010 .or. oBar:l2013
      l3D         = .f.
   else
      if oBar:IsKindOf( 'TBAR' ) .and. oBar:l97Look != nil
         lBorder  = ! oBar:l97Look
      endif
      l3D         = oBar:l3D
      ::nStyle    = nOR( If( lBorder, WS_BORDER, 0 ), WS_CHILD, WS_VISIBLE )
   endif

   ::l97Look   = !lBorder
   ::nId       = ::GetNewId()
   ::oWnd      = oBar
   ::bAction   = bAction
   ::cMsg      = cMsg
   ::nTop      = oBar:GetBtnTop( lGroup, nPos )
   ::nLeft     = oBar:GetBtnLeft( lGroup, nPos )
/*
   ::nBottom   = ::nTop + oBar:nBtnHeight + 1 - If( oBar:l3D .and. !oBar:l2007, 7, 0 )
   ::nRight    = ::nLeft + oBar:nBtnWidth - If( oBar:l3D .and. !oBar:l2007, 2, 0 ) + ;
                 If( oPopup != nil, 13, 0 )
*/
   ::nBottom   = ::nTop + oBar:nBtnHeight + 1 - If( l3D, 7, 0 )
   ::nRight    = ::nLeft + oBar:nBtnWidth - If( l3D, 2, 0 ) + ;
                 If( oPopup != nil, 13, 0 )
   ::lPressed  = lPressed
   ::lCaptured = .F.
   ::lWorking  = .F.
   ::lDrag     = .F.
   ::lBtnDown  = lPressed
   ::lAdjust   = lAdjust
   ::lGroup    = lGroup
   ::bWhen     = bWhen
   ::nClrText  = ::oWnd:nClrText
   ::nClrPane  = GetSysColor( COLOR_BTNFACE )
   ::oCursor   = oBar:oCursor
   ::cToolTip  = cToolTip
   ::bDropOver = bDrop
   ::cResName1 = cResName1
   ::cResName2 = cResName2
   ::cBmpFile1 = cBmpFile1
   ::cBmpFile2 = cBmpFile2
   ::cAction   = cAction
   ::cCaption  = XEval( cPrompt )
   if ValType( cPrompt ) == 'B'
      ::bSetGet = cPrompt
   endif
   ::SetFont( oFont )
   ::lBorder   = lBorder

   ::aAlpha    = { .F., .F., .F., .F. } // for all possible bitmaps

   ::lTransparent = lTransparent

   ::lBoxSelect = .T.

   ::nLayout   = AScan( aLayouts, cLayout )
   ::hBitmap1  = 0
   ::hPalette1 = 0
   ::hBitmap2  = 0
   ::hPalette2 = 0
   ::hBitmap3  = 0
   ::hPalette3 = 0
   ::hBitmap4  = 0
   ::hPalette4 = 0

   ::oPopup    = oPopup
   ::nDlgCode  = If( Upper( ::oWnd:ClassName() ) == "TBAR", nil, DLGC_WANTALLKEYS )
   ::lMOver    = .F.
   ::lBarBtn   = .T.

   ::nClrTextDis = ::nClrText

   ::Register( nOR( CS_VREDRAW, CS_HREDRAW ) )

   if ! Empty( ::oWnd:hWnd ) // 2015-04-07
      ::Create()
   endif

   oBar:Add( Self, nPos )
   ::SetColor( If( ValType( ::nClrText ) == "B", Eval( ::nClrText, ::lMOver ), ::nClrText ), ::nClrPane )

   ::LoadBitmaps( cResName1, cResName2, cBmpFile1, cBmpFile2,;
                  cResName3, cBmpFile3, cResName4, cBmpFile4 )

   ::bClrGrad = nil

   if bWhen != nil .and. ! ::lWhen()
      ::Disable()
   endif

#ifdef THEME
   ::oTheme       := 0
   ::CheckTheme()
#endif

return Self

//----------------------------------------------------------------------------//

METHOD ReDefine( nId, cResName1, cResName2, cBmpFile1, cBmpFile2, cMsg,;
                 bAction, oBar, lAdjust, bWhen, lUpdate, cToolTip,;
                 cPrompt, oFont, cResName3, cBmpFile3, lBorder, cLayout, ;
                 l2007, cResName4, cBmpFile4, lTransparent, lRound, bGradColors ) CLASS TBtnBmp

   DEFAULT cMsg := "", lAdjust := .F., lUpdate := .F., lBorder := .T.,;
           cLayout := "TOP", l2007 := .F., oBar := GetWndDefault(), lRound := .F.

   ::l97Look   = ! lBorder
   ::nId       = nId
   ::oWnd      = oBar
   ::bAction   = bAction
   ::cMsg      = cMsg
   ::lPressed  = .F.
   ::lCaptured = .F.
   ::lWorking  = .F.
   ::lDrag     = .F.
   ::lAdjust   = lAdjust
   ::bWhen     = bWhen
   ::nClrPane  = GetSysColor( COLOR_BTNFACE )
   ::lUpdate   = lUpdate
   ::cToolTip  = cToolTip
   ::cCaption  = XEval( cPrompt )
   if ValType( cPrompt ) == 'B'
      ::bSetGet = cPrompt
   endif
   ::SetFont( oFont )
   ::lBorder   = lBorder
   ::lBtnDown  = .F.
   ::nLayout   = AScan( aLayouts, cLayout )
   ::nDlgCode  = DLGC_WANTALLKEYS
   ::lMOver    = .F.

   ::aAlpha    = {.F.,.F.,.F.,.F.} //for all possible bitmaps

   ::lTransparent = lTransparent

   ::lBoxSelect = .T.

   ::hAlphaLevel = 255

   ::hBitmap1  = 0
   ::hPalette1 = 0
   ::hBitmap2  = 0
   ::hPalette2 = 0
   ::hBitmap3  = 0
   ::hPalette3 = 0
   ::hBitmap4  = 0
   ::hPalette4 = 0
   ::lBarBtn   = .F.
   ::l2007     = l2007
   ::l2010     = l2007
   ::lRound    = lRound
#ifdef THEME
   ::lThemed   = ::lDefaultTheme
#endif

   ::nClrTextDis = ::nClrText

   ::Register( nOR( CS_VREDRAW, CS_HREDRAW ) )

   oBar:DefControl( Self )

   if Empty( bGradColors )
      ::bClrGrad = ::oWnd:bClrGrad
   else
      ::bClrGrad = bGradColors
   endif

   if ( ! ::lBarBtn ) .and. l2007
      DEFAULT ::bClrGrad := { | lInvert | If( lInvert, ;
         { { 1/3, nRGB( 255, 253, 222 ), nRGB( 255, 231, 151 ) }, ;
           { 2/3, nRGB( 255, 215,  84 ), nRGB( 255, 233, 162 ) }  ;
         }, ;
         { { 1/2, nRGB( 219, 230, 244 ), nRGB( 207-50, 221-25, 255 ) }, ;
           { 1/2, nRGB( 201-50, 217-25, 255 ), nRGB( 231, 242, 255 ) }  ;
         } ) }
   endif

   ::LoadBitmaps( cResName1, cResName2, cBmpFile1, cBmpFile2,;
                  cResName3, cBmpFile3, cResName4, cBmpFile4 )

#ifdef THEME
   ::oTheme       := 0
   ::CheckTheme()
#endif

return Self

//----------------------------------------------------------------------------//

METHOD Click() CLASS TBtnBmp

   if ::bWhen != NIL
      if ! Eval( ::bWhen )
         MsgBeep()
         return NIL
      endif
   endif

   if ! ::lProcessing // .and. ! ::lPressed
      ::lProcessing = .T.

      if ::bAction != nil
         Eval( ::bAction, Self )
      endif

      ::Super:Click()         // keep it here, the latest!
      ::lProcessing = .F.
   endif

return nil

//----------------------------------------------------------------------------//

METHOD GetBmp() CLASS TBtnBmp

   local nBtn

   nBtn     = If( ::lPressed, If( Empty( ::hBitmap2 ), If( ::lMOver .and. ;
                  ! Empty( ::hBitmap4 ), 4, 1 ), 2 ),;
                  If( ! IsWindowEnabled( ::hWnd ) .and. ! Empty( ::hBitmap3 ),;
                  3, If( ::lMOver .and. ! Empty( ::hBitmap4 ), 4, 1 ) ) )

   ::hBmp   = { ::hBitmap1,  ::hBitmap2,  ::hBitmap3,  ::hBitmap4  }[ nBtn ]
   ::hPal   = { ::hPalette1, ::hPalette2, ::hPalette3, ::hPalette4 }[ nBtn ]
   ::lAlpha = ::aAlpha[ nBtn ]
   ::nBmpMargin = 0
   ::nTxtW  = 0

   if SetAlpha() .and. ::lAlpha
      ::nAlphaLevel()
   endif

return nil

//----------------------------------------------------------------------------//

METHOD GotFocus( hCtlLost ) CLASS TBtnBmp

   local nWidth, hPen, hDC, hOldBrush
   local nAdj := 0

   if lAnd( GetWindowLong( ::hWnd, GWL_STYLE ), WS_TABSTOP )
      if ( nWidth := ::nWidth() ) > NO_FOCUSWIDTH
         if ::lFlatStyle
            ::Refresh()
         else
            if ::lEllipse
               ::DrawFocusEllipse( ::GetDC() )
            else
               nAdj = If( ::l2007 .or. ::l2010, 2, 0 )

               RoundBox(::GetDC(), 3,3  , nWidth-4, ::nHeight()-3, 6, 6, nrgb(200,216,231),3 )
               RoundBox( ::GetDC(), 3,3  , nWidth-4, ::nHeight()-3, 6, 6, nrgb(163,196,227),2 )
               RoundBox( ::GetDC(), 3,3  , nWidth-4, ::nHeight()-3, 6, 6, nrgb(103,151,197),1 )

             //  DrawFocusRect( ::GetDC(), 2, 2, ::nHeight() - 4 + nAdj, nWidth - 4 + nAdj )
            endif
            ::ReleaseDC()
         endif
      endif
   endif

return ::Super:GotFocus()

//----------------------------------------------------------------------------//

METHOD Initiate( hDlg ) CLASS TBtnBmp

   local uValue
   local nOldStyle := ;
   SetWindowLong( ::hWnd, GWL_EXSTYLE,;
                  nXor( GetWindowLong( ::hWnd, GWL_EXSTYLE ), WS_EX_CLIENTEDGE ) )

//   MsgInfo( GetWindowLong( ::hWnd, GWL_EXSTYLE ) == nOldStyle )

   SetWindowPos( ::hWnd, 0, 0, 0, 0,;
                 nOr( SWP_NOMOVE, SWP_NOSIZE, SWP_FRAMECHANGED ), 1 )

   ::SetColor( If( ValType( ::nClrText ) == "B", Eval( ::nClrText, ::lMOver ),;
               ::nClrText ), ::nClrPane )

   uValue = ::Super:Initiate( hDlg )

   DEFAULT ::cCaption := ::GetText()   //GetWindowText( ::hWnd )

return uValue

//----------------------------------------------------------------------------//

METHOD KeyChar( nKey, nFlags ) CLASS TBtnBmp

   if nKey == VK_RETURN .or. nKey == VK_SPACE
      ::lPressed = .T.
      ::Refresh()
   else
      return ::Super:KeyChar( nKey, nFlags )
   endif

return nil

//----------------------------------------------------------------------------//

METHOD nAlphaLevel( uNew ) CLASS TBtnBmp

   if uNew != NIL
      ::hAlphaLevel := uNew
   else
      if ::bAlphaLevel != NIL
         ::hAlphaLevel = eval( ::bAlphaLevel, Self )
      endif
   endif

return ::hAlphaLevel

//----------------------------------------------------------------------------//

METHOD LostFocus() CLASS TBtnBmp

   local nWidth, nAdj

   if ::l97Look .and. ::lBorder
      ReleaseCapture()
      ::lBorder := .F.
      ::Refresh()
   endif

   if lAnd( GetWindowLong( ::hWnd, GWL_STYLE ), WS_TABSTOP )
      if ( nWidth := ::nWidth() ) > NO_FOCUSWIDTH
         nAdj = If( ::l2007 .or. ::l2010, 2, 0 )
         if ! ::lEllipse .and. ! ::lFlatStyle
          //  DrawFocusRect( ::GetDC(), 2, 2, ::nHeight() - 4 + nAdj, nWidth - 4 + nAdj )
          //  ::ReleaseDC()
         endif
      endif
      ::Refresh()
   endif

return ::Super:LostFocus()

//----------------------------------------------------------------------------//

METHOD cGenPRG() CLASS TBtnBmp

   local cPrg := ""

   cPrg += CRLF + CRLF + "   DEFINE BTNBMP OF oBar " + ;
              'ACTION MsgInfo( "Not defined yet" )'

return cPrg

//----------------------------------------------------------------------------//

METHOD LButtonDown( nRow, nCol ) CLASS TBtnBmp

   if ::lDrag .or. ! Empty( ::oDragCursor )
      return ::Super:LButtonDown( nRow, nCol )
   endif

   ::lWorking = .T.
   ::lBtnUp   = .F.

   SetFocus( ::hWnd )    // To let the main window child control
   SysRefresh()          // process its valid

   if GetFocus() == ::hWnd
      ::lCaptured = .T.
      ::lPressed  = .T.
      ::Capture()
      ::Refresh() // .F.
   endif

   ::lWorking = .F.

   if ::lBtnUp
      ::LButtonUp( nRow, nCol )
      ::lBtnUp = .F.
   endif

return 0

//----------------------------------------------------------------------------//

METHOD LButtonUp( nRow, nCol )  CLASS TBtnBmp

   local oWnd
   local lClick := IsOverWnd( ::hWnd, nRow, nCol )

   if ::lDrag .or. ! Empty( ::oDragCursor )
      return ::Super:LButtonUp( nRow, nCol )
   endif

   if ::bLButtonUp != nil
      Eval( ::bLButtonUp, nRow, nCol)
   endif

   ::lBtnUp  = .T.

   if ! ::lWorking
      if ::lCaptured
         ::lCaptured = .F.
         ReleaseCapture()
         if ! ::lPressed
            if ::lBtnDown
               ::lPressed = .T.
               ::Refresh()
            endif
         else
            if ! ::lBtnDown
               ::lPressed = .F.
               ::Refresh()
            endif
         endif
         if lClick
            if ::oPopup != nil
               if nCol >= ::nWidth() - 13
                  if ::oWnd:oWnd != nil .and. Upper( ::oWnd:oWnd:Classname() ) == "TBAR"
                     oWnd := ::oWnd:oWnd
                  else
                     oWnd := ::oWnd
                  endif
                  oWnd:NcMouseMove() // close the tooltip
                  oWnd:oPopup = If( ValType( ::oPopup ) == 'B', Eval( ::oPopUp, Self ), ::oPopUp )
//                  ::oPopup:Activate( ::nTop + ::nHeight(), ::nLeft, oWnd, .F. )

                  oWnd:oPopup:Activate( ::nTop + ::nHeight(), Max( ::nLeft, 1 ), oWnd, .F. )
                  if ValType( ::oPopUp ) == 'B'
                     oWnd:oPopUp:End()
                  endif
                  oWnd:oPopup = nil
                  ::Refresh()
               else
                  ::Click()
               endif
            else
               ::Click()
            endif
         endif
      endif
   endif

return 0

//----------------------------------------------------------------------------//

METHOD Destroy() CLASS TBtnBmp

   ::FreeBitmaps()

   if ValType( ::oPopUp ) == 'O'
      ::oPopup:End()
   endif

   if ! Empty( ::hRgn )
      DeleteObject( ::hRgn )
   endif

#ifdef THEME
   if ::oTheme != 0
      C5_CloseThemeData( ::oTheme )
   endif
#endif

return ::Super:Destroy()

//----------------------------------------------------------------------------//

METHOD DrawEllipse( hDC, nRGBColor, n ) CLASS TBtnBmp

   local hOldBrush := SelectObject( hDC, GetStockObject( NULL_BRUSH ) )
   local hPen := CreatePen( hDC, 1, nRGBColor )

   DEFAULT n := 0

   Ellipse( hDC, n, n, ::nWidth - 1 - n, ::nHeight - 1 - n, hPen )

   SelectObject( ::hDC, hOldBrush )
   DeleteObject( hPen )

return nil

//----------------------------------------------------------------------------//

METHOD DrawFocusEllipse( hDC ) CLASS TBtnBmp

   local nPoints := 1.83 * SQRT( ( ( ::nWidth / 2 ) * ( ::nWidth / 2 ) + ;
                    ( ::nHeight / 2 ) * ( ::nHeight / 2 ) ) / 2 )

   DrawFocusEllipse( ::hWnd, hDC, 10, nPoints )

return nil

//----------------------------------------------------------------------------//

METHOD SetFile( cBmpUpFile, cBmpDownFile ) CLASS TBtnBmp

   ::FreeBitmaps()
   ::LoadBitmaps( nil, nil, cBmpUpFile, cBmpDownFile )
   ::Refresh()

return nil

//----------------------------------------------------------------------------//

METHOD FreeBitmaps() CLASS TBtnBmp

   if ::hBitmap1 != 0
      PalBmpFree( ::hBitmap1, ::hPalette1 )
   endif

   if ::hBitmap2 != 0
      PalBmpFree( ::hBitmap2, ::hPalette2 )
   endif

   if ::hBitmap3 != 0
      PalBmpFree( ::hBitmap3, ::hPalette3 )
   endif

   if ::hBitmap4 != 0
      PalBmpFree( ::hBitmap4, ::hPalette4 )
   endif

   ::hBitmap1  = 0
   ::hPalette1 = 0
   ::hBitmap2  = 0
   ::hPalette2 = 0
   ::hBitmap3  = 0
   ::hPalette3 = 0
   ::hBitmap4  = 0
   ::hPalette4 = 0

   afill( ::aAlpha, .F. )

return nil

//----------------------------------------------------------------------------//

METHOD LoadBitmaps( cResName1, cResName2, cBmpFile1, cBmpFile2,;
                    cResName3, cBmpFile3, cResName4, cBmpFile4 ) CLASS TBtnBmp

   local aBmpPal
   local cSrc

   if ! Empty( cSrc := IfNil( cResName1, cBmpFile1 ) )
      aBmpPal        = ::ReadPalBmpEx( cSrc )
      ::hBitmap1     = aBmpPal[ 1 ]
      ::hPalette1    = aBmpPal[ 2 ]
      ::aAlpha[ 1 ]  = aBmpPal[ 5 ]
      ::cBmpFile1    = If( aBmpPal[ 7 ], nil, aBmpPal[ 6 ] )
      ::cResName1    = If( aBmpPal[ 7 ], aBmpPal[ 6 ], nil )
   endif

   if ! Empty( cSrc := IfNil( cResName2, cBmpFile2 ) )
      aBmpPal        = ::ReadPalBmpEx( cSrc )
      ::hBitmap2     = aBmpPal[ 1 ]
      ::hPalette2    = aBmpPal[ 2 ]
      ::aAlpha[ 2 ]  = aBmpPal[ 5 ]
      ::cBmpFile2    = If( aBmpPal[ 7 ], nil, aBmpPal[ 6 ] )
      ::cResName2    = If( aBmpPal[ 7 ], aBmpPal[ 6 ], nil )
   endif

   if ! Empty( cSrc := IfNil( cResName3, cBmpFile3 ) )
      aBmpPal        = ::ReadPalBmpEx( cSrc )
      ::hBitmap3     = aBmpPal[ 1 ]
      ::hPalette3    = aBmpPal[ 2 ]
      ::aAlpha[ 3 ]  = aBmpPal[ 5 ]
      ::cBmpFile3    = If( aBmpPal[ 7 ], nil, aBmpPal[ 6 ] )
      ::cResName3    = If( aBmpPal[ 7 ], aBmpPal[ 6 ], nil )
   endif

   if ! Empty( cSrc := IfNil( cResName4, cBmpFile4 ) )
      aBmpPal        = ::ReadPalBmpEx( cSrc )
      ::hBitmap4     = aBmpPal[ 1 ]
      ::hPalette4    = aBmpPal[ 2 ]
      ::aAlpha[ 4 ]  = aBmpPal[ 5 ]
      ::cBmpFile4    = If( aBmpPal[ 7 ], nil, aBmpPal[ 6 ] )
      ::cResName4    = If( aBmpPal[ 7 ], aBmpPal[ 6 ], nil )
   endif

return nil

//----------------------------------------------------------------------------//

METHOD MouseMove( nRow, nCol, nKeyFlags ) CLASS TBtnBmp

   if ! ::lMOver
      ::lMOver = .T.
      ::Refresh()
   endif

   if ::lDrag .or. ! Empty( ::oDragCursor )
      return ::Super:MouseMove( nRow, nCol, nKeyFlags )
   endif

   ::Super:MouseMove( nRow, nCol, nKeyFlags )

   if ! ( ::l2007 .or. ::l2010 )
      if IsOverWnd( ::hWnd, nRow, nCol )
         if !::lCaptured
            if ::l97Look
               ::Capture()
               if ! ::lBorder
                  ::lBorder = .T.
                  ::Refresh()
               endif
            endif
         else
            if ! ::lPressed
               ::lPressed = .T.
               ::Refresh()
            endif
         endif
      else
         if ! ::lCaptured
            if ::l97Look
               ReleaseCapture()
               if ::lBorder
                  ::lBorder = .F.
                  ::Refresh()
               endif
            endif
         else
            if ::lPressed
               ::lBorder  =  ! ::l97Look
               ::lPressed = .F.
               ::Refresh()
            endif
         endif
      endif
   endif

   ::oWnd:SetMsg( ::cMsg )

   TrackMouseEvent( ::hWnd, TME_LEAVE )

return 0

//----------------------------------------------------------------------------//

METHOD PaintBackGroundAs20072010() CLASS TBtnBmp

   local nAdjustBorder, aGrad

   ::nClrBack   := nil

   if ValType( aGrad := ::aGrad() ) == 'N'
      aGrad    := {{ 1, aGrad, aGrad }}
   endif

   if ::lBarBtn
      ::lRound = .F.
   endif

   if ::l2007 .or. ::l2010

      if ! ::lBarBtn
         if Empty( ::hRgn ) .and. ::lEllipse
            ::hRgn := CreateEllipticRgnIndirect( GetClientRect( ::hWnd ) )
            SetWindowRgn( ::hWnd, ::hRgn )
         endif

         if Empty( ::hRgn ) .and. ::lRound
            ::hRgn := CreateRoundRectRgn( GetClientRect( ::hWnd ), 6, 6 )
            SetWindowRgn( ::hWnd, ::hRgn )
         endif

         nAdjustBorder = If( ::lBorder, If( ::lBarBtn, 0, 3 ), 0 )

         if aGrad != nil
            GradientFill( ::hDC, 0,0, ::nHeight, ::nWidth, aGrad )
         endif

         if ::lBorder
            do case
               case ::lEllipse
                    ::DrawEllipse( ::hDC, RGB( 141, 178, 227 ), 0 )
                    ::DrawEllipse( ::hDC, RGB( 237, 242, 248 ), 1 )

                    if ::lFocused
                       ::DrawFocusEllipse( ::hDC )
                    endif

               case ::lRound

                   RoundBox( ::hDC, 0, 0, ::nWidth-1, ::nHeight-1, 6, 6, ::nClrBorder,2 )
                   RoundBox( ::hDC, 1,1  , ::nWidth-2, ::nHeight-2, 6, 6, nrgb(190,190,190),1 )

                   // RoundBox( ::hDC, 1, 1, ::nWidth, ::nHeight, 6, 6, RGB( 237, 242, 248 ) )
                   // RoundBox( ::hDC, 0, 0, ::nWidth - 1, ::nHeight, 6, 6, RGB( 141, 178, 227 ), 1 )

               otherwise
                    Rectangle( ::hDC, 0, 0, ::nHeight, ::nWidth )
                    if aGrad != nil
                       GradientFill( ::hDC, 1, 1, ::nHeight - 2, ::nWidth - 1, aGrad )
                    endif
            endcase
         endif
      else
         if aGrad != nil
            GradientFill( ::hDC, 0, 0, ::nHeight, ::nWidth, aGrad )
         endif
      endif
   endif

return nil

//----------------------------------------------------------------------------//

METHOD PaintBackGroundStandard() CLASS TBtnBmp

   local x, y, hBrush, aGrad

   ::nClrBack   := nil

   if ::lTransparent
      x  := -::nLeft - If( ::lBorder, 1, 0 )
      y  := -::nTop  - If( ::lBorder, 1, 0 )
      if ::lBarBtn .and. ::oWnd:lTransparent
         x  -= ::oWnd:nLeft
         y  -= ::oWnd:nTop
         hBrush   := ::oWnd:oWnd:oBrush:hBrush
      else
         hBrush   := ::oWnd:oBrush:hBrush
      endif

      SetBrushOrgEx( ::hDC, x, y )
      FillRect( ::hDC, GetClientRect( ::hWnd ), hBrush )
   else
      if Empty( ::bClrGrad )
         FillRect( ::hDC, GetClientRect( ::hWnd ), ::oBrush:hBrush )
         if ! Empty( ::oBrush:nRGBColor )
            ::nClrBack   := ::oBrush:nRGBColor
         endif
      else
         if ( aGrad := ::aGrad() ) != nil
            if ValType( aGrad ) == 'N'
               aGrad    := {{ 1, aGrad, aGrad }}
            endif
            GradientFill( ::hDC, 0, 0, ::nHeight, ::nWidth, aGrad )
         endif
      endif
   endif

#ifdef THEME

   if ::lThemed .and. .not. ::lTransparent
      ::PaintBackGroundThemed()
   endif

#endif

return nil

//----------------------------------------------------------------------------//

#ifdef THEME

METHOD PaintBackGroundThemed() CLASS TBtnBmp

   local lPaint := .t.
   local nState, aRect

   if .not. ::lBorder
      lPaint := ::lMOver .or. ::lPressed
   endif

   if lPaint
      if ::oTheme!=0
         if ::lActive
            if ::lMOver
               if ::lPressed
                  C5_DrawThemeBackground(::oTheme,::hDC, BP_PUSHBUTTON,PBS_PRESSED,GetClientRect( ::hWnd ),)
               else
                  C5_DrawThemeBackground(::oTheme,::hDC, BP_PUSHBUTTON,PBS_HOT,GetClientRect( ::hWnd ),)
               endif
            else
               if ::lFocused
                  C5_DrawThemeBackground(::oTheme,::hDC, BP_PUSHBUTTON,PBS_DEFAULTED,GetClientRect( ::hWnd ),)
               else
                  C5_DrawThemeBackground(::oTheme,::hDC, BP_PUSHBUTTON,PBS_NORMAL,GetClientRect( ::hWnd ),)
               endif
            endif
         else
            C5_DrawThemeBackground(::oTheme,::hDC, BP_PUSHBUTTON,PBS_DISABLED,GetClientRect( ::hWnd ),)
         endif
      else
         nState := DFCS_BUTTONPUSH
         if ::lActive
            if ::lMOver
               if ::lPressed
                  nState := nOR( nState, DFCS_PUSHED )
               else
                  nState := nOR( nState, DFCS_HOT )
               endif
            endif
         else
            nState := nOR( nState, DFCS_INACTIVE )
         endif
         aRect := GetClientRect( ::hWnd )
         if ::lFocused .and. ::WinStyle( WS_TABSTOP )
            aRect[1] += 1
            aRect[2] += 1
            aRect[3] -= 1
            aRect[4] -= 1
         endif
         DrawFrameControl( ::hDC, aRect, DFC_BUTTON, nState )
      endif
   endif

return nil

#endif

//----------------------------------------------------------------------------//

METHOD PaintBitmap() CLASS TBtnBmp

   local oBtnRect
   local n, nTextWidth := 0, nTextHeight := 0, cToken, cCaption
   local hBmp, r, h, nBmpHeight, nBmpWidth, nMargin
   local lGray    := ( ! ::IsEnabled() .and. Empty( ::hBitmap3 ) )
   local aBmpRect, uResize
   local lBarButton  := ::oWnd:IsKindOf( "TBAR" ) // NOTE: ::lBarBtn can be true when parent is TOutlook also

   if Empty( ::hBmp )
      return nil
   endif

   if lBarButton .and. ::oWnd:lLegacyLook .and. !::lAlpha .and. ( Empty( ::cCaption ) .or. ::cCaption == "..." ) .and. ;
      ! Empty( ::nClrBack ) .and. ! ::lAdjust .and. ::nWidth <= 36 .and. ::nHeight <= 36 .and. ;
      nBmpWidth( ::hBmp ) <= 40 .and. nBmpHeight( ::hBmp ) <= 40

      // For some legacy bars this still looks better. Bitmaps are not resized

      PalBtnPaint( ::hWnd, if( ::lMOver .and. ! Empty( ::hBitmap4 ), ::hBitmap4, ::hBitmap1 ),;
          if( ::lMOver .and. !Empty( ::hBitmap4 ), ::hPalette4, ::hPalette1 ),;
          if ( ::lAdjust .and. empty( ::hBitmap2 ), ::hBitmap1,::hBitmap2 ),;
          if ( ::lAdjust .and. empty( ::hBitmap2 ), ::hPalette1,::hPalette2),;
          ::hBitmap3, ::hPalette3, ::lPressed, ::lAdjust, ::lBorder,;
          ::oPopup != nil,;
          ::nClrPane, if ( ::cCaption == "...", ::cCaption,) , ::nLayout,;
          If( ::oFont != nil, ::oFont:hFont, 0 ),;
          If( ValType( ::nClrText ) == "B", Eval( ::nClrText, ::lMOver ), ::nClrText ), ::hDC,;
          Upper( ::oWnd:ClassName() ) != "TBAR" )

      return nil
   endif
   //

   oBtnRect       = TRect():New( 0, 0, ::nHeight, ::nWidth - If( ::oPopUp == nil, 0, POPWIDTH ) )
   if ::lAdjust
      aBmpRect    = oBtnRect:aRect
      AAdd( aBmpRect, 1 )  // 1 = Stretch
      uResize     = .t.
   else
      aBmpRect    = IfNil( ::aBmpRect, If( lBarButton, ::oWnd:aBmpRect, nil ) )
   endif

   nBmpWidth      = nBmpWidth(  ::hBmp )
   nBmpHeight     = nBmpHeight( ::hBmp )

   if nBmpWidth > oBtnRect:nWidth .or. nBmpHeight > oBtnRect:nHeight
      r           := Min( oBtnRect:nWidth / nBmpWidth, oBtnRect:nHeight / nBmpHeight)
      nBmpWidth   := Int( nBmpWidth  * r )
      nBmpHeight  := Int( nBmpHeight * r )
   endif

   if aBmpRect == nil
      if ::nLayOut == LAYOUT_CENTER .or. Empty( ::cCaption )
         aBmpRect := oBtnRect:aRect
      elseif ::nLayOut == LAYOUT_LEFT .or. ::nLayOut == LAYOUT_RIGHT
         if ! Empty( ::cCaption )
            cCaption       = AllTrim( ::cCaption )
            if Empty( ::oFont:nEscapement )
               nTextWidth     = 0
               AEval( HB_ATokens( CharRepl( CRLF + Chr( 9 ), cCaption, Space( 3 ), .t. ) ), ;
                      { |c| nTextWidth := Max( nTextWidth, ::GetWidth( c, ::oFont ) ) } )

            else
               nTextWidth  = FontHeight( Self, ::oFont ) * 2
            endif
            ::nTxtW  = nTextWidth
            n        = If( lBarButton .or. ::WinStyle( WS_BORDER ), 4, 0 )
         endif
         if ::nLayOut == LAYOUT_LEFT
            nMargin  := Max( 0, Min( ( oBtnRect:nHeight - nBmpHeight ) / 2, ( oBtnRect:nWidth - nBmpWidth - nTextWidth ) / 3 ) )
            nMargin  := Max( nMargin, Min( n, oBtnRect:nWidth - nBmpWidth - nTextWidth ) )
            aBmpRect := { nil, nMargin, nil, nMargin + nBmpWidth }
            ::nBmpMargin   := nMargin + nBmpWidth
         elseif ::nLayOut == LAYOUT_RIGHT
            nMargin  := Max( 0, Min( ( oBtnRect:nHeight - nBmpHeight ) / 2, ( oBtnRect:nWidth - nBmpWidth - nTextWidth ) / 3 ) )
            nMargin  := Max( nMargin, Min( n, oBtnRect:nWidth - nBmpWidth - nTextWidth ) )
            aBmpRect := { nil, oBtnRect:nRight - nBmpWidth - nMargin, nil, oBtnRect:nRight - nMargin }
            ::nBmpMargin   := nMargin + nBmpWidth
         endif
      else
         if ! Empty( ::cCaption )
            ::oFont:Activate( ::hDC )
            nTextHeight    =  DrawTextEx( ::hDC, AllTrim( ::cCaption ), oBtnRect:aRect, nOr( DT_CENTER, DT_WORDBREAK, DT_CALCRECT ) )
            ::oFont:DeActivate( ::hDC )
         endif
         nBmpHeight     := Max( nBmpHeight, Min( ::nHeight - nTextHeight, 0.75 * ::nHeight ) )
         if ::nLayOut == LAYOUT_TOP
            aBmpRect    := { oBtnRect:nTop, oBtnRect:nLeft, nBmpHeight, oBtnRect:nRight }
         else
            aBmpRect    := { oBtnRect:nBottom - nBmpHeight, oBtnRect:nLeft, oBtnRect:nBottom, oBtnRect:nRight }
         endif
      endif

   endif

   if Len( aBmpRect ) > 4
      uResize  := aBmpRect[ 5 ]
   endif
   aBmpRect    := oBtnRect:Modify( aBmpRect ):aRect

#ifdef THEME
   if ::lPressed .and. ::oTheme==0
#else
   if ::lPressed
#endif
      AEval( aBmpRect, { |n,i| aBmpRect[ i ] += 1 }, 1, 4 )
   endif
   ::SayPalBmp( { ::hBmp, ::hPal }, aBmpRect, ::lBmpTransparent, uResize, ;
      If( ::lAlpha, If( lGray, If( ::bAlphaLevel == nil, 90, ::nAlphaLevel ), ::nAlphaLevel ), .f. ), ;
      lGray )

return nil

//----------------------------------------------------------------------------//

METHOD PaintBorder() CLASS TBtnBmp

   local nAdjustBorder := 0
   local nWidth, nAdj

   if ::lFlatStyle
      if ::lBorder
         if ::lMOver
            RoundBox( ::hDC, 1, 1, ::nWidth - 1 , ::nHeight - 1, 0, 0, XEval( ::nClrText, ::lMover, Self ) )
         else
            RoundBox( ::hDC, 0, 0, ::nWidth, ::nHeight, 0, 0, XEval( ::nClrText, ::lMover, Self ) )
            if ::lFocused
               RoundBox( ::hDC, 2, 2, ::nWidth - 2 , ::nHeight - 2, 0, 0, XEval( ::nClrText, ::lMover, Self ) )
            endif
         endif

/*
         if ! ::lMOver
            RoundBox( ::hDC, 0, 0, ::nWidth, ::nHeight, 0, 0, XEval( ::nClrText, ::lMover, Self ) )
         endif
         if ::lMOver .or. ::lFocused
            RoundBox( ::hDC, 1, 1, ::nWidth - 1 , ::nHeight - 1, 0, 0, XEval( ::nClrText, ::lMover, Self ) )
         endif
*/
      endif
      return nil
   endif

#ifdef THEME
   if ::lThemed
      if ::lFocused .and. ::WinStyle( WS_TABSTOP )
         if ::oTheme == 0
            WndBox( ::hDC, 0,0, ::nHeight-1, ::nWidth-1 )
            DrawFocusRect( ::hDC, 4, 4, ::nHeight - 4, ::nWidth - 4 )
         else
            DrawFocusRect( ::hDC, 3, 3, ::nHeight - 3, ::nWidth - 3 )
         endif
      endif
      return nil
   endif
#endif

   if ::l2007 .or. ::l2010
      nAdjustBorder = If( ::lBorder, If( ::lBarBtn, 0, 3 ), 0 )
   endif

   if ::lMOver .and. ::lBoxSelect
      if ! ::lRound .and. ! ::lEllipse
         if ! ::oWnd:IsKindof( "TBAR" )
            if ::l2007 .or. ::l2010
               WndBox2007( ::hDC, nAdjustBorder, nAdjustBorder,;
                           ::nHeight - nAdjustBorder - 1, ::nWidth - nAdjustBorder - 1,;
                           ::nClrBorder )
            elseif ::lBorder
               if ! ::lPressed
                  WndRaised( ::hWnd, ::hDC )
               else
                  WndInset( ::hWnd, ::hDC )
               endif
            endif
         endif
      else
         if ::lEllipse
            ::DrawEllipse( ::hDC, nRGB( 221, 207, 155 ), 2 )
         else
            if ::lRound
               // if ::l2007 .or. ::l2010
               //   RoundBox( ::hDC, 2, 2, ::nWidth - 3, ::nHeight - 3, 6, 6,;
               //             nRGB( 221, 207, 155 ) )
               //endif
               RoundBox( ::hDC, 2, 2, ::nWidth-3, ::nHeight-3,10, 10,  ::nClrBorder )
           else
               if ! ::lPressed
                  WndRaised( ::hWnd, ::hDC )
               else
                  WndInset( ::hWnd, ::hDC )
               endif
            endif
         endif
      endif
   else

      if ::lBorder
         if ::lBarBtn .and. ! ( ::l2007 .or. ::l2010 )
            if ! ::lMOver
               RoundBox( ::hDC, 0, 0, ::nWidth, ::nHeight, 0, 0, XEval( ::nClrText, ::lMover, Self ) )
            endif
            if ::lMOver .or. ::lFocused
               RoundBox( ::hDC, 1, 1, ::nWidth - 1 , ::nHeight - 1, 0, 0, XEval( ::nClrText, ::lMover, Self ) )
            endif
         else
            if ::lBorder   // ::WinStyle( WS_BORDER )
               if ! ::lPressed
                  if ! ( ::l2007 .or. ::l2010 )
                     WndRaised( ::hWnd, ::hDC )
                  endif
               else
                  WndInset( ::hWnd, ::hDC )
               endif
            endif
         endif
      endif
   endif

   if ::lFocused .and. ::WinStyle( WS_TABSTOP ) .and. ! ::lFlatStyle .and. ! ::lBarBtn
      if ( nWidth := ::nWidth() ) > NO_FOCUSWIDTH
         if ::lEllipse
            ::DrawFocusEllipse( ::hDC )
         else
           // nAdj = If( ::l2007 .or. ::l2010, 2, 0 )
           // DrawFocusRect( ::hDC, 2, 2, ::nHeight() - 4 + nAdj, nWidth - 4 + nAdj )
            if !::lMOver  .and. !::lpressed
               // añadido para borde azul .....
               RoundBox( ::GETDC, 3,3  , nWidth-4, ::nHeight()-3, 6, 6, nrgb(200,216,231),3 )
               RoundBox( ::GETDC, 3,3  , nWidth-4, ::nHeight()-3, 6, 6, nrgb(163,196,227),2 )
               RoundBox( ::GETDC, 3,3  , nWidth-4, ::nHeight()-3, 6, 6, nrgb(103,151,197),1 )

            endif
         endif
      endif
   endif

return nil

//----------------------------------------------------------------------------//

METHOD PaintCaption() CLASS TBtnBmp

   local oRect, cCaption
   local nTextHeight, nTextWidth, n, cToken
   local nBmpWidth, nBmpHeight := 0
   local nBorderMargin  := If( ::lBarBtn, 2, 4 )
   local nMargin
   local nClr, cAlign, l, r
   local lBmp           :=  !( ::lAdjust .or. Empty( ::hBmp ) ) // Leave space for bmp or not

   if ! Empty( ::cCaption )
      cCaption       = AllTrim( ::cCaption )
      oRect          = TRect():New( 0, 0, ::nHeight, ::nWidth - If( ::oPopUp == nil, 0, POPWIDTH ) )

      r := ( Left(  ::cCaption, 1 ) == ' ' )
      l := ( Right( ::cCaption, 1 ) == ' ' )
      cAlign   := If( l .and. r, "", If( l, 'L', If( r, 'R', nil ) ) )

      if ::nLayOut == LAYOUT_LEFT .or. ::nLayOut == LAYOUT_RIGHT

         nBmpWidth   = If( lBmp, ::nBmpMargin, 0 )
         nMargin     = nBmpWidth + Min( 10, Max( nBorderMargin, Int( 0.10 * ::nWidth ) ) )

         if Empty( ::oFont:nEscapement )
            ::oFont:Activate( ::hDC )
            do while nMargin > 0 .and. ;
               ( nTextHeight := DrawTextEx( ::hDC, cCaption, ;
                               { 0, 0, ::nHeight, oRect:nWidth - nMargin }, ;
                               nOr( DT_WORDBREAK, DT_CALCRECT ) ) ) > ::nHeight
               nMargin  = Max( 0, nMargin - 10 )
            enddo
            ::oFont:DeActivate( ::hDC )
         else
            cAlign      = ""
         endif

         nMargin     = Min( nMargin, oRect:nWidth - ::nTxtW )
         nBmpWidth   = Min( nBmpWidth, nMargin )
         nMargin     = nMargin - nBmpWidth
         nMargin     = FW_Least( nMargin, 10, Max( nBorderMargin, Int( 0.10 * ::nWidth ) ) )

         if ::nLayOut == LAYOUT_LEFT
            oRect:nLeft    =  nBmpWidth
            oRect:nRight   -= nMargin
            DEFAULT cAlign :=  'R'
         else
            oRect:nLeft    =  nMargin
            oRect:nRight   -= nBmpWidth
            DEFAULT cAlign :=  'L'
         endif
      else
         if ::nLayOut == LAYOUT_CENTER .or. ( ::lFlatStyle .and. ! lBmp )
            // keep vertically centered
         elseif ::nLayOut == LAYOUT_TOP .or. ::nLayOut == LAYOUT_BOTTOM
            if Empty( ::oFont:nEscapement )
               ::oFont:Activate( ::hDC )
               nTextHeight = Min( oRect:nHeight, DrawTextEx( ::hDC, cCaption, oRect:aRect, nOr( DT_WORDBREAK, DT_CALCRECT ) ) )
               ::oFont:DeActivate( ::hDC )
            else
               nTextHeight = ::GetWidth( cCaption, ::oFont )
            endif
            //
            nBmpHeight     = If( lBmp, nBmpHeight( ::hBmp ), 0 )
            nTextHeight    = Max( nTextHeight, Min( oRect:nHeight - nBmpHeight, 0.25 * oRect:nHeight ) )

            if ::nLayOut == LAYOUT_TOP // Text Bottom Align
               oRect:nTop     = oRect:nBottom - nTextHeight
               oRect:MoveBy( -3 )
            else
               oRect:nBottom  = oRect:nTop + nTextHeight
               oRect:MoveBy( +3 )
            endif
         endif

         nMargin     = Min( 10, Max( nBorderMargin, Int( 0.10 * ::nWidth ) ) )
         if cAlign == 'L'
            oRect:nLeft    += nMargin
         elseif cAlign == 'R'
            oRect:nRight   -= nMargin
         endif
      endif

#ifdef THEME
      if ::lPressed .and. ::oTheme==0
#else
      if ::lPressed
#endif
         // Move entire rect by one pixel to right and down
         oRect:MoveBy( 1, 1 )
      endif

      nClr        = If( ::IsEnabled(), ::nClrText, If( ::lDisColor, CLR_HGRAY, ::nClrTextDis ) )
      ::SayText( cCaption, oRect:aRect, cAlign, ::oFont, XEval( nClr, ::lMover, Self ) )

      // Painting done

   endif

return nil

//----------------------------------------------------------------------------//

METHOD Paint() CLASS TBtnBmp

   local aInfo := ::DispBegin()

   if ::bSetGet != nil
      ::SetText( Eval( ::bSetGet ) )
   endif

   if ::oFont == nil
      ::GetFont()
   endif

   ::GetBmp()

   if ::l2007 .or. ::l2010
      ::PaintBackGroundAs20072010()
   else
      ::PaintBackGroundStandard()
   endif

   ::PaintBitmap()

   ::PaintCaption()

   ::PaintBorder()

   if ::oPopup != nil
      ::PaintPopupSection()
   endif

   if ::bPainted != nil   // FWH 15.01
      Eval( ::bPainted, ::hDC, ::cPS, Self )
   endif

   ::DispEnd( aInfo )

return nil

//----------------------------------------------------------------------------//

METHOD PaintPopupSection() CLASS TBtnBmp

   local nWidth, nHeight, hDC
   local hBlackBrush, hOldBrush
   local hDarkPen, hLightPen, hOldPen

   if ::oPopup != nil
      nHeight = ::nHeight
      nWidth  = ::nWidth
      hDC     = ::hDC
      hBlackBrush = GetStockObject( 4 )
      hOldBrush   = SelectObject( hDC, hBlackBrush )

      PolyPolygon( hDC, { { nWidth - 9 + If( ::lPressed, 1, 0 ),;
         nHeight / 2 - 1 + If( ::lPressed, 1, 0 ) },;
         { nWidth - 7 + If( ::lPressed, 1, 0 ), nHeight / 2 + 1 + ;
           If( ::lPressed, 1, 0 ) },;
         { nWidth - 5 + If( ::lPressed, 1, 0 ), nHeight / 2 - 1 + ;
           If( ::lPressed, 1, 0 ) },;
         { nWidth - 9 + If( ::lPressed, 1, 0 ), nHeight / 2 - 1 + ;
           If( ::lPressed, 1, 0 ) } } )

      if ::lBorder .or. ::lPressed .or. ::lMOver
         hDarkPen  = CreatePen( PS_SOLID, 1, GetSysColor( COLOR_BTNSHADOW ) )
         hLightPen = CreatePen( PS_SOLID, 1, GetSysColor( COLOR_BTNHIGHLIGHT ) )
         hOldPen = SelectObject( hDC, hLightPen )
         MoveTo( hDC, nWidth - 12 + If( ::lPressed, 1, 0 ), 1 )
         LineTo( hDC, nWidth - 12 + If( ::lPressed, 1, 0 ), nHeight - 1 )
         SelectObject( hDC, hDarkPen )
         MoveTo( hDC, nWidth - 13 + If( ::lPressed, 1, 0 ), 1 )
         LineTo( hDC, nWidth - 13 + If( ::lPressed, 1, 0 ), nHeight - 1 )
         SelectObject( hDC, hOldPen )
         DeleteObject( hDarkPen )
         DeleteObject( hLightPen )
      endif

      SelectObject( hDC, hOldBrush )
      DeleteObject( hBlackBrush )
   endif

return nil

//----------------------------------------------------------------------------//

METHOD KeyDown( nKey, nFlags ) CLASS TBtnBmp

   do case
      case nKey == VK_UP .or. nKey == VK_LEFT
           ::oWnd:GoPrevCtrl( ::hWnd )
      case nKey == VK_DOWN .or. nKey == VK_RIGHT
           ::oWnd:GoNextCtrl( ::hWnd )
   endcase

return ::Super:KeyDown( nKey, nFlags )

//----------------------------------------------------------------------------//

METHOD HandleEvent( nMsg, nWParam, nLParam ) CLASS TBtnBmp

   if nMsg == WM_MOUSELEAVE
      return ::MouseLeave( nHiWord( nLParam ), nLoWord( nLParam ), nWParam )
   endif

   if nMsg == WM_SYSCHAR
      return ::SysChar( nWParam, nLParam )
   endif

   if nMsg == WM_KEYUP
      if ::lPressed
         ::lPressed := .F.
         ::Refresh()
         ::click()
      endif
   endif

#ifdef THEME
   if nMsg == WM_THEMECHANGED
      ::CheckTheme()
      ::Refresh()
   endif
#endif

return ::Super:HandleEvent( nMsg, nWParam, nLParam )

//----------------------------------------------------------------------------//

METHOD MouseLeave( nRow, nCol, nFlags ) CLASS TBtnBmp

   ::lMOver = .F.
   ::Refresh()

return nil

//----------------------------------------------------------------------------//

METHOD ShowPopup() CLASS TBtnBmp

   local oWnd

   if ::oPopup != nil
      if ::oWnd:oWnd != nil .and. Upper( ::oWnd:oWnd:Classname() ) == "TBAR"
         oWnd := ::oWnd:oWnd
      else
         oWnd := ::oWnd
      endif
      if GetClassName( GetParent( Self:hWnd ) ) != "TBAR"
         oWnd = oWndFromhWnd( GetParent( Self:hWnd ) )
      endif
      oWnd:NcMouseMove() // close the tooltip
      oWnd:oPopup = If( ValType( ::oPopup ) == 'B', Eval( ::oPopUp, Self ), ::oPopUp )
//      ::oPopup:Activate( ::nTop + ::nHeight(), ::nLeft, oWnd, .F. )
      oWnd:oPopup:Activate( ::nTop + ::nHeight(), Max( ::nLeft, 1 ), oWnd, .F. )
      if ValType( ::oPopUp ) == 'B'
         oWnd:oPopUp:End()
      endif
      oWnd:oPopup = nil
      ::Refresh()
   endif

return nil

//----------------------------------------------------------------------------//

METHOD SetColor( nClrText, nClrPane ) CLASS TBtnBmp

   local nOldClrText := ::nClrText

   ::Super:SetColor( nClrText, nClrPane )

   if ValType( nOldClrText ) == "B"
      ::nClrText = nOldClrText
   endif

return nil

//----------------------------------------------------------------------------//

#ifdef THEME
METHOD CheckTheme()  CLASS TBtnBmp
   LOCAL style
   if ::oTheme!=0
      C5_CloseThemeData(::oTheme)
   endif

   ::oTheme := 0
   if ::l2007 .or. ::l2010 .or. ::lFlatStyle .or. ::lTransparent
      ::lThemed := .F.
   endif

   if ::lThemed
      style := GetWindowLong( ::hWnd, GWL_STYLE )
      if nAnd(style, WS_BORDER) != 0
         style := style - nAnd(style, WS_BORDER)
         SetWindowLong( ::hWnd, GWL_STYLE, style )
         SetWindowPos( ::hWnd, 0, 0, 0, 0, 0,;
                 nOr( SWP_NOMOVE, SWP_NOSIZE, SWP_FRAMECHANGED ))
      endif
   else
      return nil
   endif

   if .not. IsAppThemed()
      return nil
   endif


   ::oTheme   = C5_OpenThemeData(::oWnd:hWnd,"BUTTON")

   ::Refresh()
return nil

//----------------------------------------------------------------------------//

#endif

static function CheckArray( aArray )

   local nI
   local aRet := {}

   if ValType( aArray ) == 'A' .and. ;
      Len( aArray ) == 1 .and. ;
      ValType( aArray[ 1 ] ) == 'A'
      aArray   := aArray[ 1 ]
   endif

   for nI = 1 to 4
      if nI > len( aArray )
         AAdd( aRet, 0 )
      else
         AAdd( aRet, if( empty( aArray[ nI ] ), 0, aArray[ nI ] ) )
      endif
   next

return aRet

//----------------------------------------------------------------------------//

static function DrawTransBmp( hDC, hBmp, nRow, nCol, nWidth, nHeight, hPalette )

   local hDCMem, hBmpOld, nOldClr, nZeroZeroClr

   DEFAULT nWidth := nBmpWidth( hBmp ), nHeight := nBmpHeight( hBmp ), hPalette := 0
/*
   hDCMem = CreateCompatibleDC( hDC )

   // we can not get nZeroZeroClr from hDC is possible hDC are locked by other SelectObject
   // An application cannot select a bitmap into more than one device context at a time.
   hBmpOld      = SelectObject( hDCMem, hBmp )
   nZeroZeroClr = GetPixel( hDCMem, 0, 0 )

   SelectObject( hDCMem, hBmpOld )
   DeleteDC( hDCMem )
*/
   nOldClr = SetBkColor( hDC, nRGB( 255, 255, 255 ) )
   TransBmp( hBmp, nBmpWidth( hBmp ), nBmpHeight( hBmp ), nZeroZeroClr, hDC, ;
             nCol, nRow, nWidth, nHeight, hPalette )
   SetBkColor( hDC, nOldClr )

return nil

//------------------------------------------------------------------------------

static function FontHeight( oWnd, oFont )

   local nHeight  := 20
   local hDC

   if oFont != nil
      hDC   := oWnd:GetDC()
      oFont:Activate( hDC )
      nHeight := GetTextHeight( oWnd:hWnd, hDC )
      oWnd:ReleaseDC()
   endif

return nHeight

//----------------------------------------------------------------------------//
// functions under development temporarily kept here
// may not be directly used in release version of applications
// till announced
//----------------------------------------------------------------------------//

#define OBJ_DC              3
#define OBJ_MEMDC           10

function WndSayText( oWnd, cText, aRect, cAlign, oFont, aColor )   // oWnd or hDC

   local hDC
   local nVAlign, nHAlign, nStyle, nOldColor
   local nTop, nLeft, nWidth, nHeight, nEsc := 0
   local lSingleLine    := .t.
   local nRet           := 0

   if Empty( cText )
      return nil
   elseif ValType( cText ) != 'C'
      cText    := cValToChar( XEval( cText ) )
   endif

   if ValType( aColor ) == 'N'
      aColor   := { aColor, nil }
   endif

   if HB_ISOBJECT( oWnd ) .and. oWnd:IsKindOf( "TWINDOW" )
      DEFAULT oFont     := oWnd:oFont
      DEFAULT aColor    :=  { oWnd:nClrText, nil }
      if aRect == nil
         aRect          := GetClientRect( oWnd:hWnd )
      else
         aRect          := oWnd:GetCliRect():Modify( aRect ):aRect
      endif
      hDC   := oWnd:GetDC()
   elseif HB_ISNUMERIC( oWnd ) .and. lAnd( GetObjectType( oWnd ), OBJ_DC + OBJ_MEMDC )
      hDC   := oWnd
      DEFAULT aRect     := { 0, 0, 50, 300 }
      DEFAULT aColor    := { CLR_BLACK, nil }
   else
      return nil
   endif

   if oFont != nil
      nEsc        := ( IfNil( oFont:nEscapement, 0 ) + 36000 ) % 3600
   endif
   cAlign      := If( ValType( cAlign ) == 'C', Upper( cAlign ), "" )

   if nEsc == 0

      nVAlign     := If( "T" $ cAlign, DT_TOP,  If( "B" $ cAlign, DT_BOTTOM, DT_VCENTER ) )
      nHAlign     := iF( "L" $ cAlign, DT_LEFT, If( "R" $ cAlign, DT_RIGHT,  DT_CENTER  ) )

      if oFont != nil
         oFont:Activate( hDC )
      endif
      if ( nHeight := DrawTextEx( hDC, cText, aRect, nOr( DT_CALCRECT, DT_WORDBREAK  ) ) ) > ;
                      DrawTextEx( hDC, cText, aRect, nOr( DT_CALCRECT, DT_SINGLELINE ) )
         lSingleLine := .f.
      endif

      nStyle      := nHAlign
      if lSingleLine
         nStyle      += nVAlign + DT_SINGLELINE
      else
         nStyle      += DT_WORDBREAK
         if nVAlign != DT_TOP   // DT_TOP is 0
            if nVAlign == DT_BOTTOM
               aRect[ 1 ]  := Max( aRect[ 1 ], aRect[ 3 ] - nHeight )
            else
               aRect[ 1 ]  := Max( aRect[ 1 ], Int( ( aRect[ 3 ] + aRect[ 1 ] - nHeight ) / 2 ) )
            endif
         endif
      endif

   else
      nHeight  := oWnd:GetWidth( cText, oFont )
      nWidth   := FontHeight( oWnd, oFont )
      nTop     := aRect[ 1 ]
      nLeft    := aRect[ 2 ]
      if 'R' $ cAlign
         nLeft := aRect[ 4 ] - nWidth
      elseif !( 'L' $ cAlign )
         nLeft += ( aRect[ 4 ] - aRect[ 2 ] - nWidth ) / 2
      endif
      if 'B' $ cAlign
         nTop  := aRect[ 3 ] - nHeight
      elseif !( 'T' $ cAlign )
         nTop  += ( aRect[ 3 ] - aRect[ 1 ] - nHeight ) / 2
      endif

      if nEsc == 900
         aRect := { nTop + nHeight, nLeft, nTop, nLeft + nWidth }
      else
         aRect := { nTop, nLeft + nWidth, nTop + nHeight, nLeft }
      endif
      nStyle   := 0

   endif

   if ValType( aColor[ 2 ] ) == 'N'
      nOldColor   := SetBkColor( hDC, aColor[ 2 ] )
   else
      if ValType( aColor[ 2 ] ) == 'O' .and. aColor[ 2 ]:IsKindOf( "TBRUSH" )
         FillRect( hDC, aRect, aColor[ 2 ]:hBrush )
      endif
      SetBkMode( hDC, 1 ) // transparent
   endif
   SetTextColor( hDC, aColor[ 1 ] )
   nRet     := DrawTextEx( hDC, cText, aRect, nStyle )
   nRet     += aRect[ 1 ]

   if nOldColor != nil
      SetBkColor( hDC, nOldColor )
   endif
   if oFont != nil
      oFont:DeActivate( hDC )
   endif

   if HB_ISOBJECT( oWnd )
      oWnd:ReleaseDC()
   endif

return nRet


//----------------------------------------------------------------------------//

function WndSayPalBmp( oWnd, hBmp, aRect, lTransp, nResizeMode, nAlphaLevel, lGray )  // oWnd or hDC

   // nResizeMode : 0 = no resize, 1 = Stretch, 2 := FitOutside, 3 := Fitinside
   // Value 2 is treated as 3
   // If the Image is larger than the rect, the image is resized to fit inside the rect

   local hDC
   local hPal, oRect, lResize := .f.
   local nBmpTop, nBmpLeft, nBmpWidth, nBmpHeight
   local hBmp2, r, nOldClr, nClrPane
   local lAlpha   := .t.

   if Empty( hBmp )
      return nil
   elseif ValType( hBmp ) == 'A'
      hPal     := hBmp[ 2 ]
      hBmp     := hBmp[ 1 ]
   elseif ValType( hBmp ) == 'O'
      hPal     := hBmp:hPalette
      hBmp     := hBmp:hBitmap
   endif
   if ValType( nResizeMode ) == 'L'
      if nResizeMode == .t.
         nResizeMode := 1
      else
         nResizeMode := nil
      endif
   endif

   if ValType( nAlphaLevel ) == 'L'
      lAlpha      := nAlphaLevel
      nAlphaLevel := nil
   endif

   DEFAULT hPal := 0, lTransp := .t., lGray := .f., nAlphaLevel := If( lGray, 90, 255 )

   if nResizeMode == nil .and. ! Empty( aRect ) .and. Len( aRect ) >= 5
      nResizeMode   := aRect[ 5 ]
   endif

   if HB_ISOBJECT( oWnd ) .and. oWnd:IsKindOf( "TWINDOW" )
      hDC         := oWnd:GetDC()
      if aRect == nil
         aRect       := GetClientRect( oWnd:hWnd )
      else
         aRect       := oWnd:GetCliRect():Modify( aRect ):aRect
      endif
      nClrPane       := oWnd:nClrPane
      DEFAULT  lTransp  := .t.

   elseif HB_ISNUMERIC( oWnd ) .and. lAnd( GetObjectType( oWnd ), OBJ_DC + OBJ_MEMDC )
      hDC            := oWnd
      DEFAULT aRect  := { 0, 0, nBmpHeight( hBmp ), nBmpWidth( hBmp ) }
      nClrPane       := CLR_WHITE
      DEFAULT lTransp   := ! Empty( WindowFromDC( hDC ) )

   else
      return nil
   endif

   oRect          := TRect():New( aRect )
   nBmpWidth      := If( nResizeMode == 1, oRect:nWidth,  nBmpWidth(  hBmp ) )
   nBmpHeight     := If( nResizeMode == 1, oRect:nHeight, nBmpHeight( hBmp ) )
   if nResizeMode != 1
      if nBmpWidth > oRect:nWidth .or. nBmpHeight > oRect:nHeight
         nResizeMode := 3
      elseif nResizeMode != 3
         nResizeMode := 0
      endif
   endif
   if nResizeMode == 3
      r           := Min( oRect:nWidth / nBmpWidth, oRect:nHeight / nBmpHeight)
      nBmpWidth   := Round( nBmpWidth  * r, 0 )
      nBmpHeight  := Round( nBmpHeight * r, 0 )
   endif
   lResize  := ( nBmpWidth != nBmpWidth( hBmp ) .or. nBmpHeight != nBmpHeight( hBmp ) )
   nBmpTop  := oRect:nTop  + Int( ( oRect:nHeight - nBmpHeight ) / 2 )
   nBmpLeft := oRect:nLeft + Int( ( oRect:nWidth  - nBmpWidth  ) / 2 )

   if lTransp
      if SetAlpha() .and. lAlpha .and. HasAlpha( hBmp )
        /*
         if lResize
            hBmp2 := GDIhBmpResizehBmp( hBmp ,nBmpWidth, nBmpHeight )
          //  hBmp2 := ResizeImg( hBmp, nBmpWidth, nBmpHeight )
         endif
         ABPaint( ::hDC, nBmpLeft, nBmpTop, IfNil( hBmp2, hBmp ), nAlphaLevel )
       */

      *   IF lGray
      *      hBmp2:=  GDIhBmptoGrayhBmp(  IfNil( hBmp2, hBmp ) )
      *   endif

         ABPaint( hDC, nBmpLeft, nBmpTop, IfNil( hBmp2, hBmp ), nAlphaLevel, nBmpWidth, nBmpHeight )

      elseif lGray
         if lResize
            hBmp2 := ResizeImg( hBmp, nBmpWidth, nBmpHeight )
       //   hBmp2 := GDIhBmpResizehBmp( hBmp ,nBmpWidth, nBmpHeight )
         endif
         DrawGray( hDC, IfNil( hBmp2, hBmp ), nBmpTop, nBmpLeft, nBmpWidth, nBmpHeight )
      else
         nOldClr = SetBkColor( hDC, CLR_WHITE )
         TransBmp( hBmp, nBmpWidth( hBmp ), nBmpHeight( hBmp ), nil, hDC, ;
                   nBmpLeft, nBmpTop, nBmpWidth, nBmpHeight, hPal )
         SetBkColor( hDC, nOldClr )
      endif
   else
      PalBmpDraw( hDC, nBmpTop, nBmpLeft, hBmp, hPal, nBmpWidth, nBmpHeight, SRCCOPY, .f., nClrPane )
   endif

   if hBmp2 != nil
      DeleteObject( hBmp2 )
   endif

   if HB_ISOBJECT( oWnd )
      oWnd:ReleaseDC()
   endif

return nBmpTop + nBmpHeight

//----------------------------------------------------------------------------//

function WndReadPalBmpEx( oWnd, uBmp, aReSize )  // From non-window classes, call this function with 1st param as NIL or hDC

   local hDC      := 0
   local cExt, oBmp, cBuf, u
   local aBmp     := { 0, 0, 0, 0, .f., "", .f. }

   local aName := cGetBmpName(  uBmp )

   if Len( aName ) > 1
      uBmp:= aName[1]
   endif

   if HB_ISOBJECT( oWnd )
      if ! oWnd:IsKindOf( "TWINDOW" ) .or. Empty( oWnd:hWnd )
         oWnd     := nil
      endif
   elseif HB_ISNUMERIC( oWnd ) .and. lAnd( GetObjectType( oWnd ), OBJ_DC + OBJ_MEMDC )
      hDC      := oWnd
      oWnd     := nil
   else
      oWnd     := nil
   endif

   if ValType( uBmp ) == 'C' .and. cValToChar( Val( uBmp ) ) == uBmp
      uBmp     := Val( uBmp )
   endif

   if ValType( uBmp ) == 'N'
      if IsGDIObject( uBmp )
         aBmp[ 1 ]   := uBmp
         aBmp[ 6 ]   := cValToChar( uBmp )
      else
         u           := PalBmpLoad( uBmp )
         aBmp[ 1 ]   := u[ 1 ]
         aBmp[ 2 ]   := u[ 2 ]
      endif
   elseif ValType( uBmp ) == 'C'
      if IsBinaryData( uBmp )
         cBuf       =  uBmp
         aBmp[ 1 ]  = hBmpFromMemory( cBuf )
      else
         uBmp        := AllTrim( uBmp )
         aBmp[ 6 ]   := uBmp
         cExt  := Upper( cFileExt( uBmp ) )
         if Empty( cExt )
            // Resource
           /*
            if FindResource( GetResources(), uBmp , 10 )  != 0
               cBuf       =  cResToStr( uBmp, 10 )
               aBmp[ 1 ]  = hBmpFromMemory( cBuf )
            else
               if Empty( oWnd )
                  aBmp[ 1 ]   := LoadBitmap( GetResources(), uBmp )
               else
                  u  := PalBmpLoad( uBmp )
                  aBmp[ 1 ]   := u[ 1 ]
                  aBmp[ 2 ]   := u[ 2 ]
               endif
               if Empty( aBmp[ 1 ] )
                  u  := LoadIcon( GetResources(), uBmp )
                  if ! Empty( u )
                     aBmp[ 1 ] := BmpFromIcon( u )
                     aBmp[ 2 ] := 0
                     DestroyIcon( u )
                  endif
               endif
            endif
            aBmp[ 7 ]      := .t.
          */

            u = hBmpFromRes(  aName[1], aName[2], aName[3] )
            aBmp[ 1 ]   := u[ 1 ]
            aBmp[ 2 ]   := u[ 2 ]
            aBmp[ 7 ]      := .t.
            DeleteObject( aBmp[ 2 ] )
         elseif File( uBmp )
            if cExt == "BMP"

              // if Empty( Self )
             //     aBmp[ 1 ]   := ReadBitmap( 0, uBmp )
             //  else

                //  if '|' + Upper( ::ClassName() ) + '|' $ "|TPRINTER|TMENUITEM|"
                //      u  := PalBmpRead( ::hDC, uBmp )
                //      aBmp[ 1 ]   := u[ 1 ]
                //      aBmp[ 2 ]   := u[ 2 ]
                //  else
                //      hDC   := ::GetDC()
                //      u  := PalBmpRead( hDC, uBmp )
                //      aBmp[ 1 ]   := u[ 1 ]
                //      aBmp[ 2 ]   := u[ 2 ]
                //      ::ReleaseDC()
                //  endif
             //  endif

               if ! Empty( oWnd )
                  hDC   := oWnd:GetDC()
               endif
               if Empty( hDC )
                  aBmp[ 1 ]   := ReadBitmap( 0, uBmp )
               else
                  u  := PalBmpRead( hDC, uBmp )
                  aBmp[ 1 ]   := u[ 1 ]
                  aBmp[ 2 ]   := u[ 2 ]
               endif
               if ! Empty( oWnd )
                  oWnd:ReleaseDC()
               endif

            elseif cExt $ "ICO,EXE,DLL"
               aBmp[ 1 ] := hBmpFromIcoFile( uBmp )
            elseif cExt == "CUR"
               // can not read
            else
               if UseGDI() .and. cExt $ "PNG,JPG,EMF,WMF,JPEG"
                  u := hBmpFromFile( aName[1], aName[2], aName[3] )
                  aBmp[ 1 ]  := u[1]
               EndIf
               if Empty( aBmp[ 1 ] ) .and. FreeImageIsLoaded()
                  aBmp[ 1 ]   := FILoadImg( uBmp )
               endif
            endif
         endif
      endif
   endif

   DEFAULT aBmp[ 1 ] := 0

   if ! Empty( aBmp[ 1 ] )

      aBmp[ 3 ]   := nBmpWidth(  aBmp[ 1 ] )
      aBmp[ 4 ]   := nBmpHeight( aBmp[ 1 ] )

      if ValType( aResize ) == 'A'
         aResize  := ASize( aResize, 3 )
         DEFAULT aResize[ 1 ] := aBmp[ 3 ], ; // width
                 aResize[ 2 ] := aBmp[ 4 ], ; // height
                 aResize[ 3 ] := 3   // 1 = stretch, 3 = fitinside; >3 shrink only

         if If( aResize[ 3 ] > 3, aResize[ 1 ] < aBmp[ 3 ] .or. aResize[ 2 ] < aBmp[ 4 ], ;
                                  aResize[ 1 ] != aBmp[ 3 ] .or. aResize[ 2 ] != aBmp[ 4 ] )
            if aResize[ 3 ] > 3
               aResize[ 3 ] -= 3
            endif
            if aResize[ 3 ] < 3
               aResize[ 3 ] := 1
            endif
            u     := ResizeBitmap( aBmp[ 1 ], aResize[ 1 ], aResize[ 2 ], aResize[ 3 ] )
            DeleteObject( aBmp[ 1 ] )
            aBmp[ 1 ]   := u
         endif

      endif

      aBmp[ 5 ]   := HasAlpha( aBmp[ 1 ] )

      if ! Empty( oWnd ) .and. ! Empty( oWnd:hWnd )
         PalBmpNew( oWnd:hWnd, aBmp[ 1 ], aBmp[ 2 ] )
      endif

   endif

return aBmp  // format: { hBitmap, hPalette, nBmpWidth, nBmpHeight, lAlpha, cName, lResource }

//----------------------------------------------------------------------------//

static function hBmpFromMemory( cBuf )

   local hBmp     := 0
   local lGIF     := Left( cBuf, 4 ) == "GIF8"

   if Left( cBuf, 2 ) == "BM"
      if FreeImageIsLoaded()
         hBmp  := FILoadFromMemory( cBuf )
      else
         hBmp  := hBmpFromTempFile( cBuf )
      endif
   endif
   if Empty( hBmp ) .and. UseGDI()
      hBmp  := GDIP_ImageFromStr( cBuf, .t., lGIF )
   endif
   if Empty( hBmp ) .and. FreeImageIsLoaded()
      hBmp  := FILoadFromMemory( cBuf )
   endif

return hBmp

//----------------------------------------------------------------------------//

static function hBmpFromTempFile( cBuf )

   local cTmpFile    := GetEnv( "TEMP" )
   local hBmp

   if Right( cTmpFile, 1 ) != '\'
      cTmpFile    += '\'
   endif
   cTmpFile    := cTempFile( cTmpFile, "bmp" )
   MemoWrit( cTmpFile, cBuf )
   hBmp        := ReadBitmap( 0, cTmpFile )
   FErase( cTmpFile )

return hBmp

//----------------------------------------------------------------------------//

static function hBmpFromIcoFile( cIcoFile ) // ico,exe,dll

   local hIcon := ExtractIcon( cIcoFile )
   local hBmp  := 0

   if ! Empty( hIcon )
      hBmp  := BmpFromIcon( hIcon )  // icons.c
      DestroyIcon( hIcon )
   endif

return hBmp

//----------------------------------------------------------------------------//

function UseGDI( lOnOff )

   static lUseGDI := .t.

   local lSet  := lUseGDI

   if ValType( lOnOff ) == 'L'
      lUseGDI  := lOnOff
   endif

return lSet

//----------------------------------------------------------------------------//

function CalcTextWH( oWnd, cText, hFont )

   local hDC      := 0
   local nWidth   := 0
   local nHeight  := 0
   local cLeft    := cText
   local cRight   := ""
   local aLines   := {}

   local n, h := 0

   if HB_ISOBJECT( oWnd ) .and. oWnd:IsKindOf( "TWINDOW" ) .and. !Empty( oWnd:hWnd )
      hDC      := oWnd:GetDC()
   elseif HB_ISNUMERIC( oWnd ) .and. lAnd( GetObjectType( oWnd ), OBJ_DC + OBJ_MEMDC )
      hDC      := oWnd
      oWnd     := nil
   else
      oWnd     := nil
   endif

   if ! Empty( cText )
      if Chr(9) $ cText
         cLeft    := BeforAtNum( Chr(9), cText )
         cRight   := AfterAtNum( Chr(9), cText )
      endif
      cLeft    := StrTran( cLeft, Chr( 13 ), Chr( 10 ) )
      cLeft    := CharOne( Chr( 10 ), cLeft )
      if Chr( 10 ) $ cLeft
         aLines   := HB_ATokens( cLeft, Chr( 10 ) )
      else
         aLines   := { cLeft }
      endif
      for n := 1 to Len( aLines )
         nWidth   := Max( nWidth,  GetTextWidth( hDC, aLines[ n ], hFont, @h ) )
         nHeight  += h
      next n

      if ! Empty( cRight )
         nWidth   += GetTextWidth( hDC, "BBBB" + cRight, hFont )
      endif

   endif

   if !Empty( hDC ) .and. HB_ISOBJECT( oWnd )
      oWnd:ReleaseDC()
   endif

   // In the calling function add Padding space on top and bottom

return { nWidth, nHeight, Len( aLines ) }

//----------------------------------------------------------------------------//

#pragma BEGINDUMP

#include <windows.h>
#include <hbapi.h>

#ifndef _WIN64
#define fw_parH( i )    ( (HANDLE) hb_parnl( i ) )
#define fw_retnll( l )  hb_retnl( (LONG) l )
#else
#define fw_parH( i )    ( (HANDLE) hb_parnll( i ) )
#define fw_retnll( l )  hb_retnll( (LONGLONG) l )
#endif

HB_FUNC( WINDOWFROMDC )
{
   fw_retnll( (HWND) WindowFromDC( (HDC) fw_parH( 1 ) ) );
}


/*

HB_FUNC (HICO2HBMP)
{
   HICON hIcon;
   ICONINFO iconinfo;
   HBITMAP hBitmap;

   hIcon = (HICON) hb_parnl( 1 );
   GetIconInfo( hIcon, &iconinfo );
   hBitmap = iconinfo.hbmColor;

   hb_retnl( (LONG) hBitmap );
}

*/


#pragma ENDDUMP

//----------------------------------------------------------------------------//


EXTERNAL GDIBMP
