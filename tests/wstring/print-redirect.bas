#include "fbcunit.bi"

'' PRINT of a wstring to the console when stdout is redirected to a file
'' or a pipe must write UTF-8, not the raw wchar_t buffer

#if defined( __FB_UNIX__ )

#include once "crt/stdio.bi"

extern "C"
	declare function fbc_tests_fileno alias "fileno" ( byval as FILE ptr ) as long
	declare function fbc_tests_dup alias "dup" ( byval as long ) as long
	declare function fbc_tests_dup2 alias "dup2" ( byval as long, byval as long ) as long
	declare function fbc_tests_close alias "close" ( byval as long ) as long
end extern

SUITE( fbc_tests.wstring_.print_redirect )

	const TESTFILE = "./wstring/print-redirect.txt"

	'' redirect stdout (fd 1) to TESTFILE, PRINT the wstring, restore
	'' stdout and return the bytes written to the file
	private function hPrintRedirected( byref w as const wstring ) as string
		'' a graphics screen left open by an earlier test (gfx/point.bas
		'' and others) would get the PRINT, so go back to the console
		screen 0

		dim as FILE ptr f = fopen( TESTFILE, "wb" )
		if( f = NULL ) then
			return ""
		end if

		fflush( stdout )
		dim as long saved = fbc_tests_dup( 1 )
		fbc_tests_dup2( fbc_tests_fileno( f ), 1 )

		print w;

		fflush( stdout )
		fbc_tests_dup2( saved, 1 )
		fbc_tests_close( saved )
		fclose( f )

		dim as string result
		dim as integer h = freefile( )
		if( open( TESTFILE for binary access read as #h ) = 0 ) then
			result = space( lof( h ) )
			if( len( result ) > 0 ) then
				get #h, , result
			end if
			close #h
		end if
		kill TESTFILE

		return result
	end function

	TEST( ascii )
		dim as string s = hPrintRedirected( wstr( "Hello" ) )
		CU_ASSERT( instr( s, "Hello" ) > 0 )
		CU_ASSERT( instr( s, chr( 0 ) ) = 0 )
	END_TEST

	TEST( utf8 )
		'' "A", U+00E9, U+0416, U+20AC
		dim as wstring * 8 w = !"A\u00E9\u0416\u20AC"
		dim as string expected = "A" & _
			chr( &hC3, &hA9 ) & _
			chr( &hD0, &h96 ) & _
			chr( &hE2, &h82, &hAC )

		dim as string s = hPrintRedirected( w )
		CU_ASSERT( instr( s, expected ) > 0 )
		CU_ASSERT( instr( s, chr( 0 ) ) = 0 )
	END_TEST

END_SUITE

#endif
