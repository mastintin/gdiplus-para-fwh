// GdiPlus support (c) FiveTech Software

#define STRICT
#include <windows.h>
#include <algorithm>
using std::min;
using std::max;

#define PI 3.14159265359

#include <hbapi.h>
#include <windows.h>
#include <hbapiitm.h>
#include <string>
#include <math.h>

#include <fwh.h>

//#define GDIPVER 0x0110

//#pragma option -w-hid
#pragma warn -hid
#include <gdiplus.h>
#pragma warn .hid
//#pragma option -w-hid.


#include <gdiplusimaging.h>

extern "C"
{
LPWSTR UTF8toUTF16( LPCSTR utf8 );

}

#ifndef _WIN64
  #define hc_parnl( i )  ( (HANDLE) hb_parnl( i ) )
  #define hc_retnl( l )  hb_retnl( (LONG) l )
#else
  #define hc_parnl( i )  ( (HANDLE) hb_parnll( i ) )
  #define hc_retnl( l )  hb_retnll( (LONGLONG) l )
#endif

#include <fwh.h>

using namespace Gdiplus;

//------------------------------------------------------------------------------
//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSHIMGGETPROPNUM )
{

 Bitmap * image = ( Bitmap * ) hb_parptr( 1 );

 // required size of the buffer that will receive those property items.
 UINT totalBufferSize;
 UINT numProperties;
 image->GetPropertySize(&totalBufferSize, &numProperties);

 // Allocate the buffer that will receive the property items.
// PropertyItem* pAllItems = (PropertyItem*)malloc( totalBufferSize );

 // Fill the buffer.
// image->GetAllPropertyItems( totalBufferSize, numProperties, pAllItems );

// delete pAllItems ;

 hb_retni(numProperties ) ;
}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMGGETPROPORD )
{

 Bitmap * image  = new Bitmap(  AnsiToWide( ( char * ) hb_parc( 1 )  ) ) ;

 int nOrd =   hb_parni( 2 ) ;

 // required size of the buffer that will receive those property items.
 UINT totalBufferSize;
 UINT numProperties;
 image->GetPropertySize(&totalBufferSize, &numProperties );

 // Allocate the buffer that will receive the property items.
 PropertyItem* pAllItems = (PropertyItem*)malloc(totalBufferSize);

  // Fill the buffer.
 image->GetAllPropertyItems(totalBufferSize, numProperties, pAllItems );


 int nID =  pAllItems[ nOrd ].id  ;

 free( pAllItems );
 delete image ;
 hb_retni( nID ) ;

}

//------------------------------------------------------------------------------
//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSHIMGGETPROPID )
{

 Bitmap * image = ( Bitmap * ) hb_parptr( 1 );

 int nId =   hb_parni( 2 ) ;

 UINT size = image->GetPropertyItemSize( nId );

 PropertyItem* propertyItem = (PropertyItem*)malloc(size);
 image->GetPropertyItem( nId, size, propertyItem );

 LPCSTR string ;

 int nLen ;
 int nLong ;
 long* ptrLong ;

 if( propertyItem->type == PropertyTagTypeASCII )
 {

  string   = static_cast<char*>(propertyItem->value);
  hb_retc( string );

 }
 else
 {
    switch ( propertyItem->type ){
      case 1:
         hb_retl( ( bool ) propertyItem->value ) ;
         break;
       case 3:

           ptrLong = (long*)( propertyItem->value );

           hb_reta( 4 );
           hb_storvni( propertyItem->id,  -1, 1 );
           hb_storvni( nLong, -1, 2 );
           hb_storvni(  propertyItem->type, -1, 3 );

           hb_storvni( ptrLong[0], -1, 4 );

         break;
      case 10:
         hb_retnl( ( long ) propertyItem->value ) ;
         break;
      case 5:

           nLong = ( int ) propertyItem->length ;
           nLen = (int)( nLong/8 ) *2 ;

           ptrLong = (long*)( propertyItem->value );

           hb_reta( 3 + nLen );
           hb_storvni( propertyItem->id,  -1, 1 );
           hb_storvni( nLong, -1, 2 );
           hb_storvni(  propertyItem->type, -1, 3 );

           for (int p = 0; p < nLen; p++)
            {
               hb_storvnl( ptrLong[p], -1, p+4 );
            }
            break;
      default:
        hb_retc( "" );
         break;
      }
    }

delete propertyItem;

}

//------------------------------------------------------------------------------


HB_FUNC( GDIPLUSHIMGSETPROPID )
{

 Bitmap * image = ( Bitmap * ) hb_parptr( 1 );
 int nId =   hb_parni( 2 ) ;

 char * cValue  =  ( char * ) hb_parc( 3 );

  char  propertyValue[ 100 ]  ;
  strcpy(propertyValue, cValue );

  int  len = sizeof(propertyValue)  ;

   PropertyItem* propertyItem = new PropertyItem;
   propertyItem->value =  propertyValue ;
   propertyItem->id = nId ;
   propertyItem->length = len ;  // string length including NULL terminator
   propertyItem->type = PropertyTagTypeASCII;
   image->SetPropertyItem(propertyItem);

}

