#include "FiveWin.ch"
#include "wcolors.ch"

#define MF_BYCOMMAND      0
#define MF_ENABLED        0
#define MF_GRAYED         1
#define MF_DISABLED       2
#define MF_BITMAP         4
#define MF_CHECKED        8
#define MF_POPUP         16  // 0x0010
#define MF_MENUBARBREAK  32
#define MF_BREAK         64
#define MF_HILITE       128  // 0x0080
#define MF_OWNERDRAW    256  // 0x0100
#define MF_BYPOSITION  1024  // 0x0400
#define MF_SEPARATOR   2048  // 0x0800
#define MF_DEFAULT     4096  // 0x1000
#define MF_SYSMENU     8192  // 0x2000
#define MF_HELP       16384  // 0x4000
#define MF_UNHILITE       0
#define MF_UNCHECKED      0

//#define MF_END  128
//#define MF_RIGHTJUSTIFY 0x4000
//#define MF_MOUSESELECT 0x8000

//----------------------------------------------------------------------------//

CLASS TMenuItem //FROM TControl

   DATA   cPrompt
   DATA   cMsg
   DATA   cVarName    AS String INIT ""
   DATA   nId
   DATA   nHelpId
   DATA   bAction
   DATA   bWhen
   DATA   cWebAction
   DATA   lActive     AS LOGICAL INIT .T.
   DATA   lBreak      AS LOGICAL INIT .F.
   DATA   lChecked    AS LOGICAL INIT .F.
   DATA   lHelp       AS LOGICAL INIT .F.
   DATA   lDegrad     AS LOGICAL INIT .F.
   DATA   lSeparator  AS LOGICAL INIT .F.
   DATA   oMenu
   DATA   hBitmap
   DATA   nVKState
   DATA   nVirtKey    // Accelerator values
   DATA   Cargo

   DATA   l2007
   DATA   l2010
   DATA   l2013
   DATA   l2015

   DATA   lHilite
   DATA   oFont
   DATA   lUnicode
   DATA   lColors
   DATA   lRes

   DATA   nClrMenu
   DATA   nClrText
   DATA   nClrBkBa
   DATA   nClrToBa
   DATA   nClrBkBr
   DATA   nClrToBr

   DATA   nClrHiLi
   DATA   nClrHiLf
   DATA   nClrHiTx
   DATA   nClrHiBr

   DATA   cCharBmp
   DATA   lLinVert
   DATA   cCharExit
   DATA   lMultiline
   DATA   nLines
   DATA   nMnuWidth     INIT 0
   DATA   nMnuHeight    INIT GetSysMetrics( 15 )
   DATA   lItemSys      INIT .F.
   DATA   lRight        INIT .F.

   DATA   OnActivate, OnClick // Visual FW

   CLASSDATA nInitId INIT 20000  // To avoid conflicts with MDI automatic MenuItems

   CLASSDATA aProperties ;
      INIT { "cCaption", "cMsg", "cVarName", "lActive", "lBreak",;
             "lChecked", "bAction", "nId" }

   CLASSDATA aEvents INIT { { "OnActivate", "oMenuItem" },;
                            { "OnClick", "oMenuItem" } }

   METHOD New( cPrompt, cMsg, lChecked, lActive, bAction, cBmpFile,;
               cResName, nVKState, nVirtKey, lHelp, nHelpId, bWhen,;
               lBreak, lDegrad, lSeparator, oFont, nClrMenu, ;
               nClrMenutxt, nClrBkBa, nClrToBa, nClrHiLi, nClrHiLf, ;
               nClrHitx, nClrHiBr, lColors, lLinV, cChar, l2007, l2010, l2013,;
               l2015, lUniCode, hBmp, nClrToBr, nClrBkBr ) CONSTRUCTOR

   METHOD ReDefine( cPrompt, cMsg, lChecked, lActive, bAction, cBmpFile,;
                    cResName, oMenu, bBlockAction, nId, nVKState,;
                    nVirtKey, nHelpId, bWhen, oFont, nClrToBr, nClrBkBr ) CONSTRUCTOR

   METHOD cCaption( cText ) SETGET

   METHOD SetCheck( lOnOff ) INLINE ;
          ::lChecked := lOnOff, CheckMenuItem( ::oMenu:hMenu,;
          ::nId, nOR( MF_BYCOMMAND, If( lOnOff, MF_CHECKED, MF_UNCHECKED ) ) )

   METHOD Enable() INLINE ::lActive := .t.,;
                   EnableMenuItem( ::oMenu:hMenu, ::nId, MF_ENABLED ),;
                   If( ValType( ::bAction ) == "O", ::bAction:Enable(),)

   MESSAGE HelpTopic METHOD __HelpTopic()

   METHOD Disable() INLINE ::lActive := .f.,;
      EnableMenuItem( ::oMenu:hMenu, ::nId, nOR( MF_DISABLED, MF_GRAYED,MF_OWNERDRAW ) ),;
      If( ValType( ::bAction ) == "O", ::bAction:Disable(),)

   METHOD End() //INLINE If( ::hBitmap != 0, DeleteObject( ::hBitmap ),), ::nInitId--

   METHOD SaveToText( nIndent )

   METHOD SetPrompt( cPrompt )

   METHOD SetText( cText ) INLINE ::SetPrompt( cText )

   METHOD PropCount() INLINE Len( ::aProperties )
   METHOD EveCount()  INLINE Len( ::aEvents )

   METHOD Inspect( cDataName ) VIRTUAL

   METHOD Property( n ) INLINE ::aProperties[ n ]
   METHOD Event( n ) INLINE ::aEvents[ n ]

   METHOD Destroy()

   METHOD Save()
   METHOD Load( cInfo )

   METHOD Refresh() VIRTUAL

   METHOD SetCadImg( uVal )

