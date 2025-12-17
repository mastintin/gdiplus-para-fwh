// GdiPlus support (c) FiveTech Software

#pragma warning( disable : 4800 )


#define STRICT
#include <windows.h>
#include <algorithm>
using std::min;
using std::max;

#include <hbapi.h>
#include <windows.h>
//#include <gdiplus.h>
#include <hbapiitm.h>
#include <string>
#include <math.h>

#pragma option -w-hid
#include <gdiplus.h>
#pragma option -w-hid.


#ifndef __GNUC__
   #include <gdiplusimaging.h>
#else
   #include <gdiplus/gdiplusimaging.h>
#endif


extern "C"
{
LPWSTR UTF8toUTF16( LPCSTR utf8 );
LPWSTR AnsiToWide(  char *  );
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

//extern Bitmap * CreateGif( Bitmap * pSource ) ;

GdiplusStartupInput gdiplusStartupInput;
ULONG_PTR   gdiplusToken;

//----------------------------------------------------------------------------//

 HB_FUNC( GDIPLUSGETGRAFHDC )
{
  Graphics * graphics = ( Graphics * ) hb_parptr( 1 );

  HDC ghdc = graphics->GetHDC();
  hc_retnl( ghdc );

}

//----------------------------------------------------------------------------//

 HB_FUNC( GDIPLUSRELEASEGRAFHDC )
{
    Graphics * graphics = ( Graphics * ) hb_parptr( 1 );
    HDC ghdc = ( HDC ) hc_parnl( 2 );

   graphics->ReleaseHDC(ghdc);
 }

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSGRAPHSCALETRANSFORM)
{
	Graphics * graphics = ( Graphics * )hb_parptr( 1 ));
	 int nScale  =  hb_parni( 2 );
   graphics->ScaleTransform( nScale/100, nScale/100 ) ;  
}

//----------------------------------------------------------------------------//
/*
  InterpolationModeDefault = 0x00,
  InterpolationModeLowQuality = 0x01,
  InterpolationModeHighQuality = 0x02,
  InterpolationModeBilinear = 0x03,
  InterpolationModeBicubic = 0x04,
  InterpolationModeNearestNeighbor = 0x05,
  InterpolationModeHighQualityBilinear = 0x06,
  InterpolationModeHighQualityBicubic = 0x07
*/
HB_FUNC( GDIPLUSSETINTERPOLATIONBICUBIC )
{
   Graphics * graphics = ( Graphics * ) hb_parptr( 1 );
   graphics->SetInterpolationMode( InterpolationModeBicubic  );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSCREATEPOINTF )
{
   float nLeft = ( float ) hb_parni( 1 );
   float nTop  = ( float ) hb_parni( 2 );
   hb_retptr( new PointF( nLeft , nTop ) );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGESETPIXCOLOR )
{
   Bitmap * newImage = ( Bitmap * ) hb_parptr( 1 );

   int nX =  hb_parni( 2 );
   int nY =  hb_parni( 3 );
   Color clr = Color( hb_parni( 4 ), hb_parni( 5 ), hb_parni( 6 ), hb_parni( 7 ) );
   newImage->SetPixel(nX, nY, clr );
}


//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSCREATEPATHGRADIENTBRUSH )
{
   GraphicsPath * graphicPath = ( GraphicsPath * ) hb_parptr( 1 );
   PathGradientBrush * pthGrBrush =  new PathGradientBrush( graphicPath );
   hb_retptr( pthGrBrush );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSNEWTEXTUREBRUSH )
{
   Bitmap * newImage = ( Bitmap * ) hb_parptr( 1 );
   hb_retptr( new TextureBrush( newImage ) );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSSETWRAPTEXTUREBRUSH )
{
   TextureBrush * Brush = ( TextureBrush * ) hb_parptr( 1 );
   int ntype = hb_parni( 2 )  ;

   if ( ntype == 0 )
        Brush->SetWrapMode( WrapModeTile ) ;
   if ( ntype == 1 )
        Brush->SetWrapMode( WrapModeTileFlipX ) ;
   if ( ntype == 2 )
        Brush->SetWrapMode( WrapModeTileFlipY ) ;
   if ( ntype == 3 )
        Brush->SetWrapMode( WrapModeTileFlipXY ) ;
   if ( ntype == 4 )
        Brush->SetWrapMode( WrapModeClamp ) ;

}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSPENSIZE )
{
   Pen * pen = ( Pen * ) hb_parnl( 1 );
   pen->SetWidth( ( float ) hb_parnd( 2 ) );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSSETTILETEXTUREBRUSH )
{
   TextureBrush * Brush = ( TextureBrush * ) hb_parptr( 1 );
   Brush->SetWrapMode( WrapModeTile ) ;
 }

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSSETFLIPYTEXTUREBRUSH )
{
   TextureBrush * Brush = ( TextureBrush * ) hb_parptr( 1 );
   Brush->SetWrapMode( WrapModeTileFlipY ) ;
 }

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSSETFLIPXTEXTUREBRUSH )
{
   TextureBrush * Brush = ( TextureBrush * ) hb_parptr( 1 );
   Brush->SetWrapMode( WrapModeTileFlipX ) ;
 }

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSSETFLIPXYTEXTUREBRUSH )
{
   TextureBrush * Brush = ( TextureBrush * ) hb_parptr( 1 );
   Brush->SetWrapMode( WrapModeTileFlipXY ) ;
 }

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSSETCLAMPTEXTUREBRUSH )
{
   TextureBrush * Brush = ( TextureBrush * ) hb_parptr( 1 );
   Brush->SetWrapMode( WrapModeClamp ) ;
 }

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSROTATEPATH )
{

   GraphicsPath * graphicPath = ( GraphicsPath * ) hb_parptr( 1 );
   Matrix * transformMatrix = new Matrix();

   float angle =  hb_parnd( 4 ) ; //180.0f

   transformMatrix->Reset();
   transformMatrix->RotateAt( angle , PointF( hb_parni( 2 ), hb_parni( 3 )) );

   graphicPath->Transform(transformMatrix);

}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSCREATEIMAGEFROMFILE )
{

   Bitmap * oldImage =  new Bitmap(  (LPCWSTR) hb_parc(1)  );
   int nWidth =  oldImage->GetWidth()  ;
   int nHeight =   oldImage->GetHeight() ;

   Bitmap * newImage =  new Bitmap(nWidth, nHeight, PixelFormat32bppPARGB );

   Graphics * graphics = new Graphics( newImage ) ;
   graphics->DrawImage( oldImage ,0, 0, nWidth, nHeight);

   delete oldImage ;
   delete graphics ;

   hb_retptr( newImage );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSCREATEIMAGE32FORMAT )
{
   int width  =  hb_parni( 1 );
   int height =  hb_parni( 2 );

   Bitmap * newImage =  new Bitmap( width, height,  PixelFormat32bppPARGB );
   hb_retptr( newImage );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGESAVE )
{
  Bitmap * newImage = ( Bitmap * )  hb_parptr( 1 );
  CLSID cClsid ;

//  std::string str = hb_parc(2) ;
//  std::wstring wstr (str.begin(), str.end());
//  LPWSTR file = (LPWSTR) wstr.c_str();
  
  LPWSTR file =   AnsiToWide( ( char * ) hb_parc( 2 ) );
  LPWSTR identificador = AnsiToWide( ( char * ) hb_parc( 3 ) );
  
//  LPWSTR identificador =  (LPWSTR) hb_parc(3);
  int nStatus;
  
  CLSIDFromString( identificador, &cClsid ) ;
  nStatus = newImage->Save( file , &cClsid, NULL);
  hb_retl( ( nStatus != 0 ? FALSE : TRUE ) );
  	
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGESAVEQUALITY )
{

   long quality =  hb_parnl(4) ;
   CLSID  EncoderQuality ;
   int nStatus;


   CLSIDFromString( L"{1D5BE4B5-FA4A-452D-9CDD-5DB35105E7EB}", &EncoderQuality ) ;
   EncoderParameters encoderParameters;

   encoderParameters.Count = 1;
   encoderParameters.Parameter[0].Guid = EncoderQuality ;
   encoderParameters.Parameter[0].Type = EncoderParameterValueTypeLong;
   encoderParameters.Parameter[0].NumberOfValues = 1;
   encoderParameters.Parameter[0].Value = &quality ;

  Bitmap * newImage = ( Bitmap * )  hb_parptr( 1 );

  CLSID cClsid ;

//  std::string str = hb_parc(2) ;
//  std::wstring wstr (str.begin(), str.end());
//  LPWSTR file = (LPWSTR) wstr.c_str();

  LPWSTR file =   AnsiToWide( ( char * ) hb_parc( 2 ) );
  
//  LPWSTR identificador =  (LPWSTR) hb_parc(3);
 LPWSTR identificador = AnsiToWide( ( char * ) hb_parc( 3 ) );

  CLSIDFromString( identificador, &cClsid ) ;
  nStatus = newImage->Save( file , &cClsid, &encoderParameters );
  hb_retl( ( nStatus != 0 ? FALSE : TRUE ) );
  	
}

