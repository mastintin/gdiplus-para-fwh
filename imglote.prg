#include "FiveWin.ch"


Function main()

   LOCAL cdirIni := GetCurDir()  //cFilePath( GetModuleFileName( GetInstance() ) )+ space(20)
   LOCAL cDirFin := cDirIni
   local oDlg, oFont
   LOCAL oGet1, oGet2, oGet3
   LOCAL oMeter
   LOCAL nActual:= 0
   LOCAL ctitle := "Creación de png"
   LOCAL aFiles
   LOCAL osayFiles
   LOCAL npix := 24
   LOCAL oCbx1,cCbx:= "ancho"
   LOCAL ocbx2, cCbx2 := "PNG"
   local obnt1,obnt2
   local cTemp
   local oGet4,cVar4 := Space(10)
   
   DEFINE FONT oFont NAME "Verdana" SIZE 0, -12

   DEFINE DIALOG oDlg FROM 2, 2 TO 324, 560 PIXEL TITLE cTitle FONT ofont
   
   
   @  10,20 SAY " Directorio Origen" SIZE 140 , 20 pixel
   
   @  20,20 Get oGet1 VAR cDirIni OF oDlg  SIZE 240 , 12 pixel   ;
            Action ( if( !empty( cTemp := cGetDir("Escoge el directorio con las imagenes", cDirIni ) ),;
                    	::VarPut( PadR( lower( cTemp ), 128 ) ),),;
                    	 	aFiles := Directory(alltrim(cDirIni)+"\*.*"),;
                    	  oSayFiles:setText( " Ficheros selecionados : "+ AllTrim(Str( Len(aFiles) ))  ),;
                    	   Eval( oGet1:bValid ) ) ;
            VALID ( if ( !IsDirectory( alltrim(cDirIni) ),.f. , .T.  ) );   
            UPDATE        	 
   
               
                            

   @  40,20 SAY " Directorio Destino" SIZE 140 , 20 pixel
   @  50,20 Get oGet2 VAR cDirFin OF oDlg  SIZE 240 , 12 pixel   ;
            Action ( if( !empty( cTemp := cGetDir("Escoge el directorio con las imagenes", cDirFin ) ),;
                    	::VarPut( PadR( lower( cTemp ), 128 ) ),),;
                    	 Eval( oGet2:bValid ) ) ;
            VALID ( if ( !IsDirectory( alltrim(cDirFin) ), .f. , .T. ) );   
            UPDATE        	 
             
   @  70,20 SAY " Tamaño ( en pix. )" SIZE 80 , 20 pixel
   @  80,20 Get oGet3 VAR npix PICTURE "999" OF oDlg  SIZE 60 , 11 pixel

   @ 70,85 SAY " lado maestro "  SIZE 50 , 20 pixel
   @ 80,85 COMBOBOX oCbx1 VAR cCbx ITEMS { "ancho","alto" }  SIZE 50 , 90 pixel

   @ 70,140 SAY " Formato Salida "  SIZE 55 , 20 pixel
   @ 80,140 COMBOBOX oCbx2 VAR cCbx2 ITEMS { "PNG","JPG","TIF","GIF","BMP" }  SIZE 55 , 90 pixel
   
   @ 70,200 SAY " Inicio nombre "  SIZE 60 , 20 pixel
   @ 80,200 GET oGet4 VAR cVar4 SIZE 60 , 11 pixel
      
   @ 100,20 SAY osayFiles PROMPT " Ficheros selecionados: "  SIZE 240 , 20 pixel
   @ 110,20 METER oMeter VAR nActual TOTAL 100 OF oDlg SIZE 240, 12 pixel


   @ 135,20 BTNBMP oBnt1 OF oDlg  SIZE 100 , 20   ;
       PROMPT "Crear"  ;
        2007 ;
      ACTION ( aFiles := Directory(alltrim(cDirIni)+"\*.*") ,;
      oMeter:SetTotal(Len(afiles)) ,;
      generapng( aFiles, cDirIni, cDirFin, npix, oCbx1:nAt , AllTrim(cCbx2), oMeter, cVar4 )   )


    @ 135,155 BTNBMP oBnt2 OF oDlg  SIZE 100 , 20   ;
      PROMPT "Salir"  ;
      2007 ;
      ACTION oDlg:End()

    ACTIVATE DIALOG oDlg CENTER

   oFont:end()


 RETURN nil

FUNCTION generapng( aFiles ,cDirIni, cDirFin, npix , nAt, cCbx2, oMeter, cIniNombre )
   LOCAL i
   LOCAL cName
   LOCAL nWidth,nHeight
   
   cIniNombre:= alltrim(cIniNombre)
   
   IF nAt == 1
      nWidth := npix
   ELSE
      nHeight:= npix
   endif
  
   FOR i= 1 TO Len( aFiles)
      cName := AllTrim(cFileNoExt( aFiles[i,1] ) )
      GDIPlusResizeImage( alltrim(cDirIni)+"\"+aFiles[i,1] , ;
                          alltrim(cDirFin) +"\"+cIniNombre +cName+"."+Lower(cCbx2),;
                          nWidth, nHeight, .t. )
      oMeter:Set(i)
   next

RETURN nil


