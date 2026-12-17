#include "fbcunit.bi"

'' operations that the program objects (not only the runtime library) may
'' do with helpers of libgcc on some targets, e.g. 64-bit division and
'' conversions on 32-bit x86 and arm (__divdi3, __aeabi_ldivmod, __fixdfdi,
'' ...); libgcc must be linked after the objects to resolve them

SUITE( fbc_tests.numbers.libgcc_helpers )

	'' values the compiler can not fold
	dim shared as longint sll(0 to 3) = { 1234567890123456789ll, -987654321987ll, 7ll, -3ll }
	dim shared as ulongint sull(0 to 2) = { 18000000000000000000ull, 4294967297ull, 10ull }
	dim shared as longint scll(0 to 1) = { 1234567890123456768ll, -1099511627776ll }
	dim shared as ulongint scull(0 to 1) = { 18000000000000000000ull, 1099511627776ull }
	dim shared as double sd(0 to 1) = { -4611686018427387904.0, 1.5e19 }

	TEST( longint_divmod )
		CU_ASSERT_EQUAL( sll(0) \ sll(2), 176366841446208112ll )
		CU_ASSERT_EQUAL( sll(0) mod sll(2), 5ll )
		CU_ASSERT_EQUAL( sll(1) \ sll(3), 329218107329ll )
		CU_ASSERT_EQUAL( sll(1) mod sll(3), 0ll )
		CU_ASSERT_EQUAL( sll(0) \ sll(1), -1249999ll )
		CU_ASSERT_EQUAL( sll(0) mod sll(1), 975294028776ll )
	END_TEST

	TEST( ulongint_divmod )
		CU_ASSERT_EQUAL( sull(0) \ sull(2), 1800000000000000000ull )
		CU_ASSERT_EQUAL( sull(0) mod sull(1), sull(0) - (sull(0) \ sull(1)) * sull(1) )
		CU_ASSERT_EQUAL( sull(0) \ sull(1), 4190951584ull )
		CU_ASSERT_EQUAL( sull(1) mod sull(2), 7ull )
	END_TEST

	TEST( conversions )
		'' values exact in double and single, so the x87 precision does not matter
		CU_ASSERT_EQUAL( clngint( sd(0) ), -4611686018427387904ll )
		CU_ASSERT_EQUAL( culngint( sd(1) ), 15000000000000000000ull )
		CU_ASSERT_EQUAL( cdbl( scll(0) ), 1234567890123456768.0 )
		CU_ASSERT_EQUAL( cdbl( scull(0) ), 18000000000000000000.0 )
		CU_ASSERT_EQUAL( csng( scll(1) ), -1099511627776.0f )
		CU_ASSERT_EQUAL( csng( scull(1) ), 1099511627776.0f )
	END_TEST

END_SUITE