//   METHOD ItemBitmap()

ENDCLASS

//----------------------------------------------------------------------------//

METHOD New( cPrompt, cMsg, lChecked, lActive, bAction, cBmpFile, cResName,;
            nVKState, nVirtKey, lHelp, nHelpId, bWhen, lBreak, lDegrad, ;
            lSeparator, oFont, nClrMenu, nClrMenutxt, nClrBkBa, nClrToBa, ;
            nClrHiLi, nClrHiLf, nClrHitx, nClrHiBr, lColors, lLinV, cChar, ;
            l2007, l2010, l2013, l2015, lUniCode, hBmp, nClrToBr, nClrBkBr, ;
            lRight ) CLASS TMenuItem

   local oMenuP
   local aBmpPal
   local cSrc
   DEFAULT lChecked   := .F.,;
           lActive    := .T.,;
           cBmpFile   :=  "",;
           lHelp      := .F.,;
           lBreak     := .F.,;
           lDegrad    := .F.,;
           lSeparator := .F.,;
           nClrMenu   := GetSysColor( COLOR_MENU ), ;  //menus fondo
           nClrMenutxt:= GetSysColor( COLOR_MENUTEXT ) ,; //menus texto
           nClrToBa   := GetSysColor( COLOR_BTNFACE ),;    //menus bmps fondo degrade final
           nClrBkBa   := GetSysColor( COLOR_BTNHIGHLIGHT ) , ; //menus bmps fondo degrade inicio
           nClrHiLi   := RGB( 255, 238, 194 ), ;   //seleccion menu
           nClrHiLf   := RGB( 255, 238, 194 ), ;   //seleccion menu
           nClrHitx   := CLR_BLACK, ; //seleccion texto menu
           nClrHiBr   := CLR_WHITE, ; //GetSysColor( COLOR_HIGHLIGHTTEXT ) // bordes menus
           lColors    := .F.,;
           lLinV      := .F.,;
           cChar      := nil,;
           l2007      := .F.,;
           l2010      := .F.,;
           l2013      := .F.,;
           l2015      := .F.,;
           lUniCode   := .F.,;
           hBmp       := nil,;
           lRight     := .F.


   #ifdef __XPP__
      #undef New
   #endif

   ::oMenu := LastMenu()   //oMenuP

   if !Empty( ::oMenu )
      ::l2007   := ::oMenu:l2007
      ::l2010   := ::oMenu:l2010
      ::l2013   := ::oMenu:l2013
      ::l2015   := ::oMenu:l2015
   else
      ::l2007   := l2007
      ::l2010   := l2010
      ::l2013   := l2013
      ::l2015   := l2015
   endif
   if oFont != nil
      ::oFont  := oFont
      ::oFont:nCount++
   endif

   ::lMultiline := .F.
   ::lUniCode   := lUniCode
   ::lRes       := .F.
   ::nLines     := 1
   ::lHilite    := .F.
   ::lRight     := lRight

   if !Empty( cPrompt )
      ::lMultiline  := (( Chr(13) $ cPrompt ) .or. ( Chr(10) $ cPrompt ) )
      if ::lMultiline
         ::nLines := Max( NumAt( Chr(13), cPrompt ), NumAt( Chr(10), cPrompt ) ) + 1
         if !Empty( ::oMenu )
            ::oMenu:nLines := Max( ::oMenu:nLines, ::nLines )
         endif
         //cPrompt := CRLF + cPrompt
      else
         ::nLines  := 1
      endif
      if IsUTF8( cPrompt )
         ::lUniCode := .T.
      else
         if ::lUniCode
            cPrompt    := HB_STRTOUTF8( cPrompt )   //HB_UTF8TOSTR()
         endif
      endif
   else
      ::lMultiline  := .F.
      ::nLines      :=  1
      if !Empty( ::oMenu )
         ::lUniCode := ::oMenu:lUniCode
      endif
   endif

   ::bAction    := bAction
   ::cPrompt    := cPrompt
   ::cMsg       := cMsg
   ::lChecked   := lChecked
   ::lActive    := lActive
   ::lHelp      := lHelp
   ::lBreak     := lBreak
   ::lDegrad    := lDegrad
   ::lSeparator := lSeparator

   ::nClrMenu   := nClrMenu
   ::nClrText   := nClrMenutxt
   ::nClrToBa   := nClrToBa
   ::nClrBkBa   := nClrBkBa
   ::nClrHiLi   := nClrHiLi
   ::nClrHiLf   := nClrHiLf
   ::nClrHiTx   := nClrHiTx
   ::nClrHiBr   := nClrHiBr
   ::lColors    := lColors
   ::lLinVert   := lLinV

   if !Empty( ::oMenu )
      if !::lColors
         ::lColors  := ::oMenu:lColors
      endif
      if !::lLinVert
         ::lLinVert := ::oMenu:lLinVert
      endif
   endif

   ::cCharBmp  := cChar
   if !Empty( cChar )
      ::SetCadImg( cChar )
   endif

   if ::lDegrad
      ::hBitmap  := 1
   else
      ::hBitmap  := 0
   endif

   ::nHelpId  := nHelpId

   if ::lSeparator
      ::bWhen    := { || .F. }
   else
      ::bWhen    := bWhen
   endif

   #ifdef __XPP__
      if ::nInitID == nil
         ::nInitID  := 20000
      endif
   #endif

   while IsMenu( ::nInitId )   // A popup could already own the ID !!!
      ::nInitId++
   end
   ::nId := ::nInitId++

   ::cVarName = "oMItem" + AllTrim( Str( ::nId ) )

   if Empty( hBmp )
      if ! Empty( cSrc := IfNil( cResName, cBmpFile ) )
         aBmpPal       :=  WndReadPalBmpEx( NIL , cSrc )
         ::hBitmap :=  aBmpPal[1]
          if ::hbitmap == 0
             ::hBitmap := 1
          endif
       endif
   else
      if hBmp < 50000 .and. hBmp >= 1
         ::hBitmap  := MSysBitMap( hBmp )
      else
         ::hBitmap  := hBmp
      endif
   endif

   if nVirtKey != nil
      ::nVKState = nVKState
      ::nVirtKey := nVirtKey
   endif