//----------------------------------------------------------------------------//


HB_FUNC( GDIPLUSIMAGEROTATEANGLE )
{
  Bitmap * original = ( Bitmap * ) hb_parptr( 1 );

  float nAngle = hb_parnl( 2 );
  bool lAdjust = hb_parl( 3 );
  int interpolation = hb_parni( 4 );
  
  int nWidth  = original->GetWidth()  ;
  int nHeight = original->GetHeight() ;

  float radians = (2 * 3.1416 * nAngle )/360;

  float cosine = cos(radians);
  float sine   = sin(radians);

  if ( cosine < 0.0F )
       cosine =  - cosine ;
 
  if ( sine < 0.0F )
       sine =  - sine ;

  float Point1x = ( - nHeight*sine );
  float Point1y = ( nHeight*cosine );
  float Point2x = ( nWidth*cosine - nHeight*sine );
  float Point2y = ( nHeight*cosine + nWidth*sine );
  float Point3x = ( nWidth*cosine );
  float Point3y = ( nWidth*sine );

  float minx = min(Point1x,min(Point2x,Point3x));
  float miny = min(Point1y,min(Point2y,Point3y));

  minx = min( (float)0, minx );
  miny = min( (float)0, miny );

  float maxx = max( Point1x, max( Point2x, Point3x ) );
  float maxy = max( Point1y, max( Point2y, Point3y ) );

  int nNewWidth  = (int) ceil( fabs(maxx) - minx )  ;
  int nNewHeight = (int) ceil( fabs(maxy) - miny )  ;

  float nDif1 =  nNewWidth/2  - nWidth/ 2 ;
  float nDif2 =  nNewHeight/2 - nHeight/ 2 ;
  
  float scaleX = ( float )  nWidth / nNewWidth  ;
  float scaleY = ( float )  nHeight / nNewHeight ;
  
  Bitmap* newImage ;
    
  if ( lAdjust )
  	  newImage  = new Bitmap( nWidth , nHeight , original->GetPixelFormat() );   
  else	  
      newImage  = new Bitmap( nNewWidth , nNewHeight , original->GetPixelFormat() );   // recorta algo la imagen

  Graphics * graphics = new Graphics( newImage );
  
 // graphics->Clear(Color::Blue ) ;
 
  
 // graphics->SetInterpolationMode( InterpolationModeHighQualityBicubic );
 
  switch ( interpolation ){
      case 0:
        graphics->SetInterpolationMode( InterpolationModeDefault );
      case 1:
        graphics->SetInterpolationMode( InterpolationModeLowQuality );
      case 2:
        graphics->SetInterpolationMode( InterpolationModeHighQuality );
      case 3:
        graphics->SetInterpolationMode( InterpolationModeBilinear );
      case 4:
        graphics->SetInterpolationMode( InterpolationModeBicubic );
      case 5:
        graphics->SetInterpolationMode( InterpolationModeNearestNeighbor );
      case 6:
        graphics->SetInterpolationMode( InterpolationModeHighQualityBilinear );
      case 7:
        graphics->SetInterpolationMode( InterpolationModeHighQualityBicubic );
      default:
        graphics->SetInterpolationMode( InterpolationModeHighQualityBicubic );
  }

 
    
  graphics->TranslateTransform( (float)newImage->GetWidth() / 2.0f, (float)newImage->GetHeight() / 2.0f );
  graphics->RotateTransform( nAngle );
  graphics->TranslateTransform(-(float)newImage->GetWidth()/ 2.0f, -(float)newImage->GetHeight() / 2.0f );
  
  if ( lAdjust )
  	 graphics->ScaleTransform(scaleX, scaleY ) ;    
  
  Rect recorte (  nDif1 , nDif2,  nWidth,  nHeight );	
  graphics->DrawImage(original, recorte );

   delete original ;
   delete graphics ;

hb_retptr( newImage );

}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMAGESCALE )
{
  Bitmap * original = ( Bitmap * ) hb_parptr( 1 );
 
  float nScale = ( hb_parnl( 2 ) ) ;
  bool lAdjust = hb_parl( 3 );
 
  int nWidth  = original->GetWidth()  ;
  int nHeight = original->GetHeight() ;
 
  int nNewWidth  = ( int )  nWidth / (100/nScale)  ;
  int nNewHeight = ( int )  nHeight / (100/nScale) ;
 
  float nDif1 = ( nWidth /2 ) - ( nNewWidth/2) ;
  float nDif2 = ( nHeight /2 ) - ( nNewHeight/2);
  
  Bitmap* newImage ;
    
  if (! lAdjust )
  	  newImage  = new Bitmap( nWidth , nHeight , original->GetPixelFormat() );   
  else	  
      newImage  = new Bitmap( nNewWidth , nNewHeight , original->GetPixelFormat() );   // recorta algo la imagen

  Graphics * graphics = new Graphics( newImage );
  
 // graphics->Clear(Color::Blue ) ;
  
  graphics->SetInterpolationMode( InterpolationModeHighQualityBicubic );
   
  if (! lAdjust ) 
  graphics->TranslateTransform( nDif1, nDif2 );
  
  graphics->ScaleTransform( nScale/100, nScale/100 ) ;    
  
  Rect recorte (  0 , 0,  nWidth,  nHeight );	
  graphics->DrawImage(original, recorte );

   delete original ;
   delete graphics ;

   hb_retptr( newImage );

 }

