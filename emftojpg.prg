#include "FiveWin.ch"



Function main()

   LOCAL cdirIni := "C:\Users\mastintin\Desktop\emf"  //cFilePath( GetModuleFileName( GetInstance() ) )+ space(20)
   LOCAL cDirFin := cDirIni
   local oDlg, oFont
   LOCAL oGet1, oGet2, oGet3
   LOCAL oMeter
   LOCAL nActual:= 0
   LOCAL ctitle := "Creación de JPG"
   LOCAL aFiles
   LOCAL osayFiles
   LOCAL npix := 24
   LOCAL ocbx2, cCbx2 := "PNG"
   local obnt1,obnt2
   local cTemp
   local oGet4,cVar4 := Space(10)
   
   DEFINE FONT oFont NAME "Verdana" SIZE 0, -12

   DEFINE DIALOG oDlg FROM 2, 2 TO 324, 560 PIXEL TITLE cTitle FONT ofont
   
   
   @  10,20 SAY " Directorio Origen" SIZE 140 , 20 pixel
   @  20,20 Get oGet1 VAR cDirIni OF oDlg  SIZE 240 , 12 pixel   ;
            Action ( if( !empty( cTemp := cGetDir("Escoge el directorio con los EMF", cDirIni ) ),;
                    	::VarPut( PadR( lower( cTemp ), 128 ) ),),;
                    	 	aFiles := Directory(alltrim(cDirIni)+"\*.emf"),;
                    	  oSayFiles:setText( " Ficheros selecionados : "+ AllTrim(Str( Len(aFiles) ))  ),;
                    	   Eval( oGet1:bValid ) ) ;
            VALID ( if ( !IsDirectory( cDirIni ),.f. , .T.  ) );   
            UPDATE        	 
                  
                            

   @  40,20 SAY " Directorio Destino" SIZE 140 , 20 pixel
   @  50,20 Get oGet2 VAR cDirFin OF oDlg  SIZE 240 , 12 pixel   ;
            Action ( if( !empty( cTemp := cGetDir("Escoge los directorio con las imagenes", cDirFin ) ),;
                    	::VarPut( PadR( lower( cTemp ), 128 ) ),),;
                    	 Eval( oGet2:bValid ) ) ;
            VALID ( if ( !IsDirectory( alltrim(cDirFin) ),.f. , .T. ) );   
            UPDATE        	 
             
 //  @  70,20 SAY " Tamaño ( en pix. )" SIZE 80 , 20 pixel
 //  @  80,20 Get oGet3 VAR npix PICTURE "999" OF oDlg  SIZE 60 , 11 pixel

       
   @ 100,20 SAY osayFiles PROMPT " Ficheros selecionados: "  SIZE 240 , 20 pixel
   @ 110,20 METER oMeter VAR nActual TOTAL 100 OF oDlg SIZE 240, 12 pixel


   @ 135,20 BTNBMP oBnt1 OF oDlg  SIZE 100 , 20   ;
       PROMPT "Crear"  ;
        2007 ;
      ACTION ( aFiles := Directory(alltrim(cDirIni)+"\*.emf") ,;
      oMeter:SetTotal(Len(afiles)) ,;
      genera( aFiles, alltrim(cDirIni), alltrim(cDirFin), oMeter )   )


    @ 135,155 BTNBMP oBnt2 OF oDlg  SIZE 100 , 20   ;
      PROMPT "Salir"  ;
      2007 ;
      ACTION oDlg:End()

    ACTIVATE DIALOG oDlg CENTER

 //  oFont:end()


 RETURN nil

FUNCTION genera( aFiles ,cDirIni, cDirFin, oMeter )
   LOCAL i
   LOCAL cName
  
     GdiPlusStartup()
   
   FOR i= 1 TO Len( aFiles)
      cName := AllTrim(cFileNoExt( aFiles[i,1] ) )
      NewEMFtoJPG( alltrim(cDirIni+"\"+aFiles[i,1]) ,alltrim( cDirFin +"\"+cName+".jpg") )
      oMeter:Set(i)
   next

  GdiPlusShutdown()
  
RETURN nil