return Self

//----------------------------------------------------------------------------//

METHOD ReDefine( cPrompt, cMsg, lChecked, lActive, bAction, cBmpFile,;
                 cResName, oMenu, bBlockAction, nId, nVKState,;
                 nVirtKey, nHelpId, bWhen, oFont, nClrToBr, nClrBkBr ) CLASS TMenuItem

   local oItem
   local aBmpPal
   local cSrc
   local nClrMenu   := GetSysColor( COLOR_MENU ), ;  //menus fondo
         nClrMenutxt:= GetSysColor( COLOR_MENUTEXT ) ,; //menus texto
         nClrToBa   := GetSysColor( COLOR_BTNFACE ),;    //menus bmps fondo degrade final
         nClrBkBa   := GetSysColor( COLOR_BTNHIGHLIGHT ) , ; //menus bmps fondo degrade inicio
         nClrHiLi   := RGB( 255, 238, 194 ), ;   // seleccion menu
         nClrHiLf   := RGB( 255, 238, 194 ), ;   // seleccion menu
         nClrHitx   := CLR_BLACK, ; // seleccion texto menu
         nClrHiBr   := CLR_WHITE, ; //BLACK //GetSysColor( COLOR_HIGHLIGHTTEXT ) // bordes menus
         lColors    := .F., ;
         lLinV      := .F., ;
         cChar      := nil,;
         l2007      := .F.,;
         l2010      := .F.,;
         l2013      := .F.,;
         l2015      := .F.,;
         lUniCode   := .F.,;
         hBmp       := nil


   DEFAULT oMenu := ::oMenu

   if oMenu != nil
      if ( oItem   := oMenu:GetMenuItem( nId ) ) != nil
         ::bAction  = oItem:bAction
         ::cPrompt  = oItem:cPrompt
         ::cMsg     = oItem:cMsg
         ::nId      = oItem:nId
         ::lChecked = oItem:lChecked
         ::lActive  = oItem:lActive
         ::lBreak   = oItem:lBreak
         ::lHelp    = oItem:lHelp
         ::hBitmap  = oItem:hBitmap
         ::nHelpId  = oItem:nHelpId
         //::oMenu    = oItem:oMenu
         ::bWhen    = oItem:bWhen
         ::lRes     = oItem:lRes //.T.
         ::nLines   = oItem:nLines
      endif
   endif

   if lChecked != nil
      if lChecked != ::lChecked
         ::lChecked = lChecked
         if oMenu != nil .and. nId != nil
            CheckMenuItem( oMenu:hMenu, nId, nOr( MF_BYCOMMAND,;
                           If( lChecked, MF_CHECKED, MF_UNCHECKED ) ) )
         endif
      endif
   endif

   if lActive != nil
      if lActive != ::lActive
         ::lActive = lActive
         if oMenu != nil .and. nId != nil
            EnableMenuItem( oMenu:hMenu, nId, nOr( MF_BYCOMMAND,MF_OWNERDRAW,;
                            If( lActive, MF_ENABLED,;
                            nOr( MF_DISABLED, MF_GRAYED ) ) ) )
         endif
      endif
   endif

   if ! Empty( nId )
      ::nId  := nId
   endif
   if ! Empty( ::cPrompt )
      ::SetPrompt( ::cPrompt )
   else
      ::lSeparator := .T.
   endif

   if cMsg != nil
      ::cMsg = cMsg
   endif

   if bAction != nil
      ::bAction = bAction
   endif

   if oMenu != nil
      ::oMenu := oMenu
   endif

   if nHelpId != nil
      ::nHelpId  = nHelpId
   endif

   if bBlockAction != nil .and. ValType( bBlockAction ) = "B"
      ::bAction = bBlockAction
   endif

   if bWhen != nil
      ::bWhen = bWhen
   endif
   ::lRes   := .T.

   ::nClrMenu  := nClrMenu
   ::nClrText  := nClrMenutxt
   ::nClrBkBa  := nClrBkBa
   ::nClrToBa  := nClrToBa
   ::nClrHiLi  := nClrHiLi
   ::nClrHiLf  := nClrHiLf
   ::nClrHitx  := nClrHitx
   ::nClrHiBr  := nClrHiBr
   ::lColors   := lColors
   ::lLinVert  := lLinV
   ::lUniCode  := lUniCode
   ::nLines    := 1
   if !Empty( cPrompt )
      ::lMultiline  := (( Chr(13) $ cPrompt ) .or. ( Chr(10) $ cPrompt ) )
      ::nLines := Max( NumAt( Chr(13), cPrompt ), NumAt( Chr(10), cPrompt ) ) + 1
   else
      ::lMultiline  := .F.
   endif

   if !Empty( ::oMenu )
      if !::lColors
         ::lColors  := ::oMenu:lColors
      endif
      if !::lLinVert
         ::lLinVert := ::oMenu:lLinVert
      endif
   endif

   ::cCharBmp  := cChar
   if !Empty( cChar )
      ::SetCadImg( cChar )
   endif

   if ! Empty( cSrc := IfNil( cResName, cBmpFile ) )
      aBmpPal       :=  WndReadPalBmpEx( NIL, cSrc )
      ::hBitmap :=  aBmpPal[1]
   endif


  // if ! Empty( cBmpFile ) .and. File( cBmpFile )
  //    ::hBitmap = ReadBitmap( 0, cBmpFile )
  // endif
  // if ! Empty( cResName )
  //    ::hBitmap = LoadBitmap( GetResources(), cResName )
  // endif

   if nVirtKey != nil
      ::nVKState = nVKState
      ::nVirtKey = nVirtKey
      if ::oMenu:oAccTable == nil
         ::oMenu:oAccTable = TAccTable():New()
      endif
      ::oMenu:oAccTable:Add( nVirtKey, nVKState, ::nId )
   endif

   if oItem != nil
      oItem:bAction   := ::bAction
      oItem:cPrompt   := ::cPrompt
      oItem:cMsg      := ::cMsg
      oItem:nId       := ::nId
      oItem:lChecked  := ::lChecked
      oItem:lActive   := ::lActive
      oItem:lHelp     := ::lHelp
      oItem:lBreak    := ::lBreak
      oItem:hBitmap   := ::hBitmap
      oItem:nHelpId   := ::nHelpId
      oItem:bWhen     := ::bWhen
      oItem:lRes      := ::lRes
      oItem:nClrMenu  := nClrMenu
      oItem:nClrText  := nClrMenutxt
      oItem:nClrBkBa  := nClrBkBa
      oItem:nClrToBa  := nClrToBa
      oItem:nClrHiLi  := nClrHiLi
      oItem:nClrHiLf  := nClrHiLf
      oItem:nClrHitx  := nClrHitx
      oItem:nClrHiBr  := nClrHiBr
      oItem:lColors   := lColors
      oItem:lLinVert  := lLinV
      oItem:lUniCode  := lUniCode
      if Empty( ::cPrompt )
         oItem:lSeparator := .T.
      endif
      oItem:nLines    := 1
      AAdd( ::oMenu:aMenuItems, oItem )
   else
      if !Empty( ::oMenu )
         AAdd( ::oMenu:aMenuItems, Self )
      endif
   endif