HB_FUNC( GDIPLUSIMAGEGETPIXFORMATSIZE )
{
   Bitmap * newImage = ( Bitmap * ) hb_parptr( 1 );
   int nSize = GetPixelFormatSize( newImage->GetPixelFormat() );
   hb_retni( nSize );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSCREATECOLOR )
{
   Color clr = Color( hb_parni( 1 ), hb_parni( 2 ), hb_parni( 3 ), hb_parni( 4 ) );
   ARGB argb = clr.GetValue();
   hb_retnl( argb );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGELOADFROMMEMORY )
{
   void const *lpData = hb_parc( 1 ) ;
   DWORD dwSize       = hb_parni( 2 ) ;
   HGLOBAL hgImage;
   IStream *isImage   = NULL;
   Bitmap *pbmImage   = NULL;
   
   hgImage = GlobalAlloc( GMEM_MOVEABLE, dwSize );
   if( hgImage )
   {
      CopyMemory( GlobalLock( hgImage ), lpData, dwSize );
      GlobalUnlock( hgImage );
      CreateStreamOnHGlobal( hgImage, FALSE, &isImage );
      if( isImage )
      {
         pbmImage = Bitmap::FromStream( isImage );
         isImage->Release();
      }
      GlobalFree( hgImage );
   }

   hb_retptr( pbmImage );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSNEWPEN )
{
   Color clr = Color( hb_parni( 1 ), hb_parni( 2 ), hb_parni( 3 ), hb_parni( 4 ) );
   hb_retptr( new Pen( clr ) );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGEPIXSETALPHA )
{
   Bitmap * newImage = ( Bitmap * ) hb_parptr( 1 );
   int nX =  hb_parni( 2 );
   int nY =  hb_parni( 3 );
   int nAlpha =  hb_parni( 4 );
   Color pixelColor;
   Color newColor ;

   newImage->GetPixel(nX, nY, &pixelColor );
   newColor = Color( nAlpha ,pixelColor.GetR() , pixelColor.GetG(), pixelColor.GetB()) ;
   newImage->SetPixel(nX, nY, newColor );

}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMAGEISALPHAFROMFILE )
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

 Bitmap *newImage = new  Bitmap( pstm,FALSE );

 PixelFormat pf  = newImage->GetPixelFormat() ;

 GlobalFree( hglobal );
 pstm->Release();
 delete newImage ;

 if ( IsAlphaPixelFormat( pf ) )
          hb_retl( (bool) true );
 else
 {
    if ( pf == PixelFormat32bppRGB )
        hb_retl( (bool) true );
     else
        hb_retl( (bool) false );
  }

 }

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMAGEISALPHA )
{
  Bitmap * newImage = ( Bitmap * ) hb_parptr( 1 );

  PixelFormat pf    = newImage->GetPixelFormat();

 if ( IsAlphaPixelFormat( pf ) )
          hb_retl( (bool) true );
 else
 {
    if ( pf == PixelFormat32bppRGB )
        hb_retl( (bool) true );
     else
        hb_retl( (bool) false );
  }
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGESETRESOLUTION )
{
  float nDensity = hb_parnd(2) ;
  Bitmap * newImage = ( Bitmap * ) hb_parptr( 1 );
           newImage->SetResolution( nDensity, nDensity );
 }

//----------------------------------------------------------------------------//
/*
HB_FUNC( GDIPLUSIMAGEBRIGHTCONTRAS)
{

   typedef struct {
  INT brightnessLevel;
  INT contrastLevel;
} BrightnessContrastParams;



 Bitmap * newImage = ( Bitmap * ) hb_parptr( 1 );
 int bright = hb_parnl( 2 );
 int Contrast = hb_parnl( 3 );
 UINT srcWidth = newImage->GetWidth();
 UINT srcHeight = newImage->GetHeight();

 BrightnessContrast bricon = BrightnessContrast();

 BrightnessContrastParams briConParams;

 briConParams.brightnessLevel = bright ;
 briConParams.contrastLevel = Contrast ;

 bricon->SetParameters( briConParams );

// newImage->ApplyEffect(&briCon, &rectOfInterest);

}
*/


HB_FUNC( GDICURSORFROMFILE )
{
	
	LPCTSTR pName = ( LPCTSTR ) hb_parc( 1 ) ;
  
  HCURSOR m_cur = (HCURSOR)LoadImage(NULL, pName ,IMAGE_CURSOR, 0, 0, 
                                         LR_LOADFROMFILE|LR_DEFAULTSIZE); 
                                         
   hb_retnl( ( HB_LONG )m_cur ) ;                                       

}

//----------------------------------------------------------------------------//

//-------------------------vamos aqui  ---------------------------------------//

HB_FUNC( GDIPLUSIMAGELFROMSTR )
{

 void const *lpData = hb_parc(1) ;

 DWORD dwSize   =  hb_parni(2) ;
 HGLOBAL hgImage;
 LPSTREAM pstm = NULL ;

   hgImage = GlobalAlloc( GMEM_ZEROINIT | GMEM_MOVEABLE, dwSize);

   char * adr = (char *)GlobalLock ( hgImage ) ;
   CopyMemory( adr, lpData, dwSize);

   GlobalUnlock(hgImage);
   CreateStreamOnHGlobal ( hgImage, TRUE, &pstm ) ;
   // CreateStreamOnHGlobal(hgImage, FALSE, &isImage );

   Bitmap  *original = new  Bitmap( pstm,FALSE );

   int nWidth  = original->GetWidth()  ;
   int nHeight = original->GetHeight() ;
   Bitmap* newImage  = new Bitmap( nWidth, nHeight, PixelFormat32bppPARGB );
   Graphics * graphics = new Graphics( newImage );
   graphics->DrawImage( original ,0, 0, nWidth, nHeight);
   delete graphics ;
   delete original ;
   GlobalFree(hgImage);
   pstm->Release();

 hb_retptr( newImage );

}

//----------------------------------------------------------------------------//

static Bitmap * BitmapFromAlphaBmp( Bitmap * original )  // trabajo para no perder el alpha ....
{

    int nWidth  = original->GetWidth()  ;
    int nHeight = original->GetHeight() ;

    Rect rect(0, 0, nWidth, nHeight);

    BitmapData bmpData;

    original->LockBits(&rect, ImageLockModeRead, original->GetPixelFormat(), &bmpData );

    byte* imgPtr = (byte*)(bmpData.Scan0) ;

    int bheight = bmpData.Height;
    int bwidth  = bmpData.Width;
    int bstride = bmpData.Stride;

    Bitmap * newImage = new Bitmap( bwidth, bheight, bstride, PixelFormat32bppARGB, imgPtr );

    nWidth  = newImage->GetWidth()  ;
    nHeight = newImage->GetHeight() ;

    Bitmap* result  = new Bitmap( nWidth, nHeight, newImage->GetPixelFormat() );
    Graphics * graphics = new Graphics( result );
    graphics->DrawImage( newImage ,0, 0, nWidth, nHeight);

    original->UnlockBits( &bmpData ) ;

    delete original ;
    delete newImage ;
    delete graphics ;

  return result ;

}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMAGEFROMICO )
{
 HICON hIcon = ( HICON ) hc_parnl( 1 ) ;

 ICONINFO ii ;
 GetIconInfo(hIcon, &ii);
 BITMAP bmp;
 GetObject(ii.hbmColor, sizeof(bmp), &bmp);

 Bitmap * temp = new Bitmap(ii.hbmColor, NULL);

 DeleteObject(ii.hbmColor);
 DeleteObject(ii.hbmMask);

 Bitmap* newImage =  BitmapFromAlphaBmp( temp ) ;

 hb_retptr( newImage );

}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGELOADCACHEDFILE )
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

 Bitmap *original = new  Bitmap( pstm,FALSE );

 Bitmap * result ;
 Graphics * graphics ;

 int nWidth  = original->GetWidth()  ;
 int nHeight = original->GetHeight() ;

 PixelFormat pf = original->GetPixelFormat();

 if ( pf == PixelFormat32bppRGB  )  // si es alphaBmp
 {
   result  = BitmapFromAlphaBmp(  original ) ;
 }
 else
  {
   if ( ( pf & PixelFormatIndexed ) != 0 )
    {
      if ( ( pf & PixelFormatAlpha ) != 0 )
         {
      pf = PixelFormat32bppPARGB ;
     // MessageBox( GetActiveWindow(), "alfa" ,"alfa", 0x30 );
    }
    else
    {
     //   MessageBox( GetActiveWindow(), "index" ,"index", 0x30 );
     pf= PixelFormat32bppRGB ;
    }
 }

 result  = new Bitmap( nWidth, nHeight, pf );

 graphics = new Graphics( result );
 graphics->DrawImage( original ,0, 0, nWidth, nHeight);

 }

 delete graphics ;
 delete original ;

 GlobalFree( hglobal );
 pstm->Release();

 hb_retptr( result );

}

