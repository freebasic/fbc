#include "fbcunit.bi"

'' wstring literals are named after their escaped text when it is short
'' enough; the length check must use the wchar size of the target: when
'' cross compiling from Windows (2-byte wchar) to Linux (4-byte wchar), the
'' names grew past the limit and were truncated, and different literals
'' shared one constant
''
'' this file is UTF-8 with a BOM, so the literals are wstrings with no
'' escape sequences (an escape sequence counts as several chars in the
'' length check and keeps a literal from being named)

SUITE( fbc_tests.wstring_.literal_names )

	TEST( distinct )
		'' 15 chars that differ only in the last one
		dim as wstring * 20 a = "АБВГДЕЖЗИЙКЛМНа"
		dim as wstring * 20 b = "АБВГДЕЖЗИЙКЛМНб"
		dim as wstring * 20 c = "АБВГДЕЖЗИЙКЛМНв"

		CU_ASSERT( a <> b )
		CU_ASSERT( a <> c )
		CU_ASSERT( b <> c )

		CU_ASSERT_EQUAL( len( a ), 15 )
		CU_ASSERT_EQUAL( a[0], &h410 )
		CU_ASSERT_EQUAL( a[14], &h430 )
		CU_ASSERT_EQUAL( b[14], &h431 )
		CU_ASSERT_EQUAL( c[14], &h432 )
	END_TEST

	TEST( lengths )
		'' around the limit of a named literal, for 2 and 4 byte wchar
		dim as wstring * 20 w(1 to 4, 0 to 1)
		dim as integer lens(1 to 4) = { 7, 8, 15, 16 }

		w(1, 0) = "АБВГДЕа"
		w(1, 1) = "АБВГДЕб"
		w(2, 0) = "АБВГДЕЖа"
		w(2, 1) = "АБВГДЕЖб"
		w(3, 0) = "АБВГДЕЖЗИЙКЛМНа"
		w(3, 1) = "АБВГДЕЖЗИЙКЛМНб"
		w(4, 0) = "АБВГДЕЖЗИЙКЛМНОа"
		w(4, 1) = "АБВГДЕЖЗИЙКЛМНОб"

		for i as integer = 1 to 4
			CU_ASSERT( w(i, 0) <> w(i, 1) )
			CU_ASSERT_EQUAL( len( w(i, 0) ), lens(i) )
			CU_ASSERT_EQUAL( len( w(i, 1) ), lens(i) )
			CU_ASSERT_EQUAL( w(i, 0)[lens(i)-1], &h430 )
			CU_ASSERT_EQUAL( w(i, 1)[lens(i)-1], &h431 )
		next
	END_TEST

END_SUITE