return Self

//----------------------------------------------------------------------------//

METHOD End() CLASS TMenuItem

 If ::hBitmap != 0
   DeleteObject( ::hBitmap )
 endif
 ::nInitId--

 if !Empty( ::oFont ) .and. ::oFont:nCount > 0  //.and. ::nInitId > 0
    ::oFont:End()
 endif
Return nil

//----------------------------------------------------------------------------//

METHOD SaveToText( nIndent, cArrayName ) CLASS TMenuItem

   local n, m, cType, cInfo
   local cMethod, uData, nProps := 0
   local oMItem := &( ::ClassName() + "()" )
   local cParams1, cParams2

   DEFAULT nIndent := 0

   DEFAULT ::cVarName := "oMItem" + StrToken( cArrayName, 2 )

   cInfo := Space( nIndent ) + "OBJECT " + If( nIndent > 0, "::", "" ) + ;
            cArrayName + " AS " + ;
            If( nIndent > 0, Upper( Left( ::ClassName(), 2 ) ) + ;
            Lower( SubStr( ::ClassName(), 3 ) ), ::cClassName ) + ;
            CRLF + CRLF

   oMItem = oMItem:New()

   for n = 1 to Len( ::aProperties )
       // if ::aProperties[ n ] == "cVarName"

       // else
          if ! ( uData := OSend( Self, ::aProperties[ n ] ) ) == ;
             OSend( oMItem, ::aProperties[ n ] )
             nProps++
             cType = ValType( uData )
             do case
                case cType == "C"
                     cInfo += Space( nIndent ) + "   ::" + ::aProperties[ n ] + " = "
                     cInfo += '"' + uData + '"' + CRLF

                case cType == "A"
                     cInfo += Space( nIndent + 3 ) + "::" + ::aProperties[ n ] + ;
                              " = Array( " + AllTrim( Str( Len( uData ) ) ) + " )" + CRLF + CRLF
                     cInfo += AToText( uData, ::aProperties[ n ], nIndent + 3 )

                case cType == "O"
                     cInfo += CRLF + uData:SaveToText( nIndent + 3 )

                otherwise
                     cInfo += Space( nIndent ) + "   ::" + ::aProperties[ n ] + " = "
                     cInfo += cValToChar( uData ) + CRLF
             endcase
          endif
       // endif
   next

   if ::aEvents != nil
      for n = 1 to Len( ::aEvents )
         if ( cMethod := OSend( Self, ::aEvents[ n ][ 1 ] ) ) != nil
            cInfo += Space( nIndent ) + "   ::" + ::aEvents[ n ][ 1 ] + " = "
            nProps++
            cParams1 = "{ | Self"
            cParams2 = "( Self"
            for m = 2 to Len( ::aEvents[ n ] )
               cParams1 += ", " + ::aEvents[ n ][ m ]
               cParams2 += ", " + ::aEvents[ n ][ m ]
            next
            cParams1 += " | "
            cParams2 += " )"
            if ::oWnd != nil
               cInfo += cParams1 + "::oWnd:" + cMethod + cParams2 + " }" + CRLF
            else
               cInfo += cParams1 + " ::" + cMethod + cParams2 + " }" + CRLF
            endif
         endif
      next
   endif

   cInfo += CRLF + Space( nIndent ) + "ENDOBJECT"

   oMItem:End()