//----------------------------------------------------------------------------//

/*
HB_FUNC( GDIPLUSIMAGELOADALPHABMP )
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
 int nWidth  = original->GetWidth()  ;
 int nHeight = original->GetHeight() ;

 Bitmap *result = new Bitmap( nWidth, nHeight, PixelFormat32bppPARGB );

 Rect rect(0, 0, nWidth, nHeight);

 BitmapData srcData;
 BitmapData resData;

 original->LockBits(&rect, ImageLockModeRead, original->GetPixelFormat(), &srcData);
 result->LockBits(&rect, ImageLockModeWrite, result->GetPixelFormat(), &resData);

 int* srcScan0 = (int*)srcData.Scan0;
 int* resScan0 = (int*)resData.Scan0;
 int numPixels = srcData.Stride / 4 * srcData.Height;

 for (int p = 0; p < numPixels; p++)
         {
            resScan0[p] = srcScan0[p];
         }


 original->UnlockBits( &srcData ) ;
 result->UnlockBits( &resData ) ;


 delete original ;
 GlobalFree( hglobal );
 pstm->Release();

 hb_retptr( result );

}
*/

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGELOADPNGFROMSTR )
{

    void const *lpData = hb_parc(1) ;

     DWORD dwSize   =  hb_parni(2) ; // hb_parclen( 1 ) ; //
     HGLOBAL hgImage;
   IStream *isImage  = NULL;
   Bitmap  *pbmImage = NULL;

   hgImage = GlobalAlloc( GMEM_ZEROINIT | GMEM_MOVEABLE, dwSize);
   if ( hgImage )
   {
        CopyMemory(GlobalLock(hgImage), lpData, dwSize);
        GlobalUnlock(hgImage);
        CreateStreamOnHGlobal(hgImage, FALSE, &isImage );
        if ( isImage )
        {
             pbmImage = new  Bitmap(isImage);
             isImage->Release();
         }
        GlobalFree(hgImage);
    }

    if ( pbmImage ) hb_retnl( (HB_LONG) pbmImage ); else hb_retnl( 0L );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGELOADPNGFROMRESOURCES )
{

 void const *lpData ;
 DWORD dwSize    ;
 HGLOBAL hgImage;
 IStream *isImage  = NULL;
 Bitmap  *pbmImage = NULL;

 LPCTSTR pName = ( LPCTSTR ) hb_parc( 2 ) ;

 LPCTSTR pType = MAKEINTRESOURCE( hb_parni( 3 ) ) ;
 HMODULE hInst = ( HINSTANCE ) hb_parnl( 1 ) ;

 HRSRC hResource = FindResource( hInst, pName, pType);

 if (!hResource)
      hb_retl( FALSE );

 dwSize = SizeofResource(hInst, hResource);

 if (!dwSize)
       hb_retl( FALSE );

  lpData = LockResource(  LoadResource (hInst, hResource ) );
  if (!lpData)
         hb_retl( FALSE );

  hgImage = GlobalAlloc( GMEM_ZEROINIT | GMEM_FIXED, dwSize);

  // hgImage = GlobalAlloc(GHND, dwSize);
  //  hgImage = GlobalAlloc( GMEM_FIXED, dwSize);
  //  hgImage = GlobalAlloc(GMEM_MOVEABLE,dwSize );

  if(hgImage)
   {
        CopyMemory(GlobalLock(hgImage), lpData, dwSize );
        GlobalUnlock(hgImage);
        CreateStreamOnHGlobal(hgImage, FALSE, &isImage );
        if(isImage)
        {
           pbmImage = Bitmap::FromStream(isImage);
           isImage->Release();
        }
        GlobalFree(hgImage);
   }

 hb_retptr( pbmImage );

}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSEMFTOJPG )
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

 Metafile * original  = new Metafile( pstm ) ;

 LPWSTR filefin =   AnsiToWide( ( char * ) hb_parc( 2 ) );
 
 long quality  =  hb_parnl(3) ;
 double nDensity =  hb_parnl(4) ;

 int nWidth  =  original->GetWidth()  ;
 int nHeight =  original->GetHeight() ;

 CLSID  EncoderQuality ;

  double nAlto ;
  double nAncho ;

  if ( nWidth > nHeight )
     {
       nAlto  = ( 210 * nDensity ) / 25.4  ;
       nAncho = ( 297 * nDensity ) / 25.4  ;
     }
  else
     {
       nAncho =  ( 210 * nDensity) / 25.4  ;
       nAlto  =  ( 297 * nDensity ) / 25.4  ;
     }

  nHeight  = (int) nAlto ;
  nWidth   = (int) nAncho ;


  Bitmap * newImage = new Bitmap(nWidth, nHeight );
           newImage->SetResolution( nDensity, nDensity );

  Graphics * g =  new Graphics( newImage );
  g->Clear( Color::White ) ;
  g->SetSmoothingMode( SmoothingModeAntiAlias );

  g->DrawImage( original,0, 0, nWidth, nHeight);

  CLSIDFromString( L"{1D5BE4B5-FA4A-452D-9CDD-5DB35105E7EB}", &EncoderQuality ) ;
  EncoderParameters encoderParameters;

   encoderParameters.Count = 1;
   encoderParameters.Parameter[0].Guid = EncoderQuality ;
   encoderParameters.Parameter[0].Type = EncoderParameterValueTypeLong;
   encoderParameters.Parameter[0].NumberOfValues = 1;

  encoderParameters.Parameter[0].Value = &quality ;

  CLSID cClsid ;

  CLSIDFromString( L"{557CF401-1A04-11D3-9A73-0000F81EF32E}" , &cClsid ) ;

   newImage->Save( filefin , &cClsid, &encoderParameters );

  delete newImage ;
  delete g ;
  delete original ;
  pstm->Release();

}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSHBMPFROMFILE )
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

 HBITMAP   handle;
 original->GetHBITMAP( Color( 0,0,0 ), &handle );

 delete original ;
 pstm->Release();
 GlobalFree( hglobal );

 hc_retnl( handle );

}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGEGETLASTSTATUS )
{
    Bitmap * newImage = ( Bitmap * ) hb_parptr( 1 );
    Status  nStatus =  newImage -> GetLastStatus() ;
   hb_retni( nStatus );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSCOLORTOALPHA )
{

 Bitmap * original = ( Bitmap * ) hb_parptr( 1 );

  int alpha =  hb_parni( 2 ) ;
  int blue  =  hb_parni( 3 ) ;
  int green =  hb_parni( 4 ) ;
  int red   =  hb_parni( 5 ) ;

 Color clr = Color( alpha , red, green, blue ) ;
 Color newcolor =  Color( 0 , red, green, blue ) ;

 int nWidth  =  original->GetWidth() ;
 int nHeight =  original->GetHeight() ;

 Bitmap * newImage = new Bitmap( nWidth, nHeight  );
 Graphics * gr = new Graphics( newImage );

 //create some image attributes
  ImageAttributes  imageAttributes ;

  ColorMap         colorMap[1];

  colorMap[0].oldColor = clr  ;  // opaque red
  colorMap[0].newColor = newcolor ;

  imageAttributes.SetRemapTable(1, colorMap, ColorAdjustTypeBitmap);

  gr->DrawImage(original, Rect(0, 0, nWidth, nHeight),
           0, 0, nWidth, nHeight, UnitPixel, &imageAttributes );

  //dispose the Graphics object
  delete gr  ;
  delete original ;

  hb_retptr( newImage );

 }

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSIMAGECREATEMATRIX )
{
 ColorMatrix * colorMatrix = new ColorMatrix();
 hb_retptr( colorMatrix );

}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMAGEDELETEMATRIX )
{
 ColorMatrix * colorMatrix =  ( ColorMatrix * )  hb_parptr( 1 );
 delete colorMatrix ;
}