//------------------------------------------------------------------------------


 HB_FUNC( GDIP_HBMPFROMFILE )
{

  FILE * fil = fopen (  hb_parc(1) , "rb" ) ;
  fseek ( fil , 0 , SEEK_END ) ;
  int filesize = ftell ( fil ) ;

  fseek ( fil , 0 , SEEK_SET ) ;
  HGLOBAL hglobal = GlobalAlloc ( GMEM_MOVEABLE , filesize ) ;

  char * adr = (char *)GlobalLock ( hglobal ) ;
  int nbytes = fread ( adr , 1 , filesize , fil ) ;
  fclose ( fil ) ;

  if ( nbytes != filesize )
      {
       MessageBox( GetActiveWindow(), "fallo", "No carga la imagen", 0x30 );
      } ;

  LPSTREAM pstm = NULL ;
  GlobalUnlock ( hglobal ) ;

 CreateStreamOnHGlobal ( hglobal, TRUE, &pstm ) ;

 Bitmap  *original = new  Bitmap( pstm,FALSE );

  hb_retptr( original );

}

//------------------------------------------------------------------------------



/*
#ifdef  GDIPVER >= 0x0110

 HB_FUNC( GDIPLUSBLURIMAGE )
{

   Bitmap * myImage = ( Bitmap * ) hb_parptr( 1 );

   float nRadio = hb_parnl( 2 );
   bool lExpandEdge = hb_parl( 3 );

   int srcWidth = myImage->GetWidth();
   int srcHeight = myImage->GetHeight();

 //  RectF srcRect(0.0f, 0.0f, srcWidth, srcHeight);

   BlurParams myBlurParams;
   myBlurParams.expandEdge = lExpandEdge;
   myBlurParams.radius = nRadio;

   Blur myBlur;
   myBlur.SetParameters(&myBlurParams);

   Bitmap * newImage =  new Bitmap(srcWidth, srcHeight, PixelFormat32bppPARGB );

   Bitmap::ApplyEffect(&myImage, 1, &myBlur, NULL, NULL, &newImage);

   delete myImage ;

   hb_retptr( newImage );

}

HB_FUNC( GDIPLUSBRIGHTCONTRASIMAGE)
{

 Bitmap * myImage = ( Bitmap * ) hb_parptr( 1 );
 int bright = hb_parnl( 2 );
 int Contrast = hb_parnl( 3 );

 int srcWidth = myImage->GetWidth();
 int srcHeight = myImage->GetHeight();

 BrightnessContrast bricon ;
 BrightnessContrastParams briConParams;

 briConParams.brightnessLevel = bright ;
 briConParams.contrastLevel = Contrast ;

 bricon.SetParameters( &briConParams );


   Bitmap * newImage =  new Bitmap( srcWidth, srcHeight, PixelFormat32bppPARGB );

   Bitmap::ApplyEffect(&myImage, 1, &bricon, NULL, NULL, &newImage);

   delete myImage ;

   hb_retptr( newImage );

}

//------------------------------------------------------------------------------


HB_FUNC( GDIPLUSSHARPENIMAGE )
{

 Bitmap * myImage = ( Bitmap * ) hb_parptr( 1 );

 float nRadio = hb_parnl( 3 );
 int nAmount = hb_parnl( 2 );

 int srcWidth = myImage->GetWidth();
 int srcHeight = myImage->GetHeight();

   SharpenParams mySharParams;

   mySharParams.amount = nAmount;
   mySharParams.radius = nRadio;

   Sharpen myShar;
   myShar.SetParameters(&mySharParams);


   Bitmap * newImage =  new Bitmap( srcWidth, srcHeight, PixelFormat32bppPARGB );

   Bitmap::ApplyEffect(&myImage, 1, &myShar, NULL, NULL, &newImage);

   delete myImage ;

   hb_retptr( newImage );

}

#endif
*/
//------------------------------------------------------------------------------
/*
static Bitmaptoclipboard( (HBITMAP)hBitmap, (HWND) hWnd )  // bmptoclipboard
{

if ( OpenClipboard( hWnd ) )
{
    EmptyClipboard();

    DIBSECTION ds;
    GetObject( hBitmap, sizeof(DIBSECTION), &ds);

    //make sure compression is BI_RGB
    ds.dsBmih.biCompression = BI_RGB;

    //Convert DIB to DDB
    HDC hdc = GetDC(NULL);
    HBITMAP hbitmap_ddb = CreateDIBitmap(hdc, &ds.dsBmih, CBM_INIT,
            ds.dsBm.bmBits, (BITMAPINFO*)&ds.dsBmih, DIB_RGB_COLORS);
    ReleaseDC(NULL, hdc);

    SetClipboardData(CF_BITMAP, hbitmap_ddb);
    CloseClipboard();
    DeleteObject(hbitmap_ddb);

}

}
  */
//------------------------------------------------------------------------------