return cInfo

//----------------------------------------------------------------------------//

METHOD SetPrompt( cPrompt ) CLASS TMenuItem

   local nNewId, nFlags

   if ValType( cPrompt ) = "B"
      ::cPrompt := Eval( cPrompt, Self )
   else
      ::cPrompt := cPrompt
   endif

   if ValType( ::bAction ) == "O" .and. ;
      Upper( ::bAction:ClassName() ) == "TMENU"
      nNewId := ::bAction:hMenu
      nFlags := MF_POPUP
   else
      nNewId := ::nId
      nFlags := nOR( MF_OWNERDRAW, If( ::lActive, MF_ENABLED,;
                nOR( MF_DISABLED, MF_GRAYED ) ),;
                If( ::lChecked, MF_CHECKED, 0 ), If( ::lHelp, MF_HELP, 0 ),;
                IF( ::oMenu != nil, IF( ::oMenu:lLinVert, ;
                  IF( ::lBreak, MF_MENUBARBREAK, 0 ),;
                  IF( ::lBreak, MF_BREAK, 0 ) ), IF( ::lBreak, MF_BREAK, 0 ) ) )
   endif

   if ::oMenu != nil
      ModifyMenu( ::oMenu:hMenu, ::nId, nFlags, nNewId, cPrompt )

      if ::oMenu:oWnd != nil
         DrawMenuBar( ::oMenu:oWnd:hWnd )
      endif
   endif