//------------------------------------------------------------------------------

HB_FUNC ( GDIPLUSISANIMATEDGIF )
{

  Bitmap * original = ( Bitmap * ) hb_parptr( 1 );

  UINT nFrame = original->GetFrameDimensionsCount();
  GUID* pDimensionIDs = (GUID*)malloc(sizeof(GUID)*nFrame);
  original->GetFrameDimensionsList(pDimensionIDs, nFrame);
  UINT frameCount = original->GetFrameCount(&pDimensionIDs[0]);

  delete pDimensionIDs;

  hb_retl( ( BOOL ) frameCount > 1 ) ;

}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMGGETFRAMEDIMCOUNT )
{
 Bitmap * original = ( Bitmap * ) hb_parptr( 1 );
 int nFrames = original->GetFrameDimensionsCount();
 hb_retni( nFrames );
}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMGGETFRAMECOUNT )
{
  Bitmap * original = ( Bitmap * ) hb_parptr( 1 );

  UINT nFrame = original->GetFrameDimensionsCount();
  GUID* pDimensionIDs = ( GUID* )malloc( sizeof(GUID)*nFrame );

  original->GetFrameDimensionsList(pDimensionIDs, nFrame);
  UINT frameCount = original->GetFrameCount(&pDimensionIDs[0]);
  delete pDimensionIDs;
  hb_retni( frameCount );
}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMGGETPROPFRAMEDELAY )
{
 Bitmap * image = ( Bitmap * ) hb_parptr( 1 );
 UINT size = image->GetPropertyItemSize(PropertyTagFrameDelay);

 // Allocate a buffer to receive the property item.
 PropertyItem* propertyItem = (PropertyItem*)malloc(size);

  // Get the property item.
 image->GetPropertyItem(PropertyTagFrameDelay, size, propertyItem);

 hb_retnl( ( HB_LONG ) propertyItem );

}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMGGETFRAME )
{
  Bitmap * gifImage = ( Bitmap * ) hb_parptr( 1 );
  int index = hb_parni(2) ;

  UINT nFrame = gifImage->GetFrameDimensionsCount();
  GUID* pDimensionIDs = (GUID*)malloc(sizeof(GUID)*nFrame);
  gifImage->GetFrameDimensionsList(pDimensionIDs, nFrame);

  gifImage->SelectActiveFrame( &pDimensionIDs[0] , index );

  int nWidth  =  gifImage->GetWidth() ;
  int nHeight =  gifImage->GetHeight() ;

  Bitmap * frameImage = new Bitmap( nWidth, nHeight  );
  Graphics * gr = new Graphics( frameImage );

  gr->DrawImage(gifImage, 0, 0, nWidth, nHeight);

  delete pDimensionIDs;
  delete gr ;

  hb_retptr( frameImage );

}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSBMPFROMBRUSH )
{

  int nWidth =  hb_parni( 1 );
  int nHeight = hb_parni( 2 );

  Brush * brush = ( Brush * ) hb_parptr( 3 );
  Bitmap * newImage = new Bitmap(nWidth, nHeight );

  Graphics * g =  new Graphics( newImage );
  g->FillRectangle( brush, 0, 0, nWidth, nHeight );

  delete g ;
  delete brush ;

  hb_retptr( newImage );

}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSBMPEMPTY )
{
  int nWidth  = hb_parni(1)  ;
  int nHeight = hb_parni(2)   ;

  Bitmap* newImage  = new Bitmap( nWidth, nHeight, PixelFormat32bppPARGB ) ;
  hb_retptr( newImage );
 }

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSCAPTURESCREEN )
{
   int nScreenWidth  = GetSystemMetrics( SM_CXSCREEN );
   int nScreenHeight = GetSystemMetrics( SM_CYSCREEN );

   HWND hDesktopWnd = GetDesktopWindow();
   HDC hDesktopDC = GetDC( hDesktopWnd );
   HDC hCaptureDC = CreateCompatibleDC( hDesktopDC );
   HBITMAP hCaptureBitmap = CreateCompatibleBitmap( hDesktopDC, nScreenWidth, nScreenHeight );

   SelectObject( hCaptureDC, hCaptureBitmap );
   BitBlt( hCaptureDC, 0, 0, nScreenWidth, nScreenHeight,
           hDesktopDC,0, 0, SRCCOPY | CAPTUREBLT );

   Bitmap * newImage =  new Bitmap( hCaptureBitmap, NULL );

   ReleaseDC( hDesktopWnd, hDesktopDC );
   DeleteDC( hCaptureDC );
   DeleteObject( hCaptureBitmap );

   hb_retptr( newImage );
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSTEXTTOBMP )
{
  Bitmap * original = ( Bitmap * ) hb_parptr( 1 );

  int nWidth  = original->GetWidth()  ;
  int nHeight = original->GetHeight() ;

  Bitmap * newImage = new Bitmap( nWidth, nHeight );

  Graphics * graphics = new Graphics( newImage );

  LPWSTR string       = AnsiToWide( ( char * ) hb_parc( 2 ) );
  LPWSTR NameFont     = AnsiToWide( ( char * ) hb_parc( 5 ) );

//  LPWSTR string = UTF8toUTF16( hb_parc( 2 ) );

  float nLeft = ( float ) hb_parni( 4 );
  float nTop  = ( float ) hb_parni( 3 );

//  std::string cfont = hb_parc(5) ;
//  std::wstring wcfont (cfont.begin(), cfont.end());
//  LPWSTR NameFont = (LPWSTR) wcfont.c_str();

  FontFamily * famfont = new FontFamily( NameFont ) ;

  Font font( famfont, ( float ) hb_parni( 6 ) );

  Brush * brush = ( Brush * ) hb_parptr( 7 ) ;

  graphics->DrawImage( original ,0, 0, nWidth, nHeight );

  graphics->SetSmoothingMode( SmoothingModeAntiAlias );

  TextRenderingHint hint = TextRenderingHintAntiAlias    ;
  graphics->SetTextRenderingHint( hint );

  graphics->DrawString( string, -1, &font, PointF( nTop, nLeft ), brush );

  delete famfont ;
  delete graphics ;
  delete original ;

  hb_retptr( newImage );

}

