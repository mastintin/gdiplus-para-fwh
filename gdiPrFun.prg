#include "FiveWin.ch"
#include "Slider.ch"

static nVar1, nvar2, nvar3
static nVar4, nvar5, nvar6, nvar7

static cfile

Function MainGDIPLUS ()
local oWnd
local oImg
local oSayT, cTexto
local oSayR, cR
local osayG, cG
local oSayB, cB

local osay
local hdc
local xText, nLen
local aSlide := {=>}

LOCAL oBmp
LOCAL aDatos:= {}

 cfile := cgetfile("*.*")

 if empty( cfile)
    return .f.
 ENDIF

 xText := getFabricanteCamara( cfile  ) +Chr(13)
 xText += getmodeloCamara( cfile  ) +Chr(13)
 xtext += getExposicionImagen( cfile ) +Chr(13)
 xText += getAperturaDiafragma( cfile) + Chr(13)
 xtext += getcopyrightImagen ( cfile ) + Chr(13)
 xtext += getlatitudImagen( cfile  ) +Chr(13)
 xtext += getLongitudImagen( cfile) +Chr(13)
 xtext += getaltitudImagen ( cfile ) +Chr(13 )

 pausa( xtext )


 oBmp:=GDIBmp():new()
 oBmp:hbmp := GDIP_HBMPFROMFILE( cfile )

 AAdd( aDatos,{ "fabricante" , getFabricanteCamara( oBmp, "", .f. )}  )
 AAdd( aDatos,{ "modelo" , getmodeloCamara( oBmp, "" , .f. )  } )
 AAdd( aDatos,{ "Exposicion" , getExposicionImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "Apertura Diafragma" , getAperturaDiafragma( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "copyright" , getcopyrightImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "latitud" , getlatitudImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "longuitud" , getLongitudImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "Altitud" , getaltitudImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "Fecha captura" , GetFechaCapturaImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "Fecha Modificacion" , GetFechaModificacionImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "SoftWare usado" , GetSoftWareImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "Distancia Focal Real" , GetDistanciaFocalRealImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "Datos Objetivo" , GetDatosObjetivoImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "Direccion disparo" , GetDireccionDisparoImagen( oBmp, "", .f. ) }  )

 AAdd( aDatos,{ "Representacion color" , GetICCColorImagen( oBmp, "", .f. ) }  )
 AAdd( aDatos,{ "Programa de disparo" , GetProgExposicionImagen( oBmp, "", .f. ) }  )

 oBmp:END()


 xbrowser aDatos


return nil

//----------------------------------------------------------------------------//


Function GetImageAllProp( cImage )

local nLen
local i , n
local aDatos := {}
local xText := ""
local nProp
local nLenProp
local ntype
local aRegDat


LOCAL nId
LOCAL xValue
LOCAL oBmp:=GDIBmp():new()

  oBmp:hbmp := GDIP_HBMPFROMFILE( cImage  )

   nLen := GDIPLUSHIMGGETPROPNUM( oBmp:hbmp )

For i=0 TO nLen

   nId := GDIPLUSIMGGETPROPORD( oBmp:hbmp, i )

   xValue := GDIPLUSHIMGGETPROPID ( oBmp:hbmp, nId )

   nProp := dectoHex( nId )
   nLenPro := 1

   IF Empty ( xValue )
      xText := " desconocido"
   ENDIF

   IF ValType( xValue) == "L"
      xText := ltoc(xValue)

   endif

   IF ValType ( xValue ) == "A"
      xText := ""
      nLenPro := Len( aRegDat )- 3
      nType    := aRegDat [3]
      For n=4 TO Len( aRegDat )
          xText += AllTrim(Str(aRegDat[n] ) ) + "/"
      next
   ENDIF

   AAdd( aDatos, { nProp, xText, nLenProp } )
 next

 oBmp:END()

Return aDatos

//------------------------------------------------------------------------------
//------------------------------------------------------------------------------

FUNCTION GetGenProperties( cImage, cText, nId, lExitbmp )

   LOCAL auxText

   LOCAL oBmp

   DEFAULT lExitbmp := .t.
   DEFAULT cText := ""

  IF ValType( cImage ) == "O"
      oBmp := cImage
   ELSE
      oBmp := GDIBmp():new()
      oBmp:hbmp := GDIP_HBMPFROMFILE( cImage )
   endif

   auxText := GDIPLUSHIMGGETPROPID(  oBmp:hbmp, nId  )

   IF lExitbmp
      oBmp:END()
   endif

   IF Empty ( auxText )
      auxText := " desconocido"
   ENDIF

   IF ValType( auxText ) == "A"
      cText := auxText
   ELSEIF ValType( auxText) == "L"
      cText := auxText
   ELSE
      cText += auxText
   endif

RETURN cText

//------------------------------------------------------------------------------
//------------------------------------------------------------------------------

FUNCTION GetModeloCamara( cImage, cText, lExitbmp )

   DEFAULT cText :=  "Modelo Camara: "

   cText += GetGenProperties(cImage, cText, 272, lExitbmp )

RETURN cText

 //------------------------------------------------------------------------------

FUNCTION GetFabricanteCamara( cImage, cText, lExitbmp )

    DEFAULT  cText :=  "Fabricante Camara: "

    cText +=  GetGenProperties( cImage, cText, 271, lExitbmp )

RETURN cText

//------------------------------------------------------------------------------

FUNCTION GetFechaCapturaImagen( cImage, cText, lExitbmp )

    DEFAULT  cText :=   " Fecha captura : "

    cText +=  GetGenProperties( cImage, cText, 36867, lExitbmp )

RETURN cText
//------------------------------------------------------------------------------

FUNCTION GetFechaModificacionImagen( cImage, cText, lExitbmp )

    DEFAULT  cText :=   " Fecha modificacion : "

    cText +=  GetGenProperties( cImage, cText, 306, lExitbmp )

RETURN cText


FUNCTION GetICCColorImagen( cImage, cText, lExitbmp )

 LOCAL auxText

    DEFAULT  cText :=   "Representacion color"

    auxText := GetGenProperties( cImage, cText, 34675, lExitbmp )

    IF ValType( auxText ) == "C"
       cText += auxText
    else
       IF  GetGenProperties( cImage, cText, 34675, lExitbmp )
           cText += " embebido"
       ELSE
           cText += "no asignado"
       endif
    endif

RETURN cText

//------------------------------------------------------------------------------

FUNCTION GetProgExposicionImagen( cImage, cText,  lExitbmp )

  LOCAL aDatos
  LOCAL nProg

   DEFAULT cText :=  "Programa de disparo: "

   aDatos :=  GetGenProperties( cImage, "", 34850, lExitbmp )

   nProg := aDatos[4]

  IF nProg == 0
     cText += " no definido"
  elseIF nProg == 1
     cText += " manual"
  elseIF nProg == 2
     cText += " normal"
   elseIF nProg == 3
     cText += " prioridad a apertura"
   elseIF nProg == 4
      cText += " prioridad a velocidad"
   elseIF nProg == 5
     cText += " programa creativo"
   elseIF nProg == 6
     cText += " programa de accion"
   elseIF nProg == 7
     cText += " retrato"
   elseIF nProg == 8
     cText += " paisaje"
   ENDIF

RETURN cText



//------------------------------------------------------------------------------


FUNCTION GetExposicionImagen( cImage, cText,  lExitbmp )

  LOCAL aDatos

   DEFAULT cText :=  "Exposición: "

  aDatos :=  GetGenProperties( cImage, "", 33434, lExitbmp )

  cText += AllTrim( Str(aDatos[4] ) ) + "/" + AllTrim(Str(aDatos[5] ) ) + " s"

RETURN cText

//------------------------------------------------------------------------------


FUNCTION GetDatosObjetivoImagen( cImage, cText,  lExitbmp )

   LOCAL aDatos
   LOCAL auxText , auxValor1, auxValor2


   DEFAULT cText :=  "Objetivo : "

   aDatos :=  GetGenProperties( cImage, "", 17194, lExitbmp )

   IF ValType( aDatos ) == "A"


      pausa( Len( aDatos)  )

      auxValor1 := aDatos[4]/aDatos[5]
      auxValor2 := aDatos[6]/aDatos[7]
      IF auxValor1 == auxValor2
         auxText := AllTrim( Str( auxValor1 )) + " mm."
      ELSE
         auxText := AllTrim( Str( auxValor1 )) + "/" + AllTrim( Str( auxValor2 ))  + " mm."
      ENDIF
      cText+= auxText

      auxValor1 := aDatos[8]/aDatos[9]
      auxValor2 := aDatos[10]/aDatos[11]
      IF auxValor1 == auxValor2
         auxText :=  " f./" + AllTrim( Str( auxValor1 ))
      ELSE
         auxText := " f./" + AllTrim( Str( auxValor1 )) + "/" + AllTrim( Str( auxValor2 ))
      ENDIF
      cText+= auxText


   ELSE
     cText+= aDatos
   endif



RETURN cText

//------------------------------------------------------------------------------





//------------------------------------------------------------------------------

FUNCTION GetDistanciaFocalRealImagen( cImage, cText,  lExitbmp )

  LOCAL aDatos

   DEFAULT cText :=  "Distancia Focal Real: "

  aDatos :=  GetGenProperties( cImage, "", 37386, lExitbmp )

  cText += AllTrim( Str(aDatos[4]/aDatos[5] ) ) + " mm"

RETURN cText

//------------------------------------------------------------------------------

FUNCTION GetLatitudImagen( cImage, cText,  lExitbmp )

  LOCAL aDatos
  LOCAL auxText

   DEFAULT cText :=  "Latitud: "

   auxText:=  GetGenProperties( cImage, , 1, lExitbmp )

    IF ( auxText ) $ "NS"
      cText+= auxText
   endif

   aDatos:=  GetGenProperties( cImage,, 2, lExitbmp )

   IF ValType( aDatos ) == "A"

      cText+= " "+ AllTrim(Str(aDatos[4] ) )+"º " + ;
                   AllTrim(Str( aDatos[6]) )+"' "+ ;
                   AllTrim( Str(  aDatos[8]/ aDatos[9], 9,4 ) ) + "'' "
   ELSE
      cText +=  " Desconocida"
   endif

RETURN cText
//------------------------------------------------------------------------------


FUNCTION GetSoftWareImagen( cImage, cText, lExitbmp )

    DEFAULT  cText :=  " SoftWare Usado "

    cText +=  GetGenProperties( cImage, cText, 11, lExitbmp )

RETURN cText


//------------------------------------------------------------------------------

FUNCTION GetLongitudImagen( cImage, cText,  lExitbmp )

  LOCAL aDatos
  LOCAL auxText

   DEFAULT cText :=  "Longuitud: "

   auxText:=  GetGenProperties( cImage, , 3, lExitbmp )

   IF ( auxText ) $ "WE"
      cText+= auxText
   endif

   aDatos:=  GetGenProperties( cImage,, 4, lExitbmp )

   IF ValType( aDatos ) == "A"

      cText+= " "+ AllTrim(Str(aDatos[4] ) )+"º " + ;
                   AllTrim(Str( aDatos[6]) )+"' "+ ;
                   AllTrim( Str(  aDatos[8]/ aDatos[9], 9,4 ) ) + "'' "
   ELSE

     cText+=  " Desconocida"
   endif

RETURN cText

//------------------------------------------------------------------------------


FUNCTION GetAltitudImagen( cImage, cText,  lExitbmp )

  LOCAL aDatos
  LOCAL auxText

   DEFAULT cText :=  "Altitud: "

   auxText := GetGenProperties( cImage, , 5, lExitbmp )

   IF ValType( auxText) == "L"
      if auxText
         auxText := " sobre el nivel del mar"
      ELSE
         auxText := " bajo el nivel del mar"
      endif
   ELSE
       auxText := ""
   ENDIF

   aDatos:=  GetGenProperties( cImage,, 6, lExitbmp )

   IF ValType( aDatos ) == "A"
      cText+= " "+ AllTrim(Str(aDatos[4]/aDatos[5] ) )+" m. " + AuxText
   else
      cText += " Desconocida"
   endif

RETURN cText

//------------------------------------------------------------------------------

FUNCTION GetDireccionDisparoImagen( cImage, cText,  lExitbmp )

  LOCAL aDatos
  LOCAL auxText

   DEFAULT cText :=  "Direccion disparo: "

   auxText := GetGenProperties( cImage, , 11, lExitbmp )

   IF ValType( aDatos ) == "A"
      cText+= " "+ AllTrim(Str(aDatos[4]/aDatos[5] ) )+" ª "
   else
      cText += " Desconocida"
   endif

RETURN cText


//------------------------------------------------------------------------------

FUNCTION GetAperturaDiafragma( cImage, cText,  lExitbmp )

  LOCAL aDatos

   DEFAULT cText :=  "Apertura diafragma: "

   aDatos :=  GetGenProperties( cImage, "", 33437, lExitbmp )

   cText += "f/"+ AllTrim(Str( aDatos[4]/aDatos[5], 9, 1 ) )

RETURN cText


//------------------------------------------------------------------------------

FUNCTION GetCopyrightImagen( cImage, cText, lExitbmp )

   DEFAULT cText := "Copyright Imagen: "

    cText :=  GetGenProperties( cImage, cText, 33432, lExitbmp )

RETURN cText

//------------------------------------------------------------------------------


FUNCTION SetCopyrightImagen( cImage, lExitbmp )

  LOCAL oBmp

  DEFAULT lExitbmp := .t.

  IF ValType( cImage ) == "O"
     oBmp := cImage
  ELSE
     oBmp:= GDIBmp():new()
     oBmp:hbmp := GDIP_HBMPFROMFILE( cImage )
  endif

  GDIPLUSHIMGSETPROPID( oBmp:hbmp, 33432, cText )

  oBmp:save( cImage  )

   IF lExitbmp
      oBmp:END()
   endif

RETURN nil


//------------------------------------------------------------------------------

Function GetDatImageProp( cImage , nProp  )

   local aDatos :=  GetImageAllProp( cImage )
   local n := ASCAN( aDatos, { |aVal| aVal[1] == nProp } )
   local aDatProp := aDatos[n]

RETURN aDatProp

//------------------------------------------------------------------------------

Function setDefault( aSlide, oImg, oSayT )

aSlide["saturacion"]:set( 100 )
aSlide["contraste"]:set( 50 )
aSlide["brillo"]:set( 50 )
aSlide["tamano"]:set( 48 )
aSlide["rojo"]:set( 0 )
aSlide["verde"]:set( 255 )
aSlide["azul"]:set( 0  )

 oBmpCreaSphera( oImg, oSayT, .f. )

Return nil




Function oBmpCreaSphera( oImg, osayT, lSave )
local hBmpOld := oImg:hBitmap
local hPalOld := oImg:hPalette
//local ohBmp
local hBmp := 0
local cSave:= ""
local ohBmp:= GDIBmp():new()

local nTop := 0
local nLeft := 0
local nWidth  := nVar4
local nHeight := nVar4

   // msginfo( "Tama¦o "+ alltrim(str(nWidth)) +"x" + alltrim(str(nHeight))+" px"  )
    oSayT:setText( "Tamano "+ alltrim(str(nWidth)) +"x" + alltrim(str(nHeight))+" px" )



 //  ohbmp:Set32Bits(.t.)
 //  ohbmp:SetPixeltoAlpha(0,0)



    ohbmp:hBmp := GdiPlusCreaSphera( Nil, nTop, nLeft, nWidth, nHeight, 255, nVar5, nVar6, nVar7 , .t., .t. )

   // ohbmp:hBmp := GDIPLUSBLURIMAGE(  ohbmp:hBmp, 4 , .t. )

 //  ohbmp:hBmp := GDIPLUSSHARPENIMAGE(  ohbmp:hBmp, 50  , 3 )


 // msginfo(nvar5 )
 //   msginfo(nvar6 )
 //    msginfo(nvar7 )

   ohbmp:SetSaturationColorMatrix( nVar1/200 )
   ohbmp:setContrastColorMatrix( nVar2-50 )
   ohbmp:SetBrightColorMatrix( nVar3-50 )

 //   ohbmp:Resize( nWidth,nHeight )

 //  ohbmp:save( "susu.png" )


   hBmp := ohBmp:GetGDIHbitmap()

 /*

   if lsave
      cSave:= cGetfile("graba","*.*")
      cSave:= alltrim(cSave)
      if Upper(right(csave,3)) == "GIF"
      //   GDIPLUSSAVEOCTREEGIF( ohbmp:hbmp, cSave )
      else
         ohbmp:save(cSave )
      endif
   endif

 */

   ohBmp:End()


 oImg:hBitmap  := hBmp
 oImg:hPalette := 0

  if ! Empty( hBmpOld )
     PalBmpFree( hBmpOld, hPalOld )
 endif

  oImg:HasAlpha()
  oImg:refresh()

RETURN nil


Function Gdi_CursorFromFile( cfile, nFrame  )

local hCur := CURSOR_FROMFILE( cfile )
local hGdiBmp

   if ICON_FRAMES( hCur) == 0
      DeleteObject( hCur )
      hCur := ICON_EXEREAD( cfile )
      hGdiBmp := GDIPLUSIMAGEFROMICO( hCur )
      msginfo(1)
   else

      msginfo(2)

    hGdiBmp := ICON_GETFRAME( hCur, nFrame )

   msginfo(3)

 // msginfo( GDIPLUSIMAGEISALPHA(hGdiBmp) )

 // GDIPLUSIMAGEPIXSETALPHA(hGdiBmp, 0,0 , 0 )
  //     msginfo(hGdiBmp)
  //  hGdiBmp := GDIPLUSIMAGEGETBMPALPHA(hGdiBmp )

   endif


   DeleteObject( hCur )

   Return hGdiBmp

//------------------------------------------------------------------------------

Function GetPropertyValueRational( PropertyItemLength, PropertyItemValue )

    local abytProperty
    local nNumerator
    local nDenominator
    local RetStr := ""
    local nItem
    local nCount

    local cstring
    local cNumerador := ""
    local cDenominador := ""

     nCount = PropertyItemLength / 8

    cString := AllTrim(SubStr( Str( PropertyItemValue) ,1 , PropertyItemLength - 1 ) )
    For nItem = 0 To nCount - 1
       cNumerador := AllTrim( SubStr( cString,nItem*8, 4  ) )
       cDenominador := AllTrim( SubStr( cString,nItem*8+4 , 4  ) )
       RetStr += cNumerador +"/"+ cDenominador
    Next

  /*
    CopyMemory( bytProperty(0), @PropertyItemValue, PropertyItemLength )

    For nItem = 0 To nCount - 1

        CopyMemory(nNumerator, abytProperty(nItem * 8), 4)
        CopyMemory(nDenominator, abytProperty((nItem * 8) + 4), 4)

        RetStr = RetStr + AllTrim(Str(nNumerator)) + "/" + AllTrim(Str(Denominator)) + " "

    Next

    Erase bytProperty
 */
Return RetStr