return nil

//----------------------------------------------------------------------------//

METHOD __HelpTopic() CLASS TMenuItem

   if Empty( ::nHelpId )
      if ::oMenu != nil
         ::oMenu:HelpTopic()
      else
         HelpIndex()
      endif
   else
      HelpTopic( ::nHelpId )
   endif

return nil

//----------------------------------------------------------------------------//

METHOD Destroy() CLASS TMenuItem

   local nAt := AScan( ::oMenu:aMenuItems,;
                       { | oItem | oItem:nId == ::nId } )
   local nResult

   if ValType( ::bAction ) == "O"
      ::bAction:End()
   endif

   if nAt != 0
      ADel( ::oMenu:aMenuItems, nAt )
      ASize( ::oMenu:aMenuItems, Len( ::oMenu:aMenuItems ) - 1 )
   endif

   nResult = RemoveMenu( ::oMenu:hMenu, ::nId, MF_BYCOMMAND )

   if ! Empty( ::hBitmap )
      DeleteObject( ::hBitmap )
   endif

return nResult

//return RemoveMenu( ::oMenu:hMenu, ::nId, MF_BYCOMMAND )

//----------------------------------------------------------------------------//

METHOD Save() CLASS TMenuItem

   local n
   local cType, cInfo := ""
   local oWnd  := &( ::ClassName() + "()" )
   local uData, nProps := 0

   oWnd:New()

   for n = 1 to Len( ::aProperties )
       if ! ( uData := OSend( Self, ::aProperties[ n ] ) ) == ;
          OSend( oWnd, ::aProperties[ n ] )
          cInfo += ( I2Bin( Len( ::aProperties[ n ] ) ) + ;
                     ::aProperties[ n ] )
          nProps++
          cType = ValType( uData )
          do case
             case cType == "A"
                  cInfo += ASave( uData )

             case cType == "O"
                  cInfo += uData:Save()

             otherwise
                  cInfo += ( cType + I2Bin( Len( uData := cValToChar( uData ) ) ) + ;
                             uData )
          endcase
       endif
   next

   oWnd:End()

