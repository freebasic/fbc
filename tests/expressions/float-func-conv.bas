# include once "fbcunit.bi"

'' Conversion of function results, which 32-bit x86 returns in st(0),
'' also with -fpu sse

SUITE( fbc_tests.expressions.float_func_conv )

	dim shared as integer calls

	private function getd cdecl( byval d as double ) as double
		calls += 1
		return d
	end function

	private function getf cdecl( byval f as single ) as single
		calls += 1
		return f
	end function

	private function passd( byval d as double ) as double
		return d
	end function

	TEST( doubleToSingle )
		dim as single f = 0.1f
		calls = 0
		CU_ASSERT( csng( getd( 0.1 ) ) = csng( getd( 0.1 ) ) )
		CU_ASSERT( (csng( getd( 0.1 ) ) = csng( getd( 0.2 ) )) = 0 )
		CU_ASSERT( csng( getd( 0.1 ) ) < csng( getd( 0.2 ) ) )
		CU_ASSERT( csng( getd( 0.1 ) ) = f )
		CU_ASSERT( f = csng( getd( 0.1 ) ) )
		CU_ASSERT( calls = 8 )
		'' must be rounded to single
		CU_ASSERT( passd( csng( getd( 0.1 ) ) ) = cdbl( 0.1f ) )
		CU_ASSERT( passd( csng( getd( 0.1 ) ) ) <> 0.1 )
		CU_ASSERT( csng( getd( 1.5 ) ) - csng( getd( 0.25 ) ) * csng( getd( 2 ) ) = 1 )
	END_TEST

	TEST( singleToDouble )
		CU_ASSERT( cdbl( getf( 0.1f ) ) = cdbl( getf( 0.1f ) ) )
		CU_ASSERT( cdbl( getf( 1.5f ) ) + getd( 2 ) = 3.5 )
		CU_ASSERT( getd( 2 ) - cdbl( getf( 1.5f ) ) = 0.5 )
	END_TEST

	TEST( toUlongint )
		CU_ASSERT( culngint( getd( 1e19 ) ) = 10000000000000000000ull )
		CU_ASSERT( culngint( getd( 9223372036854775808.0 ) ) = 9223372036854775808ull )
		CU_ASSERT( culngint( getd( 9223372036854774784.0 ) ) = 9223372036854774784ull )
		CU_ASSERT( culngint( getf( 9223372036854775808.0f ) ) = 9223372036854775808ull )
		CU_ASSERT( culngint( getd( 1e19 ) ) - culngint( getd( 3 ) ) = 9999999999999999997ull )
	END_TEST

END_SUITE
