' TEST_MODE : COMPILE_AND_RUN_OK

# include "fbcunit.bi"

SUITE( fbc_tests.const_.cast_byref_const )

	type foo_byref
		as integer i
		declare operator cast() byref as const integer
	end type

	operator foo_byref.cast() byref as const integer
		return this.i
	end operator

	type foo_byval
		as integer i
		declare operator cast() as const integer
	end type

	operator foo_byval.cast() as const integer
		return this.i
	end operator

	function read_const_byref( byref k as const integer ) as integer
		return k
	end function

	sub modify_temp_byref( byref k as integer )
		k = 1337
	end sub

	TEST( default )
		dim as foo_byref a = ( 42 )
		CU_ASSERT_EQUAL( read_const_byref( a ), 42 )
		CU_ASSERT_EQUAL( a.i, 42 )

		dim as foo_byval b = ( 99 )
		modify_temp_byref( b )
		CU_ASSERT_EQUAL( b.i, 99 )
	END_TEST

END_SUITE