return "O" + I2Bin( 2 + Len( ::ClassName() ) + 2 + Len( cInfo ) ) + ;
       I2Bin( Len( ::ClassName() ) ) + ;
       ::ClassName() + I2Bin( nProps ) + cInfo

//----------------------------------------------------------------------------//

static function ASave( aArray )

   local n, cType, uData
   local cInfo := ""

   for n = 1 to Len( aArray )
      cType = ValType( aArray[ n ] )
      do case
         case cType == "A"
              cInfo += ASave( aArray[ n ] )

         case cType == "O"
              cInfo += aArray[ n ]:Save()

         otherwise
              cInfo += ( cType + I2Bin( Len( uData := cValToChar( uData ) ) ) + ;
                         uData )
      endcase
   next

return "A" + I2Bin( 2 + Len( cInfo ) ) + I2Bin( Len( aArray ) ) + cInfo

//----------------------------------------------------------------------------//

static function ARead( cInfo )

   local nPos := 1, nLen, n
   local aArray, cType, cBuffer

   nLen   = Bin2I( SubStr( cInfo, nPos, 2 ) )
   nPos  += 2
   aArray = Array( nLen )

   for n = 1 to Len( aArray )
      cType = SubStr( cInfo, nPos++, 1 )
      nLen  = Bin2I( SubStr( cInfo, nPos, 2 ) )
      nPos += 2
      cBuffer = SubStr( cInfo, nPos, nLen )
      nPos += nLen
      do case
         case cType == "A"
              aArray[ n ] = ARead( cBuffer )

         case cType == "O"
              aArray[ n ] = ORead( cBuffer )

         case cType == "C"
              aArray[ n ] = cBuffer

         case cType == "D"
              aArray[ n ] = CToD( cBuffer )

         case cType == "L"
              aArray[ n ] = ( cBuffer == "T" )

         case cType == "N"
              aArray[ n ] = Val( cBuffer )
      endcase
   next

return aArray

//----------------------------------------------------------------------------//

METHOD Load( cInfo ) CLASS TMenuItem

   local nPos := 1, nProps, n, nLen
   local cData, cType, cBuffer

   nProps = Bin2I( SubStr( cInfo, nPos, 2 ) )
   nPos += 2

   for n = 1 to nProps
      nLen  = Bin2I( SubStr( cInfo, nPos, 2 ) )
      nPos += 2
      cData = SubStr( cInfo, nPos, nLen )
      nPos += nLen
      cType = SubStr( cInfo, nPos++, 1 )
      nLen  = Bin2I( SubStr( cInfo, nPos, 2 ) )
      nPos += 2
      cBuffer = SubStr( cInfo, nPos, nLen )
      nPos += nLen
      do case
         case cType == "A"
              OSend( Self, "_" + cData, ARead( cBuffer ) )

         case cType == "O"
              OSend( Self, "_" + cData, ORead( cBuffer ) )

         case cType == "C"
              if Left( cData, 2 ) == "On"
                 OSend( Self, "_" + cData, { | oWnd, oMenuItem | OSend( oWnd, cBuffer, oMenuItem ) } )
              else
              OSend( Self, "_" + cData, cBuffer )
              endif
//              OSend( Self, "_" + cData, cBuffer )

         case cType == "L"
              OSend( Self, "_" + cData, cBuffer == "T" )

         case cType == "N"
              OSend( Self, "_" + cData, Val( cBuffer ) )
      endcase
   next

return nil

//----------------------------------------------------------------------------//

METHOD cCaption( cText ) CLASS TMenuItem

   if PCount() > 0
      ::SetPrompt( cText )
   else
      return ::cPrompt
   endif

return nil

//----------------------------------------------------------------------------//

METHOD SetCadImg( uVal ) CLASS TMenuItem
Local   cChar := ""
DEFAULT uVal  := ::cCharBmp

if ValType( uVal ) = "N"
   if uVal >= 255
      cChar := HB_UTF8CHR( uVal )
   else
      if uVal > 0
         cChar := HB_UTF8CHR( uVal )  //Chr( uVal )
      endif
   endif
else
   if ValType( uVal ) = "B"
      cChar := Eval( uVal, Self )
   else
      cChar := uVal
   endif
endif
::cCharBmp  := cChar

return cChar

//----------------------------------------------------------------------------//