//----------------------------------------------------------------------------//

//----------------------------------------------------------------------------//
// FWH adopted functions for implementation of GDI+
//----------------------------------------------------------------------------//

static Rect paramrect( int p )
{
#ifdef __XHARBOUR__
   return Rect( hb_parnl( p, 2 ),  hb_parnl( p, 1 ),  hb_parnl( p, 4 ) -  hb_parnl( p, 2 ),  hb_parnl( p, 3 ) -  hb_parnl( p, 1 )  );
#else
   return Rect( hb_parvnl( p, 2 ), hb_parvnl( p, 1 ), hb_parvnl( p, 4 ) - hb_parvnl( p, 2 ), hb_parvnl( p, 3 ) - hb_parvnl( p, 1 ) );
#endif
}

//----------------------------------------------------------------------------//

static PointF parampoint( int p )
{

#ifdef __XHARBOUR__
   return PointF( hb_parnd( p, 2 ),  hb_parnd( p, 1 ) );
#else
   return PointF( hb_parvnd( p, 2 ), hb_parvnd( p, 1 ) );
#endif

}

//------------------------------------------------------------------------------

Color rgbtoclr( ULONG lRGB )
{
   // ABGR

   if ( lRGB > 0xffffff ) return Color( ( ARGB ) lRGB );
   else
   {
      long r =   ( lRGB & 0x000000ff );
      long g = ( ( lRGB & 0x0000ff00 ) >>  8 );
      long b = ( ( lRGB & 0x00ff0000 ) >> 16 );

      return Color( 255, r, g, b );
   }

}

//----------------------------------------------------------------------------//


static Bitmap * BitmapSetPixtoAlpha( Bitmap * original, int nX, int nY  )
{
  Color pixelColor;
  original->GetPixel(nX, nY, &pixelColor );

  int blue  =  pixelColor.GetB()  ;
  int green =  pixelColor.GetG()  ;
  int red   =  pixelColor.GetR()  ;

  Color newcolor =  Color( 0 , red, green, blue ) ;

 int nWidth  =  original->GetWidth() ;
 int nHeight =  original->GetHeight() ;

  Bitmap * newImage = new Bitmap( nWidth, nHeight  );
  Graphics * gr = new Graphics( newImage );

  //create some image attributes
  ImageAttributes  imageAttributes ;

  ColorMap  colorMap[1];

  colorMap[0].oldColor = pixelColor ;
  colorMap[0].newColor = newcolor ;

  imageAttributes.SetRemapTable( 1, colorMap, ColorAdjustTypeBitmap );


  gr->SetSmoothingMode( SmoothingModeHighQuality );

  gr->DrawImage(original, Rect(0, 0, nWidth, nHeight),
           0, 0, nWidth, nHeight, UnitPixel, &imageAttributes );

        //dispose the Graphics object
  delete gr  ;
  delete original ;

return newImage ;

 }


//------------------------------------------------------------------------------

static Bitmap * BitmapFromStream( LPSTREAM pStream, BOOL bAlpha )
{

   Bitmap  *original = new  Bitmap( pStream, FALSE );
   Bitmap  *newImage;

   int nWidth        = original->GetWidth()  ;
   int nHeight       = original->GetHeight() ;
   PixelFormat pf    = original->GetPixelFormat();
   PixelFormat newpf;

   if ( pf != PixelFormatUndefined && ( ! IsExtendedPixelFormat( pf ) ) )
   {

      if ( bAlpha ) newpf = PixelFormat32bppPARGB;
      else newpf = ( pf == PixelFormat32bppRGB ? PixelFormat32bppPARGB : pf );

      newImage  = new Bitmap( nWidth, nHeight, newpf );

      if ( pf == PixelFormat32bppRGB )  // AlphaBmp: Need to do additional work
      {
         Rect rect( 0, 0, nWidth, nHeight );

         BitmapData srcData;
         BitmapData resData;

         original->LockBits( &rect, ImageLockModeRead,  original->GetPixelFormat(), &srcData);
         newImage->LockBits( &rect, ImageLockModeWrite, newImage->GetPixelFormat(), &resData);

         int* srcScan0 = (int*)srcData.Scan0;
         int* resScan0 = (int*)resData.Scan0;
         int numPixels = srcData.Stride / 4 * srcData.Height;

         for (int p = 0; p < numPixels; p++)
         {
            resScan0[ p ] = srcScan0[ p ];
         }

         original->UnlockBits( &srcData ) ;
         newImage->UnlockBits( &resData ) ;

      }
      else  // Other than AlphaBmp. Straightforward
      {
         Graphics * graphics = new Graphics( newImage );
         graphics->DrawImage( original ,0, 0, nWidth, nHeight);
         delete graphics ;
      }
   }

   delete original ;

   return newImage;
}

//----------------------------------------------------------------------------//

#include <commctrl.h>
#include <commoncontrols.h>

STDAPI SHGetImageList(int iImageList, REFIID riid, void **ppvObj);

HB_FUNC( ICON_EXEREAD )
{
 HICON hico ;
 SHFILEINFO sfi = { 0 };
 LPCTSTR pName = ( LPCTSTR ) hb_parc( 1 ) ;

 SHGetFileInfo(  pName , -1, &sfi, sizeof(sfi), SHGFI_SYSICONINDEX  );

 HIMAGELIST* imageList;
 HRESULT hResult = SHGetImageList( hb_parni( 2 ) , __uuidof(IImageList), (void**)&imageList );

 if(hResult == S_OK) {
   ((IImageList*)imageList)->GetIcon(sfi.iIcon,ILD_NORMAL|ILD_TRANSPARENT , &hico);
  }

 hc_retnl( hico );

}

HB_FUNC( ICON_FROMFILE )
{
 HICON hCur = LoadCursorFromFile(  hb_parc( 1 ) ) ;
 hc_retnl( hCur );

}



