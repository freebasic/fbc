#include "fbcunit.bi"
#include once "fbc-int/profile.bi"

'' The report of -profgen fb printed "I64d" instead of the call counts on
'' windows: the printf specifier was PRId64, without '%' and field width.
'' The profiler of the rtlib is called directly, like code compiled with
'' -profgen fb does it, so the test itself doesn't need the option.

SUITE( fbc_tests.fbc_int.profile_calls )

	const REPORTFILE = "./fbc-int/profile-calls.prf"
	const CALLS = 1234

	TEST( callCounts )
		FBC.ProfileInit( )
		FBC.ProfileSetFileName( REPORTFILE )

		for i as integer = 1 to CALLS
			FBC.ProfileEndCall( FBC.ProfileBeginCall( "FBC_TESTS_PROC" ) )
		next

		CU_ASSERT_EQUAL( FBC.ProfileEnd( 0 ), 0 )

		dim as integer f = freefile( ), found = 0
		if( open( REPORTFILE, for input, as #f ) <> 0 ) then
			CU_FAIL( )
		else
			dim as string ln
			while( eof( f ) = FALSE )
				line input #f, ln
				ln = trim( ln )
				if( left( ln, 14 ) = "FBC_TESTS_PROC" ) then
					'' name, count, time, ...
					CU_ASSERT_EQUAL( left( ltrim( mid( ln, 15 ) ), 5 ), CALLS & " " )
					found += 1
				end if
			wend
			close #f
			kill REPORTFILE
		end if

		'' in the results per function and in the global results
		CU_ASSERT( found >= 2 )
	END_TEST

END_SUITE