HB_FUNC( CURSOR_ISANIMATED )
{

 HCURSOR hCur = ( HCURSOR ) hc_parnl( 1 ) ;	
 
ICONINFO ii ;
 GetIconInfo(hCur, &ii);
 BITMAP bmp;
 GetObject(ii.hbmColor, sizeof(bmp), &bmp);

 
 Bitmap * temp = new Bitmap(ii.hbmColor,NULL);

 DeleteObject(ii.hbmColor);
 DeleteObject(ii.hbmMask);

	 	
	 Graphics * gfx = new Graphics( temp );
	 HDC hdc = gfx->GetHDC();
	 BOOL    isAnimated ;    
	
	if (!DrawIconEx( NULL, 0, 0, hCur, 0, 0, UINT_MAX, NULL, 0))
      isAnimated = true ;
  else
  isAnimated = false ;

	 gfx->ReleaseHDC(hdc);
	 delete gfx ;
	 delete temp ;

 hb_retl( (bool) isAnimated );

//----------------------------------------------------------------------------//


HB_FUNC( ICON_FRAMES )
{

//     HICON hCur = LoadCursorFromFile(  hb_parc( 1 ) ) ;
   HICON hCur = ( HICON ) hc_parnl( 1 ) ;
   int frameCount = 0;
   BITMAP bmp;
   ICONINFO ii ;
   GetIconInfo(hCur, &ii);

   BOOL lIcon = ii.fIcon;

   if ( lIcon == TRUE )
       MessageBoxW(0,L"no pfile no pStream",L"es un icono",MB_OK);

   GetObject(ii.hbmColor, sizeof(bmp), &bmp);

   int imageweight= bmp.bmWidth;
   int imageheight= ii.hbmColor ? bmp.bmHeight : bmp.bmHeight / 2;

   DeleteObject(ii.hbmColor);
   DeleteObject(ii.hbmMask);


  //  int frame = 0;
    Bitmap* bm  = new Bitmap( imageweight, imageheight ) ;
      Graphics * gfx = new Graphics( bm );

     HDC hdc = gfx->GetHDC();
     int success = 1;
     while (success != 0)
         {
            success = DrawIconEx(hdc, 0, 0, hCur, imageweight, imageheight, frameCount,
             0, DI_NORMAL);
            if (success != 0)
            {
               frameCount++;
            }
         }
         gfx->ReleaseHDC(hdc);

       hb_retni( frameCount );
}

//------------------------------------------------------------------------------

HB_FUNC( ICON_GETFRAME )
{

  HCURSOR hCur = ( HCURSOR ) hc_parnl( 1 ) ;
  int frame = hb_parni( 2 ) ;

   BITMAP bmp;
   ICONINFO ii ;
   GetIconInfo(hCur, &ii);

   BOOL lIcon = ii.fIcon;

  if ( lIcon == TRUE )
       MessageBoxW(0,L"no pfile no pStream",L"es un icono",MB_OK);

   GetObject(ii.hbmColor, sizeof(bmp), &bmp);

   int imageweight= bmp.bmWidth;
   int imageheight= ii.hbmColor ? bmp.bmHeight : bmp.bmHeight / 2;


   Bitmap* temp  = new Bitmap( imageweight, imageheight ) ;


   DeleteObject(ii.hbmColor);
   DeleteObject(ii.hbmMask);

   //  int frame = 0;

      Graphics * gfx = new Graphics( temp );

     HDC hdc = gfx->GetHDC();

     if ( frame == 0 )
     {
        DrawIcon(hdc, 0, 0, hCur);
    }
    else
       {
            DrawIconEx(hdc, 0, 0, hCur, imageweight, imageheight, 0 ,
             (HBRUSH)RGB(255, 255, 255),  DI_NORMAL | DI_COMPAT | DI_DEFAULTSIZE);
      }
     gfx->ReleaseHDC(hdc);

  hb_retptr( temp );

 }

//----------------------------------------------------------------------------//

HB_FUNC ( GDIPLUSCREASPHERA )
{

   float nLeft = ( float) hb_parnd( 2 );
   float nTop =  ( float) hb_parnd( 3 );
   float nWidth =  ( float) hb_parnd( 4 );
   float nHeight = ( float) hb_parnd( 5 );

   int nW = (int) nWidth ;
   int nH = (int) nHeight ;


  bool lImage = hb_parl( 11 ) ;

  Graphics * graphics ;
   Bitmap* newImage ;

  if ( lImage == TRUE )
     {
     newImage  = new Bitmap( nW, nH );
     graphics = new Graphics( newImage );

     nLeft = 1 ;
     nTop  = 1 ;
     nWidth = nWidth-2 ;
     nHeight = nHeight-2  ;
     }
     else
        {
         graphics = new Graphics( ( HDC ) hb_parnl( 1 )  );
        }



// Graphics * graphics = new Graphics( ( HDC ) hb_parnl( 1 )  );

 graphics->SetSmoothingMode(  SmoothingModeAntiAlias );


 GraphicsPath * graphicPath = new GraphicsPath() ;



  Color clr =  Color( hb_parni( 6 ), hb_parni( 7 ), hb_parni( 8 ), hb_parni( 9 ) ) ;

  graphicPath->AddEllipse( nLeft-( nHeight / 2) , nTop -( nWidth / 1.75), nWidth*2, nHeight*2 );
  PathGradientBrush * Brush = new PathGradientBrush( graphicPath ) ;

  Brush->SetCenterColor( clr );

  Color clr2 = Color( 255,0,0,0 );

  int nAlpha =  clr.GetAlpha() - 80 ;


  int blue1  =  clr.GetB()  ;
  int green1 =  clr.GetG()  ;
  int red1   =  clr.GetR()  ;

  int blue2  =  clr2.GetB()  ;
  int green2 =  clr2.GetG()  ;
  int red2   =  clr2.GetR()  ;


  int blue3 = ( blue1 * nAlpha + blue2 * (255 - nAlpha )) / 255 ;
  int green3 = ( green1 * nAlpha + green2 * (255 - nAlpha )) / 255 ;
  int red3 = ( red1 * nAlpha + red2 * (255 - nAlpha)) / 255 ;

  Color clrFore = Color( nAlpha ,red3, green3, blue3 );

  int nLen = 1 ;
  Color cols[ ] = { clrFore  } ;

  Brush->SetSurroundColors( cols, &nLen );

  graphics->FillEllipse( Brush, nLeft, nTop, nWidth, nHeight );
  graphics->DrawEllipse( new Pen( clrFore ), nLeft, nTop, nWidth, nHeight );

 bool lLight = hb_parl( 10 ) ;

 if ( lLight == TRUE )
    {

       //  MessageBox( GetActiveWindow(), "fallo", "No carga la imagen", 0x30 );

       Rect mRect = Rect(  nLeft+ nHeight / 50 , nTop+ nWidth / 10 , nWidth - nWidth / 5, nHeight / 1.5  );

       clr = Color( 0, 255, 255, 255 ) ;
       clr2 = Color( 204, 255, 255, 255 ) ;

       LinearGradientBrush * LBrush = new LinearGradientBrush( mRect, clr, clr2, LinearGradientModeVertical ) ;
       LBrush->SetWrapMode( WrapModeTileFlipXY ) ;


      REAL factors[3] = { 1.0f, 0.0f, 0.0f };
      REAL positions[3] = {0.0f, 0.6f, 1.0f};
      LBrush->SetBlend(factors, positions, 3);

      graphics->FillEllipse( LBrush, nLeft+ nWidth / 10 ,nTop+ nHeight / 50, nWidth - nWidth / 5, (nHeight / 1.5) - 1 );

      delete LBrush ;


 }

     delete Brush ;
     delete graphicPath ;

    if ( lImage == TRUE )
     {
       delete graphics ;
       hb_retptr( newImage );
    }
   else
     {
       hb_retptr( graphics );
    }

}

//----------------------------------------------------------------------------//

HB_FUNC( GDIP_IMAGEFROMFILE ) // GDIP_ImageFromFile( cFileName ) --> Image * as long or Zero if fails
{
   Bitmap * pImage;

   // Read file contents
   FILE * hFile      = fopen (  hb_parc(1) , "rb" ) ;
   fseek ( hFile , 0 , SEEK_END ) ;
   int   filesize    = ftell ( hFile ) ;

   fseek ( hFile , 0 , SEEK_SET ) ;
   HGLOBAL hMem      = GlobalAlloc ( GHND , filesize ) ;
   int nbytes = fread ( GlobalLock( hMem ) , 1 , filesize , hFile ) ;
   fclose ( hFile ) ;
   GlobalUnlock ( hMem ) ;
   // read finsh

   if ( nbytes == filesize )
   {

      LPSTREAM pStream = NULL ;

      CreateStreamOnHGlobal ( hMem, TRUE, &pStream ) ;

      if ( pStream )
      {
            pImage   = BitmapFromStream( pStream, TRUE );
         pStream->Release();
      }

   }
   GlobalFree( hMem );

//   if ( pImage ) hb_retnl( (HB_LONG) pImage ); else hb_retnl( 0L );
   if ( HB_ISLOG( 2 ) && hb_parl( 2 ) )
   {
      HBITMAP  hBitmap  = 0L;
      if ( pImage )
      {
         if ( pImage->GetHBITMAP( Color( 0,0,0 ), &hBitmap ) != 0 ) hBitmap = 0L;
         delete pImage;
      }
      hc_retnl( hBitmap );

   }
   else hb_retptr( pImage );
}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSBMPFILETOALPHAIMG )
{

 HBITMAP hbmpImage = (HBITMAP)LoadImage(NULL, hb_parc( 1 ), IMAGE_BITMAP, 0, 0, LR_LOADFROMFILE|LR_CREATEDIBSECTION);
 Bitmap * original =  new Bitmap( hbmpImage, NULL  );
 Bitmap * newImage = BitmapSetPixtoAlpha( original, 0, 0 ) ;  // la funcion ya mata original
          hb_retptr( newImage );

}

//------------------------------------------------------------------------------

HB_FUNC( GDIPLUSIMAGELOADNEWFROMRESOURCES )
{

 void const *lpData ;
 DWORD dwSize    ;
 HGLOBAL hgImage;
 IStream *isImage  = NULL;

 HBITMAP hbmpImage;

 LPCTSTR pName = ( LPCTSTR ) hb_parc( 2 ) ;
 LPCTSTR pType = MAKEINTRESOURCE( hb_parni( 3 ) ) ;
 HMODULE hInst = ( HINSTANCE ) hb_parnl( 1 ) ;


 HRSRC hResource = FindResource( hInst, pName, pType );
 if (!hResource)  // no consigue encontrar el recurso
 {
    hb_retptr( NULL );
 }
 else
 {

if ( hb_parni( 3 ) == 2 )   // para tipo 2
 {

   hbmpImage = (HBITMAP)LoadImage( hInst,  hb_parc( 2 ), IMAGE_BITMAP, 0, 0, LR_CREATEDIBSECTION );

   if ( HB_ISLOG( 4 ) && hb_parl( 4 ) )  // si queremos hbitmap
   {
     hc_retnl( hbmpImage );
   }
   else                                // si queremos puntero gdi+
   {
      if( hbmpImage == 0 ) hb_retptr( NULL );     // si devuelve 0 devolvemos un puntero NULL
      else
      {

      Bitmap * original =  new Bitmap( hbmpImage, NULL  );

      if ( original->GetPixelFormat() ==  PixelFormat32bppRGB  )   // si es un AlphaBmp recuperamos la mascara
        {
        	Bitmap* result = BitmapFromAlphaBmp( original )  ;  
          hb_retptr( result );
        }
       else                                                       // si en Bmp con Fondo asignamos alpha al pix 0,0
        {
          Bitmap * newImage = BitmapSetPixtoAlpha( original, 0, 0 ) ;  // la funcion ya mata original
          hb_retptr( newImage );
        }
      }
   }

 }

 else    //  para el tipo 10 ( stream )
 {

    dwSize = SizeofResource(hInst, hResource);
    if (!dwSize) hb_retptr( NULL );      // si no consigue determinar el tamaño

    lpData = LockResource(  LoadResource (hInst, hResource ) );
    if (!lpData) hb_retptr( NULL );

    hgImage = GlobalAlloc( GMEM_ZEROINIT | GMEM_FIXED, dwSize);

    CopyMemory(GlobalLock(hgImage), lpData, dwSize );
    GlobalUnlock(hgImage);
    CreateStreamOnHGlobal(hgImage, FALSE, &isImage );

    Bitmap  *original = new  Bitmap( isImage ,FALSE );
    int nWidth  = original->GetWidth()  ;
    int nHeight = original->GetHeight() ;

    Bitmap *result ;

    if ( original->GetPixelFormat() ==  PixelFormat32bppRGB  )  // para imagenes con Alpha recupera la mascara
    {
       result = new Bitmap( nWidth, nHeight, PixelFormat32bppARGB );

       Rect rect(0, 0, nWidth, nHeight);

       BitmapData srcData;
       BitmapData resData;

       original->LockBits(&rect, ImageLockModeRead, original->GetPixelFormat(), &srcData);
       result->LockBits(&rect, ImageLockModeWrite, result->GetPixelFormat(), &resData);

       int* srcScan0 = (int*)srcData.Scan0;
       int* resScan0 = (int*)resData.Scan0;
       int numPixels = srcData.Stride / 4 * srcData.Height;

       for (int p = 0; p < numPixels; p++)
         {
            resScan0[p] = srcScan0[p];
         }

      original->UnlockBits( &srcData ) ;
      result->UnlockBits( &resData ) ;

      delete original ;

      isImage->Release();
      GlobalFree(hgImage);

    }
    else                                                 // si no tiene alpha lo genera desde el pixel 0,0
      result =  BitmapSetPixtoAlpha( original, 0, 0 ) ;


    if ( HB_ISLOG( 4 ) && hb_parl( 4 ) )
      {
         HBITMAP  hBitmap  = 0L;
         if ( result )
         {
            if ( result->GetHBITMAP( Color( 0,0,0 ), &hBitmap ) != 0 ) hBitmap = 0L;
             delete result;
         }
         hc_retnl( hBitmap );
      }
      else hb_retptr( result );

  }
}
}

//----------------------------------------------------------------------------//

HB_FUNC( GDIPLUSCURTOHBMP )
{

 HICON hIcon ;
 SHFILEINFO sfi = { 0 };
 LPCTSTR pName = ( LPCTSTR ) hb_parc( 1 ) ;

 SHGetFileInfo(  pName , -1, &sfi, sizeof(sfi), SHGFI_SYSICONINDEX  );

 HIMAGELIST* imageList;
 HRESULT hResult = SHGetImageList( hb_parni( 2 ) , __uuidof(IImageList), (void**)&imageList );

 if(hResult == S_OK) {
   ((IImageList*)imageList)->GetIcon(sfi.iIcon,ILD_NORMAL|ILD_TRANSPARENT , &hIcon);
  }

 ICONINFO ii ;
 GetIconInfo(hIcon, &ii);
 BITMAP bmp;
 GetObject(ii.hbmColor, sizeof(bmp), &bmp);

 Bitmap * temp = new Bitmap(ii.hbmColor, NULL);

 DeleteObject(ii.hbmColor);
 DeleteObject(ii.hbmMask);

 Bitmap* newImage =  BitmapFromAlphaBmp( temp ) ;

 if ( HB_ISLOG( 3 ) && hb_parl( 3 ) )
      {
         HBITMAP  hBitmap  = 0L;
         if ( newImage )
         {
            if ( newImage->GetHBITMAP( Color( 0,0,0 ), &hBitmap ) != 0 ) hBitmap = 0L;
             delete newImage;
         }
         hc_retnl( hBitmap );
      }
      else hb_retptr( newImage );

}

//----------------------------------------------------------------------------//
